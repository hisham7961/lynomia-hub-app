/// رمز الاسترداد كما يُنقل من القائمة المحفوظة: عشر خانات، خمس فشرطة فخمس.
///
/// يعيش في خانته حتى يُرسل: لا يُحفظ ولا يُسجَّل، ولا تتعلمه لوحة المفاتيح.
library;

import 'dart:math';

import 'package:flutter/services.dart';

abstract final class RecoveryCode {
  static const length = 10;
  static const shape = 'XXXXX-XXXXX';

  static String _bare(String typed) =>
      typed.replaceAll(RegExp('[^0-9A-Za-z]'), '').toUpperCase();

  static bool complete(String typed) => _bare(typed).length == length;

  /// حروف كبيرة وأرقام، والشرطة تضعها الخانة: من كتبها أو لصقها أو تركها سواء.
  static final TextInputFormatter formatter = TextInputFormatter.withFunction((
    _,
    now,
  ) {
    final all = _bare(now.text);
    final code = all.substring(0, min(length, all.length));
    final end = now.selection.isValid ? now.selection.end : now.text.length;
    final caret = min(_bare(now.text.substring(0, end)).length, code.length);
    const half = length ~/ 2;
    return TextEditingValue(
      text: code.length > half
          ? '${code.substring(0, half)}-${code.substring(half)}'
          : code,
      selection: TextSelection.collapsed(
        offset: caret > half ? caret + 1 : caret,
      ),
    );
  });
}
