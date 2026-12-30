/// لوحة مرفقات السجل (§67 §68 §69) — رفع مقطّع بتقدم/إلغاء/إعادة من الكاميرا
/// أو مكتبة الصور أو المستندات، وعرض حقول file/img بقيمها.
/// والقائمة من `GET attachments` — وكل ملف يحمل ما يملكه المستخدم عليه.
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../app/di/app_scope.dart';
import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import 'file_opener.dart';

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

  Future<void> _pickAndUpload(_PickSource source) async {
    final l = AppLocalizations.of(context)!;
    File? file;
    String? name;
    try {
      switch (source) {
        case _PickSource.camera:
        case _PickSource.gallery:
          final picked = await ImagePicker().pickImage(
            source: source == _PickSource.camera
                ? ImageSource.camera
                : ImageSource.gallery,
          );
          if (picked != null) {
            file = File(picked.path);
            name = picked.name;
          }
        case _PickSource.document:
          final res = await FilePicker.platform.pickFiles();
          final path = res?.files.single.path;
          if (path != null) {
            file = File(path);
            name = res!.files.single.name;
          }
      }
    } on Object {
      // إذن مرفوض/منصة بلا قناة — لا انهيار.
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.filesUploadFailed)));
      }
      return;
    }
    if (file == null || name == null || !mounted) return;
    await _upload(file, name);
  }

  Future<void> _upload(File file, String name) async {
    final c = AppScope.of(context);
    final l = AppLocalizations.of(context)!;
    final size = await file.length();
    final job = _UploadJob(name: name);
    setState(() => _job = job);

    try {
      final session = await c.files.startUploadSession(
        module: widget.module,
        recordId: widget.recordId,
        filename: name,
        mime: _mimeOf(name),
        size: size,
      );
      final chunkSize = max(64 * 1024, session.chunkSize);
      final raf = await file.open();
      var index = 0;
      var sent = 0;
      try {
        while (sent < size) {
          if (job.cancelled) return;
          final len = min(chunkSize, size - sent);
          final bytes = Uint8List(len);
          await raf.readInto(bytes);
          await c.files.uploadChunk(session.token, index, bytes);
          sent += len;
          index += 1;
          if (mounted) setState(() => job.progress = sent / size);
        }
      } finally {
        await raf.close();
      }
      // الإتمام idempotent — المفتاح ثابت لهذه الرفعة (§58).
      await c.files.completeUpload(
        session.token,
        parts: index,
        idempotencyKey: job.completeKey,
      );
      if (!mounted) return;
      setState(() => _job = null);
      await _view.currentState?.reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.filesUploadDone)));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => job.failed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(describeError(context, e)),
          action: SnackBarAction(
            label: l.actionRetry,
            onPressed: () => _upload(file, name),
          ),
        ),
      );
    }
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
          load: () =>
              context.hub.files.forRecord(widget.module, widget.recordId),
          emptyWhen: (f) => f.isEmpty,
          emptyMessage: context.l.filesEmpty,
          builder: (context, files, reload) => LynList(
            children: [
              AutoGrid(
                children: [
                  for (final f in files) _FileCard(f, onChanged: reload),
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
    Widget source(IconData icon, String label, _PickSource s) => Expanded(
      child: Panel(
        padding: const EdgeInsets.symmetric(vertical: Gap.m, horizontal: 6),
        onTap: () => _pickAndUpload(s),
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
        source(LynIcons.camera, l.filesCamera, _PickSource.camera),
        const SizedBox(width: Gap.s),
        source(LynIcons.image, l.filesGallery, _PickSource.gallery),
        const SizedBox(width: Gap.s),
        source(LynIcons.folder, l.filesDocument, _PickSource.document),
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
  const _FileCard(this.f, {required this.onChanged});

  final J f;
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
                  name,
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
                if (infected)
                  StatusPill(l.filesInfected, tone: Tone.bad)
                else if (av == 'pending')
                  StatusPill(l.filesScanPending, tone: Tone.warn),
              ],
            ),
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

enum _PickSource { camera, gallery, document }

class _UploadJob {
  _UploadJob({required this.name});

  final String name;
  final String completeKey = const Uuid().v4();
  double progress = 0;
  bool cancelled = false;
  bool failed = false;
}
