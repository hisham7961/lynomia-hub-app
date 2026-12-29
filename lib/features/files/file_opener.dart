/// فتح ملف خادمي: الصورة تُعرض من الذاكرة ولا تهبط القرص، وغيرها يُحفظ حيث
/// يختار المستخدم بلوح النظام (iOS وAndroid) — لا نسخة صامتة في التطبيق.
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/widgets.dart';

bool isImageName(String name) =>
    RegExp(r'\.(png|jpe?g|webp|gif)$', caseSensitive: false).hasMatch(name);

Future<void> openBytes(
  BuildContext context, {
  required String name,
  required Future<Uint8List> Function() load,
}) => lynRun(context, () async {
  final bytes = await load();
  if (!context.mounted) return;
  if (isImageName(name)) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ImageScreen(name: name, bytes: bytes),
      ),
    );
  } else {
    await _save(context, name, bytes);
  }
});

Future<void> _save(BuildContext context, String name, Uint8List bytes) async {
  final l = context.l;
  try {
    final path = await FilePicker.platform.saveFile(
      fileName: name,
      bytes: bytes,
    );
    if (context.mounted && path != null) lynToast(context, l.filesSaved);
  } on Object {
    if (context.mounted) lynToast(context, l.filesOpenFailed, error: true);
  }
}

class _ImageScreen extends StatelessWidget {
  const _ImageScreen({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        IconButton(
          tooltip: context.l.filesDownload,
          icon: const Icon(LynIcons.download),
          onPressed: () => _save(context, name, bytes),
        ),
      ],
    ),
    body: InteractiveViewer(
      maxScale: 6,
      child: Center(child: Image.memory(bytes, semanticLabel: name)),
    ),
  );
}
