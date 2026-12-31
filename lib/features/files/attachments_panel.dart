/// لوحة مرفقات السجل (§67 §68 §69) — رفع مقطّع بتقدم/إلغاء/إعادة من الكاميرا
/// أو مكتبة الصور أو المستندات، وعرض حقول file/img بقيمها.
/// والقائمة من `GET attachments` — وكل ملف يحمل ما يملكه المستخدم عليه.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import 'file_opener.dart';
import 'file_source.dart';

class AttachmentsPanel extends StatefulWidget {
  const AttachmentsPanel({
    super.key,
    required this.module,
    required this.recordId,
    required this.schema,
    required this.record,
  });

  final String module;
  final String recordId;
  final ModuleSchema schema;
  final RecordData record;

  @override
  State<AttachmentsPanel> createState() => _AttachmentsPanelState();
}

class _AttachmentsPanelState extends State<AttachmentsPanel> {
  final _view = GlobalKey<LoadViewState<List<J>>>();
  _UploadJob? _job;

  /// باب السرية المهنية حين لا تقوله القائمة (قارئ بلا إذنها، أو خادم أقدم):
  /// يُسأل الخادم عن أول ملف مرة، ومن لا يملك إذنها لا يظهر له بابها.
  bool _privilege = false;
  bool _asked = false;

  /// قالت القائمة حال الملف من السرية: لا يغيب المفتاحان إلا معاً.
  static bool _told(J f) => f.has('privileged');

  Future<List<J>> _load() async {
    final c = context.hub;
    final files = await c.files.forRecord(widget.module, widget.recordId);
    if (files.isNotEmpty && !files.any(_told) && !_asked) {
      _asked = true;
      unawaited(
        c.law
            .paper('attachment', files.first.str('id'))
            .then<void>(
              (_) => mounted ? setState(() => _privilege = true) : null,
              onError: (Object e) {
                // عطل لا جواب: يُسأل ثانية مع القراءة التالية.
                _asked =
                    e is ApiException &&
                    (e.code == ApiErrorCode.forbidden ||
                        e.code == ApiErrorCode.resourceNotFound);
              },
            ),
      );
    }
    return files;
  }

  Future<void> _pickAndUpload(FileOrigin from) async {
    final PickedFile? file;
    try {
      file = await context.hub.fileSource.pick(from);
    } on Object {
      // إذن مرفوض أو منصة بلا منتقٍ: يُقال ولا ينهار شيء.
      if (mounted) lynToast(context, context.l.filesUploadFailed, error: true);
      return;
    }
    if (file != null && mounted) await _upload(file);
  }

  /// مهلة الخادم بين سؤالين عن طلب قيد المعالجة، وأكثر ما يُسأل.
  static const _askAgain = Duration(seconds: 5);
  static const _mostAsks = 12;

