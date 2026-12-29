/// رموز نظام تصميم Lynomia (LDS) على الجوال — القيم نفسها في `public/css/app.css`
/// بالويب، فاللون والدلالة واحدان على السطحين. الشاشات تستهلك ولا تعرّف.
library;

import 'package:flutter/material.dart';

/// دلالة الحالة — لا لون بلا معنى.
enum Tone { neutral, brand, ok, warn, bad, info }

@immutable
class LynColors extends ThemeExtension<LynColors> {
  const LynColors({
    required this.brand,
    required this.brandSoft,
    required this.hot,
    required this.ground,
    required this.card,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkSoft,
    required this.petrol,
    required this.petrolRaised,
    required this.onPetrol,
    required this.onPetrolSoft,
    required this.ok,
    required this.okBg,
    required this.bad,
    required this.badBg,
    required this.warn,
    required this.warnBg,
    required this.info,
    required this.infoBg,
    required this.series,
  });

  static const light = LynColors(
    brand: Color(0xFF0E7C66),
    brandSoft: Color(0xFFDDEFE9),
    hot: Color(0xFFE2A336),
    ground: Color(0xFFF1F4F3),
    card: Color(0xFFFFFFFF),
    line: Color(0xFFDCE4E1),
    lineStrong: Color(0xFFC3CFCB),
    ink: Color(0xFF10231F),
    inkSoft: Color(0xFF566863),
    petrol: Color(0xFF0B1F1B),
    petrolRaised: Color(0xFF15302A),
    onPetrol: Color(0xFFFFFFFF),
    onPetrolSoft: Color(0xFFA9BDB7),
    ok: Color(0xFF157347),
    okBg: Color(0xFFDFF2E7),
    bad: Color(0xFFB3372B),
    badBg: Color(0xFFFBE7E3),
    warn: Color(0xFF8A5A06),
    warnBg: Color(0xFFFBF0D5),
    info: Color(0xFF1F5F9E),
    infoBg: Color(0xFFE1ECF7),
    series: _series,
  );

  static const dark = LynColors(
    brand: Color(0xFF2FB79A),
    brandSoft: Color(0xFF12352B),
    hot: Color(0xFFE2A336),
    ground: Color(0xFF0A1412),
    card: Color(0xFF101E1B),
    line: Color(0xFF20332E),
    lineStrong: Color(0xFF32483F),
    ink: Color(0xFFE4EEEA),
    inkSoft: Color(0xFF93A7A0),
    petrol: Color(0xFF07110F),
    petrolRaised: Color(0xFF122723),
    onPetrol: Color(0xFFFFFFFF),
    onPetrolSoft: Color(0xFF93A7A0),
    ok: Color(0xFF5BD79B),
    okBg: Color(0xFF103323),
    bad: Color(0xFFF08A7A),
    badBg: Color(0xFF3A1A15),
    warn: Color(0xFFEFC04B),
    warnBg: Color(0xFF382C0E),
    info: Color(0xFF7FB5EA),
    infoBg: Color(0xFF142C44),
    series: _series,
  );

  static const _series = [
    Color(0xFF0E7C66),
    Color(0xFFE2A336),
    Color(0xFF3F6FB0),
    Color(0xFFC4553F),
    Color(0xFF7A62B3),
    Color(0xFF6B8F3A),
  ];

  final Color brand, brandSoft;

  /// الزعفران: «أنت هنا» و«الدور عليك» وحدهما — لا يُستعمل زينة.
  final Color hot;
  final Color ground, card, line, lineStrong, ink, inkSoft;
  final Color petrol, petrolRaised, onPetrol, onPetrolSoft;
  final Color ok, okBg, bad, badBg, warn, warnBg, info, infoBg;
  final List<Color> series;

  Color fg(Tone t) => switch (t) {
    Tone.neutral => inkSoft,
    Tone.brand => brand,
    Tone.ok => ok,
    Tone.warn => warn,
    Tone.bad => bad,
    Tone.info => info,
  };

  Color bg(Tone t) => switch (t) {
    Tone.neutral => line,
    Tone.brand => brandSoft,
    Tone.ok => okBg,
    Tone.warn => warnBg,
    Tone.bad => badBg,
    Tone.info => infoBg,
  };

  @override
  LynColors copyWith() => this;

  @override
  LynColors lerp(LynColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// إيقاع المسافات (4/8).
abstract final class Gap {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32;
}

abstract final class Radii {
  static const double s = 8, m = 12, l = 18;
}

/// مدد الحركة ومنحناها — لا مدة مرتجلة في شاشة.
abstract final class Motion {
  static const fast = Duration(milliseconds: 140);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 520);
  static const curve = Cubic(.2, .7, .3, 1);

  /// «تقليل الحركة» في النظام يصفّر المدة — الحالة النهائية تظهر فوراً.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

extension LynContext on BuildContext {
  LynColors get lyn => Theme.of(this).extension<LynColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

/// نبرة حالة خادمية من كلمتها (مفردات `hub_tone` بالويب مع فصل «جارٍ» عن «منتظر») — عرض لا قرار.
Tone toneOf(String? status) {
  final s = status ?? '';
  bool any(List<String> words) => words.any(s.contains);
  if (s.isEmpty) return Tone.neutral;
  if (s.startsWith('غير ')) return Tone.warn; // «غير مدفوعة» ليست «مدفوعة»
  if (any(const [
    'مرفوض', 'ملغ', 'متأخر', 'فشل', 'منته', 'معطل', 'عاجل', 'مفقود', //
    'موقوف', 'خسر', 'حرج', 'متعثر',
  ])) {
    return Tone.bad;
  }
  if (any(const [
    'معلق', 'معلّق', 'انتظار', 'مراجعة', 'تحذير', 'مسودة', 'جزئي', 'جزئياً', //
    'صيانة', 'توقف', 'للتعديل', 'مؤجل',
  ])) {
    return Tone.warn;
  }
  if (any(const [
    'منجز', 'معتمد', 'نشط', 'مدفوع', 'مكتمل', 'مقبول', 'فعال', 'فعّال', //
    'ساري', 'سارية', 'مغلق', 'محلول', 'موجود', 'مستلم', 'على رأس', 'نجح',
  ])) {
    return Tone.ok;
  }
  if (any(const ['جار', 'قيد', 'تنفيذ', 'مرسل', 'جديد', 'مفتوح', 'تخطيط'])) {
    return Tone.info;
  }
  return Tone.neutral;
}

/// نبرة رمزية خادمية (`ok|wn|bad|info|g`).
Tone toneKey(String? k) => switch (k) {
  'ok' => Tone.ok,
  'wn' || 'warn' => Tone.warn,
  'bad' || 'off' || 'dead' => Tone.bad,
  'info' => Tone.info,
  _ => Tone.neutral,
};
