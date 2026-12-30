// مولَّد من واجهة الويب v2.635.2 (c8f4d31c33ed) بأداة tool/gen_design.py — لا يُحرَّر يدوياً.

library;

import 'package:flutter/painting.dart';

/// أدوار الألوان كما في design/tokens.json (`colour`).
abstract final class LightTokens {
  static const page = Color(0xFFE8EAEE);
  static const tile = Color(0xFFFFFFFF);
  static const up = Color(0xFFEFF1F4);
  static const float = Color(0xFFFFFFFF);
  static const line = Color(0xFFDFE2E8);
  static const edge = Color(0xFF7B7F8B);
  static const body = Color(0xFFD5D9E1);
  static const text = Color(0xFF0A0A0C);
  static const text2 = Color(0xFF43454F);
  static const text3 = Color(0xFF5F626E);
  static const bone = Color(0xFF0A0A0C);
  static const onBone = Color(0xFFFFFFFF);
  static const signal = Color(0xFFD2FB28);
  static const onSignal = Color(0xFF0D1000);
  static const signalInk = Color(0xFF4A5F00);
  static const good = Color(0xFF0A6D3B);
  static const watch = Color(0xFF845500);
  static const critical = Color(0xFFC21A2B);
  static const scrim = Color(0xA60A0A0C);
}

abstract final class DarkTokens {
  static const page = Color(0xFF000000);
  static const tile = Color(0xFF1A1B1E);
  static const up = Color(0xFF28292E);
  static const float = Color(0xFF232428);
  static const line = Color(0xFF303238);
  static const edge = Color(0xFF7D7F89);
  static const body = Color(0xFF383A42);
  static const text = Color(0xFFFFFFFF);
  static const text2 = Color(0xFFC6C8CF);
  static const text3 = Color(0xFF9C9EA8);
  static const bone = Color(0xFFFFFFFF);
  static const onBone = Color(0xFF0A0A0C);
  static const signal = Color(0xFFD2FB28);
  static const onSignal = Color(0xFF0D1000);
  static const signalInk = Color(0xFFD2FB28);
  static const good = Color(0xFF4FE08D);
  static const watch = Color(0xFFFFBF47);
  static const critical = Color(0xFFFF8080);
  static const scrim = Color(0xC4000000);
}

/// صبغة: ثلاث درجات للرسم، حبر للنص، وكتلة ممتلئة بلون ما يُكتب عليها.
class HueTokens {
  const HueTokens(
    this.lit,
    this.mark,
    this.deep,
    this.ink,
    this.blockA,
    this.blockB,
    this.on,
  );
  final Color lit, mark, deep, ink, blockA, blockB, on;
}

enum Hue {
  lime,
  violet,
  azure,
  coral,
  orchid,
  teal,
  aqua,
  amber,
  sky,
  petrol,
  graphite,
}

const kLightHues = <Hue, HueTokens>{
  Hue.lime: HueTokens(
    Color(0xFFEAFF8A),
    Color(0xFFCDF620),
    Color(0xFF9EC400),
    Color(0xFF4A5F00),
    Color(0xFFE2FF5E),
    Color(0xFFC2EC0D),
    Color(0xFF0D1000),
  ),
  Hue.violet: HueTokens(
    Color(0xFFA985FF),
    Color(0xFF7A3CF5),
    Color(0xFF5A22CF),
    Color(0xFF6A2BE0),
    Color(0xFF783CF0),
    Color(0xFF5C22D4),
    Color(0xFFFFFFFF),
  ),
  Hue.azure: HueTokens(
    Color(0xFF7DA4FF),
    Color(0xFF2B66FF),
    Color(0xFF1239B0),
    Color(0xFF1B4FDB),
    Color(0xFF2459E8),
    Color(0xFF1141D0),
    Color(0xFFFFFFFF),
  ),
  Hue.coral: HueTokens(
    Color(0xFFFF9A85),
    Color(0xFFF2492A),
    Color(0xFFB92C10),
    Color(0xFFC4330F),
    Color(0xFFFF8468),
    Color(0xFFFF6242),
    Color(0xFF1C0500),
  ),
  Hue.orchid: HueTokens(
    Color(0xFFDD8CF8),
    Color(0xFFBD45E6),
    Color(0xFF8F24B8),
    Color(0xFF8D23B6),
    Color(0xFFDF86FF),
    Color(0xFFC65CF0),
    Color(0xFF17001F),
  ),
  Hue.teal: HueTokens(
    Color(0xFF5FD9CA),
    Color(0xFF0D9F8E),
    Color(0xFF06705F),
    Color(0xFF076F63),
    Color(0xFF45E3CF),
    Color(0xFF14BFAB),
    Color(0xFF00201B),
  ),
  Hue.aqua: HueTokens(
    Color(0xFF9AEEE3),
    Color(0xFF2FBFAE),
    Color(0xFF0D8B7D),
    Color(0xFF0A7065),
    Color(0xFF8FF3E6),
    Color(0xFF4FD9C8),
    Color(0xFF00201B),
  ),
  Hue.amber: HueTokens(
    Color(0xFFF5BB55),
    Color(0xFFD98500),
    Color(0xFF8F5600),
    Color(0xFF845500),
    Color(0xFFFFC65A),
    Color(0xFFFFA60A),
    Color(0xFF1F1200),
  ),
  Hue.sky: HueTokens(
    Color(0xFF93CDF7),
    Color(0xFF2F8FD6),
    Color(0xFF1A639B),
    Color(0xFF1763A0),
    Color(0xFF92D2FF),
    Color(0xFF5FB2F0),
    Color(0xFF001A2B),
  ),
  Hue.petrol: HueTokens(
    Color(0xFF3F8EA4),
    Color(0xFF15607A),
    Color(0xFF0A4557),
    Color(0xFF0D5B70),
    Color(0xFF0E5870),
    Color(0xFF073645),
    Color(0xFFFFFFFF),
  ),
  Hue.graphite: HueTokens(
    Color(0xFFC5CAD5),
    Color(0xFF9AA0AE),
    Color(0xFF6D727F),
    Color(0xFF43454F),
    Color(0xFF34363D),
    Color(0xFF202226),
    Color(0xFFFFFFFF),
  ),
};

