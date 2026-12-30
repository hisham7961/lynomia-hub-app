/// من أين يأتي ملف على هذا الجهاز (§68) — خلف واجهة كي يُستبدل بـFake في
/// الاختبار (لا منصة حقيقية في الاختبارات · CLAUDE.md).
library;

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

enum FileOrigin { camera, gallery, document }

/// ما اختاره صاحب الجهاز: اسمه كما هو عنده، ومحتواه يُقرأ حين يُرسل.
typedef PickedFile = ({String name, XFile data});

abstract interface class FileSource {
  /// الملف المختار، أو null إن عاد بلا اختيار. ويرمي حين يُرفض الإذن.
  Future<PickedFile?> pick(FileOrigin from);
}

/// الكاميرا ومكتبة الصور والمستندات بمنتقيات النظام نفسها على المنصتين.
class DeviceFileSource implements FileSource {
  const DeviceFileSource();

  @override
  Future<PickedFile?> pick(FileOrigin from) async {
    if (from == FileOrigin.document) {
      final f = (await FilePicker.platform.pickFiles())?.files.single;
      final path = f?.path;
      return path == null ? null : (name: f!.name, data: XFile(path));
    }
    final f = await ImagePicker().pickImage(
      source: from == FileOrigin.camera
          ? ImageSource.camera
          : ImageSource.gallery,
    );
    return f == null ? null : (name: f.name, data: f);
  }
}
