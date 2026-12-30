/// تعليقات السجلات (§53) — قراءة بردود وتفاعلات، ونشر برد/منشن (idempotent).
library;

import 'dart:typed_data';

import '../../core/api/api_client.dart';

class CommentReaction {
  const CommentReaction({
    required this.emoji,
    required this.count,
    required this.mine,
  });

  factory CommentReaction.fromJson(Map<String, dynamic> j) => CommentReaction(
    emoji: j['emoji']?.toString() ?? '',
    count: (j['count'] as num?)?.toInt() ?? 0,
    mine: j['mine'] == true,
  );

  final String emoji;
  final int count;
  final bool mine;
}

class RecordComment {
  const RecordComment({
    required this.id,
    this.parentId,
    required this.userId,
    required this.userName,
    required this.body,
    this.mentions = const [],
    this.internal = false,
    this.pinned = false,
    this.resolved = false,
    this.hasAttachment = false,
    this.edited = false,
    this.taskId,
    this.attachmentName,
    this.reactions = const [],
    this.replies = const [],
    this.createdAt,
  });

  factory RecordComment.fromJson(Map<String, dynamic> j) {
    final user = (j['user'] as Map?)?.cast<String, dynamic>() ?? const {};
    return RecordComment(
      id: j['id']?.toString() ?? '',
      parentId: j['parent_id']?.toString(),
      userId: user['id']?.toString() ?? '',
      userName: user['name']?.toString() ?? '',
      body: j['body']?.toString() ?? '',
      mentions: (j['mentions'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      internal: j['internal'] == true,
      pinned: j['pinned'] == true,
      resolved: j['resolved'] == true,
      hasAttachment: j['has_attachment'] == true,
      edited: j['edited'] == true,
      taskId: j['task_id']?.toString(),
      attachmentName: (j['attachment'] as Map?)?['name']?.toString(),
      reactions: (j['reactions'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => CommentReaction.fromJson(e.cast<String, dynamic>()))
          .toList(),
      replies: (j['replies'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => RecordComment.fromJson(e.cast<String, dynamic>()))
          .toList(),
      createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
    );
  }

  final String id;
  final String? parentId;
  final String userId;
  final String userName;
  final String body;
  final List<String> mentions;
  final bool internal;
  final bool pinned;
  final bool resolved;
  final bool hasAttachment, edited;
  final String? taskId, attachmentName;
  final List<CommentReaction> reactions;
  final List<RecordComment> replies;
  final DateTime? createdAt;
}

class CommentRepository {
  CommentRepository(this.api);

  final ApiClient api;

  Future<List<RecordComment>> forRecord(String module, String recordId) async =>
      (await thread(module, recordId)).comments;

  /// الخيط ومؤشر ذيله (للقنوات وحدها) — منه يبدأ سؤال «ما الجديد؟».
  Future<({List<RecordComment> comments, String? cursor})> thread(
    String module,
    String recordId,
  ) async {
    final data = await api.getData(
      'comments',
      query: {'module': module, 'record': recordId},
    );
    return (
      comments: (data['comments'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => RecordComment.fromJson(e.cast<String, dynamic>()))
          .toList(),
      cursor: data['cursor']?.toString(),
    );
  }

  Future<RecordComment> post({
    required String module,
    required String recordId,
    required String body,
    String? parentId,
    List<String> mentions = const [],
    bool internal = false,
    String? idempotencyKey,
  }) async {
    final data = await api.sendOnce(
      'POST',
      'comments',
      body: {
        'module': module,
        'record': recordId,
        'body': body,
        'parent_id': ?parentId,
        if (mentions.isNotEmpty) 'mention': mentions,
        if (internal) 'internal': true,
      },
      idempotencyKey: idempotencyKey,
    );
    return RecordComment.fromJson(
      (data['comment'] as Map?)?.cast<String, dynamic>() ?? const {},
    );
  }

  Future<void> edit(String id, String body) =>
      api.sendData('PATCH', 'comments/$id', body: {'body': body});

  Future<void> delete(String id) => api.sendData('DELETE', 'comments/$id');

  Future<void> pin(String id) => api.sendData('POST', 'comments/$id/pin');

  Future<void> resolve(String id) =>
      api.sendData('POST', 'comments/$id/resolve');

  Future<void> react(String id, String emoji) =>
      api.sendData('POST', 'comments/$id/react', body: {'emoji': emoji});

  /// يحوّل التعليق مهمة ويعيد معرّفها.
  Future<String?> toTask(String id) async =>
      ((await api.sendOnce('POST', 'comments/$id/to-task'))['task']
              as Map?)?['id']
          ?.toString();

  Future<Uint8List> attachment(String id) async => Uint8List.fromList(
    (await api.send(
          ApiRequest(
            'GET',
            'comments/$id/attachment',
            timeout: const Duration(minutes: 3),
          ),
        )).bodyBytes ??
        const [],
  );
}