  /// [again] رفعة وصلت أجزاؤها كلها وضاع رد إتمامها: يُعاد الإتمام وحده، فلا
  /// ملفان.
  Future<void> _upload(PickedFile file, {_UploadJob? again}) async {
    final c = context.hub, epoch = c.session.epoch;
    final l = context.l;
    final name = file.name;
    final job = again ?? _UploadJob(name: name);
    setState(() => _job = job..failed = false);
    String? asked;

    try {
      if (job.sent == null) {
        final size = await file.data.length();
        final session = await c.files.startUploadSession(
          module: widget.module,
          recordId: widget.recordId,
          filename: name,
          mime: _mimeOf(name),
          size: size,
        );
        final chunkSize = max(64 * 1024, session.chunkSize);
        var index = 0;
        var sent = 0;
        while (sent < size) {
          if (job.cancelled || c.session.epoch != epoch) return;
          final bytes = await _part(file, sent, min(sent + chunkSize, size));
          await c.files.uploadChunk(session.token, index, bytes);
          sent += bytes.length;
          index += 1;
          if (mounted) setState(() => job.progress = sent / size);
        }
        if (job.cancelled || c.session.epoch != epoch) return;
        job.sent = (token: session.token, parts: index);
      }
      asked = c.session.sessionId;
      // الإتمام idempotent — المفتاح ثابت لهذه الرفعة (§58).
      for (var asks = 0; ; asks++) {
        try {
          await c.files.completeUpload(
            job.sent!.token,
            module: widget.module,
            recordId: widget.recordId,
            filename: name,
            parts: job.sent!.parts,
            idempotencyKey: job.completeKey,
          );
          break;
        } on ApiException catch (e) {
          // الإتمام الأول ما زال يُفحص: يُنتظر ويُسأل بالمفتاح نفسه، لا فشل.
          if (e.code != ApiErrorCode.idempotencyInProgress ||
              asks >= _mostAsks) {
            rethrow;
          }
          await Future<void>.delayed(_askAgain);
          if (!mounted || job.cancelled || c.session.epoch != epoch) return;
        }
      }
      if (!mounted) return;
      setState(() => _job = null);
      await _view.currentState?.reload();
      if (mounted) lynToast(context, l.filesUploadDone);
    } on Object catch (e) {
      if (!mounted) return;
      // لم يُطلب إتمامها بعد: قطعة ضاع ردها لا تضع على السجل شيئاً.
      // وإتمام ضاع رده لا يُنسى: «ناقصة» تُقال أيضاً عن رفعة أُرفقت ثم دُوّر
      // الرمز، فلا تُرفع ثانية من هنا. ورفض الملف نفسه (مصاب مثلاً)، أو الرفض
      // والجلسة جلسته، يحسم: لم تُرفق.
      final before = job.lostIn != null;
      final refused =
          e is ApiException &&
          e.settled &&
          (!before ||
              e.code == ApiErrorCode.validationFailed &&
                  (e.fieldErrors.containsKey('file') ||
                      job.lostIn == c.session.sessionId));
      if (job.sent == null || refused) {
        job
          ..sent = null
          ..lostIn = null;
      } else {
        job.lostIn ??= asked ?? '';
      }
      setState(() => job.failed = true);
      if (job.lostIn != null) unawaited(_view.currentState?.reload());
      lynToast(
        context,
        job.sent == null && e is NetworkException
            ? l.errNetwork
            : (before && !refused) ||
                  e is ApiException &&
                      e.code == ApiErrorCode.idempotencyInProgress
            ? l.errMaybeSaved
            : describeError(context, e),
        error: true,
        action: SnackBarAction(
          label: l.actionRetry,
          onPressed: () => _upload(file, again: job.sent == null ? null : job),
        ),
      );
    }
  }

  static Future<Uint8List> _part(PickedFile file, int from, int to) async {
    final out = BytesBuilder(copy: false);
    await for (final b in file.data.openRead(from, to)) {
      out.add(b);
    }
    // ملف تقلّص بعد اختياره لا يُنتظر بقيته إلى الأبد.
    if (out.isEmpty) throw FileSystemException('file ended early');
    return out.takeBytes();
  }

