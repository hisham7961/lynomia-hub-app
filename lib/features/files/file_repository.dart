/// الملفات (§67 §69) — رفع مقطّع (جلسة/قطع/إتمام)، إرفاق مفرد، تنزيل مصادق.
///
/// لا base64 في JSON، ولا روابط عامة: التنزيل والبث خلف بوابة التخويل نفسها.
library;

import 'dart:typed_data';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';

class UploadSession {
  const UploadSession({
    required this.token,
    required this.chunkSize,
    required this.maxParts,
    required this.maxBytes,
  });

  factory UploadSession.fromJson(Map<String, dynamic> j) => UploadSession(
    token: (j['token'] ?? j['id'] ?? j['session'])?.toString() ?? '',
    chunkSize: (j['chunk_size'] as num?)?.toInt() ?? 512 * 1024,
    maxParts: (j['max_parts'] as num?)?.toInt() ?? 4096,
    maxBytes: (j['max_bytes'] as num?)?.toInt() ?? 0,
  );

  final String token;
  final int chunkSize;
  final int maxParts;
  final int maxBytes;
}

class AttachmentInfo {
  const AttachmentInfo({
    required this.id,
    required this.name,
    this.size,
    this.mime,
    this.downloadPath,
    this.streamPath,
  });

  factory AttachmentInfo.fromJson(Map<String, dynamic> j) => AttachmentInfo(
    id: j['id']?.toString() ?? '',
    name: (j['original_name'] ?? j['name'])?.toString() ?? '',
    size: (j['size'] as num?)?.toInt(),
    mime: j['mime']?.toString(),
    downloadPath: j['download']?.toString(),
    streamPath: j['stream']?.toString(),
  );

  final String id;
  final String name;
  final int? size;
  final String? mime;

  /// مساران **نسبيان** لنقاط مصادقة — لا روابط عامة (عقد §07 الخلفي).
  final String? downloadPath;
  final String? streamPath;
}

class FileRepository {
  FileRepository(this.api);

  final ApiClient api;

  /// بدء جلسة رفع مقطّع — الخادم يتحقق من الهدف والامتداد والحجم مبكراً.
  Future<UploadSession> startUploadSession({
    required String module,
    required String recordId,
    required String filename,
    required String mime,
    required int size,
    String? kind,
  }) async => UploadSession.fromJson(
    await api.sendData(
      'POST',
      'files/upload-session',
      body: {
        'module': module,
        'record_id': recordId,
        'filename': filename,
        'mime': mime,
        'size': size,
        'kind': ?kind,
      },
    ),
  );

  /// `PUT` بجسم multipart لا يقرؤه PHP قبل 8.4: يخرج `POST` وترويسته تقول `PUT`.
  Future<void> uploadChunk(String token, int index, Uint8List bytes) =>
      api.uploadFile(
        'files/upload-session/$token/chunk',
        name: 'chunk',
        field: 'chunk',
        bytes: bytes,
        fields: {'i': '$index'},
        headers: const {'X-HTTP-Method-Override': 'PUT'},
      );

  /// الإتمام idempotent خادمياً — المفتاح ثابت للرفعة الواحدة (§58).
  Future<List<AttachmentInfo>> completeUpload(
    String token, {
    required String module,
    required String recordId,
    required String filename,
    required int parts,
    String? idempotencyKey,
  }) async {
    final data = await api.sendOnce(
      'POST',
      'files/upload-session/$token/complete',
      body: {
        'module': module,
        'record_id': recordId,
        'filename': filename,
        'parts': parts,
      },
      idempotencyKey: idempotencyKey,
    );
    return _attachments(data);
  }

  List<AttachmentInfo> _attachments(Map<String, dynamic> data) =>
      ((data['attachments'] ?? data['files']) as List? ?? const [])
          .whereType<Map>()
          .map((e) => AttachmentInfo.fromJson(e.cast<String, dynamic>()))
          .toList();

  /// تنزيل مصادق إلى ذاكرة مؤقتة — يفتح/يشارك عبر آليات النظام (§69).
  Future<Uint8List> download(String attachmentId) async {
    final resp = await api.send(
      ApiRequest(
        'GET',
        'files/$attachmentId/download',
        timeout: const Duration(minutes: 3),
      ),
    );
    return Uint8List.fromList(resp.bodyBytes ?? const []);
  }

  /// مرفقات السجل كما يراها الطالب، ومع كل ملف ما يملكه عليه.
  Future<List<J>> forRecord(String module, String recordId) async => J(
    await api.getData(
      'attachments',
      query: {'module': module, 'record_id': recordId},
    ),
  ).l('files');

  Future<void> delete(String id) => api.sendData('DELETE', 'attachments/$id');
}