const kDarkHues = <Hue, HueTokens>{
  Hue.lime: HueTokens(
    Color(0xFFEAFF8A),
    Color(0xFFD2FB28),
    Color(0xFFA8CF00),
    Color(0xFFD2FB28),
    Color(0xFFE2FF5E),
    Color(0xFFC2EC0D),
    Color(0xFF0D1000),
  ),
  Hue.violet: HueTokens(
    Color(0xFFC3A8FF),
    Color(0xFF8F5BFF),
    Color(0xFF5A22CF),
    Color(0xFFBDA3FF),
    Color(0xFF783CF0),
    Color(0xFF5C22D4),
    Color(0xFFFFFFFF),
  ),
  Hue.azure: HueTokens(
    Color(0xFF9DBFFF),
    Color(0xFF3F7BFF),
    Color(0xFF1746D1),
    Color(0xFF8FB4FF),
    Color(0xFF2459E8),
    Color(0xFF1141D0),
    Color(0xFFFFFFFF),
  ),
  Hue.coral: HueTokens(
    Color(0xFFFFB3A1),
    Color(0xFFFF6647),
    Color(0xFFC93517),
    Color(0xFFFF8A70),
    Color(0xFFFF8468),
    Color(0xFFFF6242),
    Color(0xFF1C0500),
  ),
  Hue.orchid: HueTokens(
    Color(0xFFEDB8FF),
    Color(0xFFD56BFA),
    Color(0xFF9A2FC4),
    Color(0xFFE39CFF),
    Color(0xFFDF86FF),
    Color(0xFFC65CF0),
    Color(0xFF17001F),
  ),
  Hue.teal: HueTokens(
    Color(0xFF7FF0E0),
    Color(0xFF1FC9B5),
    Color(0xFF0A8A7B),
    Color(0xFF45DCCB),
    Color(0xFF45E3CF),
    Color(0xFF14BFAB),
    Color(0xFF00201B),
  ),
  Hue.aqua: HueTokens(
    Color(0xFFC0FBF3),
    Color(0xFF5FE3D3),
    Color(0xFF1CBCAB),
    Color(0xFF8FF0E4),
    Color(0xFF8FF3E6),
    Color(0xFF4FD9C8),
    Color(0xFF00201B),
  ),
  Hue.amber: HueTokens(
    Color(0xFFFFDC97),
    Color(0xFFFFB021),
    Color(0xFFB87400),
    Color(0xFFFFBF47),
    Color(0xFFFFC65A),
    Color(0xFFFFA60A),
    Color(0xFF1F1200),
  ),
  Hue.sky: HueTokens(
    Color(0xFFBFE3FF),
    Color(0xFF6BBCF5),
    Color(0xFF2D7FC0),
    Color(0xFF8FD0FF),
    Color(0xFF92D2FF),
    Color(0xFF5FB2F0),
    Color(0xFF001A2B),
  ),
  Hue.petrol: HueTokens(
    Color(0xFF4F9DB2),
    Color(0xFF1D6E86),
    Color(0xFF0A4557),
    Color(0xFF7FC4D6),
    Color(0xFF0E5870),
    Color(0xFF073645),
    Color(0xFFFFFFFF),
  ),
  Hue.graphite: HueTokens(
    Color(0xFF7C7E8A),
    Color(0xFF55575F),
    Color(0xFF35373D),
    Color(0xFFC6C8CF),
    Color(0xFF34363D),
    Color(0xFF202226),
    Color(0xFFFFFFFF),
  ),
};

abstract final class TypeScale {
  static const double s0 = 12;
  static const double s1 = 13;
  static const double s2 = 15;
  static const double s3 = 17;
  static const double s4 = 21;
  static const double s5 = 30;
  static const double s6 = 46;
  static const double s7 = 68;
}

abstract final class Corner {
  static const double mark = 6;
  static const double small = 12;
  static const double inner = 20;
  static const double tile = 28;
  static const double pill = 999;
}

abstract final class TimeTokens {
  static const quick = Duration(milliseconds: 180);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 320);
}

/// كلمات الحالة ← صبغتها (StatusHue بالويب).
const kStatusWords = <(Hue, List<String>)>[
  (Hue.graphite, ['غير ', 'لا يوجد', 'متوقف', 'مؤرشف']),
  (Hue.violet, ['انتظار', 'معلق', 'معلّق', 'مراجعة', 'اعتماد']),
  (Hue.sky, ['جديد', 'مسود', 'مخطط', 'مجدول']),
  (Hue.aqua, ['قيد', 'تنفيذ', 'جار', 'تجريب', 'تفاوض', 'صيانة']),
  (
    Hue.teal,
    [
      'يعمل',
      'تعمل',
      'متاح',
      'مؤكد',
      'حاضر',
      'انعقد',
      'على رأس',
      'منشور',
      'جاهز',
      'فعال',
      'فعّال',
      'نجح',
      'مفعّل',
      'مطبَّق',
      'منفَّذ',
      'مستعاد',
      'مُستعاد',
      'محلول',
      'مرحّل',
      'مسجل',
      'ملتزم',
      'المسار',
    ],
  ),
  (Hue.azure, ['مرسل', 'مُرسل', 'مشغول', 'عرض سعر', 'عميل']),
];