  String _mimeOf(String name) {
    final ext = name.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'pdf' => 'application/pdf',
      'heic' => 'image/heic',
      'mp4' => 'video/mp4',
      'csv' => 'text/csv',
      'xlsx' =>
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      _ => 'application/octet-stream',
    };
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, 0),
        child: _job == null ? _sources(context) : _progress(context, _job!),
      ),
      Expanded(
        child: LoadView<List<J>>(
          key: _view,
          load: _load,
          emptyWhen: (f) => f.isEmpty,
          emptyMessage: context.l.filesEmpty,
          builder: (context, files, reload) => LynList(
            children: [
              AutoGrid(
                children: [
                  for (final f in files)
                    _FileCard(
                      f,
                      // والسري يُقرأ من وضعه ولماذا، ولو لم يُرفع من هنا.
                      privilege: _told(f)
                          ? f.b('privileged') || f.o('can').b('privilege')
                          : _privilege,
                      onChanged: reload,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _sources(BuildContext context) {
    final l = context.l;
    Widget source(IconData icon, String label, FileOrigin from) => Expanded(
      child: Panel(
        padding: const EdgeInsets.symmetric(vertical: Gap.m, horizontal: 6),
        onTap: () => _pickAndUpload(from),
        child: Column(
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: Gap.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        source(LynIcons.camera, l.filesCamera, FileOrigin.camera),
        const SizedBox(width: Gap.s),
        source(LynIcons.image, l.filesGallery, FileOrigin.gallery),
        const SizedBox(width: Gap.s),
        source(LynIcons.folder, l.filesDocument, FileOrigin.document),
      ],
    );
  }

  Widget _progress(BuildContext context, _UploadJob job) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(LynIcons.upload, size: 18),
            const SizedBox(width: Gap.s),
            Expanded(
              child: Text(
                job.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            IconButton(
              icon: const Icon(LynIcons.close, size: 18),
              tooltip: context.l.actionCancel,
              onPressed: () => setState(() {
                job.cancelled = true;
                _job = null;
              }),
            ),
          ],
        ),
        Text(
          job.failed
              ? context.l.filesUploadFailed
              : context.l.filesUploading('${(job.progress * 100).round()}'),
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.s),
        Meter(job.progress, hue: job.failed ? Hue.coral : Hue.aqua),
      ],
    ),
  );
}

/// ملف: امتداده وجهه، وحال فحصه ظاهر — والمصاب لا يُفتح.
class _FileCard extends StatelessWidget {
  const _FileCard(this.f, {required this.privilege, required this.onChanged});

  final J f;
  final bool privilege;
  final Future<void> Function() onChanged;

  static String _size(int b) => b >= 1048576
      ? '${(b / 1048576).toStringAsFixed(1)} MB'
      : '${(b / 1024).ceil()} KB';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final name = f.str('original_name');
    final can = f.o('can');
    final av = f.str('av_status');
    final infected = av == 'infected';
    final ext = name.contains('.') ? name.split('.').last.toUpperCase() : '';
    return Panel(
      onTap: can.b('download') && !infected
          ? () => openBytes(
              context,
              name: name,
              load: () => context.hub.files.download(f.str('id')),
            )
          : null,
      padding: const EdgeInsets.all(Gap.m),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.lyn.wash(infected ? Hue.coral : nameHue(ext)),
              borderRadius: BorderRadius.circular(Corner.small),
            ),
            child: Text(
              ext.length > 4 ? ext.substring(0, 4) : ext,
              textDirection: TextDirection.ltr,
              style: context.text.labelMedium!.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: Gap.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileText(name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  [
                    f.str('kind_label'),
                    if (f.has('size')) _size(f.i('size')),
                    context.ago(f.at('created_at')),
                  ].where((s) => s.isNotEmpty).join(' · '),
                  style: context.text.bodySmall,
                ),
                if (f.b('privileged')) StatusPill(l.lawPrivileged),
                if (infected)
                  StatusPill(l.filesInfected, tone: Tone.bad)
                else if (av == 'pending')
                  StatusPill(l.filesScanPending, tone: Tone.warn),
              ],
            ),
          ),
          if (privilege)
            IconButton(
              tooltip: l.lawPrivilege,
              icon: const Icon(LynIcons.lock, size: 18),
              onPressed: () async {
                await context.push('/ops/law/papers/attachment/${f.str('id')}');
                await onChanged();
              },
            ),
          if (can.b('delete'))
            IconButton(
              tooltip: l.filesDelete,
              icon: const Icon(LynIcons.trash2, size: 18),
              onPressed: () async {
                if (await lynConfirm(
                      context,
                      title: l.filesDelete,
                      body: l.filesDeleteBody,
                      action: l.actionDelete,
                      cancel: l.actionCancel,
                      danger: true,
                    ) &&
                    context.mounted &&
                    await lynRun(
                      context,
                      () => context.hub.files.delete(f.str('id')),
                      done: l.filesDeleted,
                    )) {
                  await onChanged();
                }
              },
            ),
        ],
      ),
    );
  }
}

class _UploadJob {
  _UploadJob({required this.name});

  final String name;
  final String completeKey = const Uuid().v4();

  /// وصلت الأجزاء كلها، ولم يبق إلا الإتمام.
  ({String token, int parts})? sent;

  /// ضاع رد إتمامها في هذه الجلسة: قد تكون على السجل.
  String? lostIn;
  double progress = 0;
  bool cancelled = false;
  bool failed = false;
}
