/// رموز نظام التصميم على الجوال — القيم مولَّدة من `design/tokens.json` بالويب
/// (`tokens.g.dart`)، فاللون والدلالة واحدان على السطحين. الشاشات تستهلك ولا تعرّف.
library;

import 'package:flutter/material.dart';

import 'tokens.g.dart';

export 'tokens.g.dart' show Hue, HueTokens, Corner;

/// دلالة الحالة — لا لون بلا معنى.
enum Tone { neutral, brand, ok, warn, bad, info }

@immutable
class LynColors extends ThemeExtension<LynColors> {
  const LynColors._({
    required this.dark,
    required this.ground,
    required this.card,
    required this.up,
    required this.float,
    required this.line,
    required this.lineStrong,
    required this.body,
    required this.ink,
    required this.inkSoft,
    required this.ink3,
    required this.brand,
    required this.onBrand,
    required this.signalInk,
    required this.ok,
    required this.warn,
    required this.bad,
    required this.scrim,
    required this.hues,
  });

  static const light = LynColors._(
    dark: false,
    ground: LightTokens.page,
    card: LightTokens.tile,
    up: LightTokens.up,
    float: LightTokens.float,
    line: LightTokens.line,
    lineStrong: LightTokens.edge,
    body: LightTokens.body,
    ink: LightTokens.text,
    inkSoft: LightTokens.text2,
    ink3: LightTokens.text3,
    brand: LightTokens.bone,
    onBrand: LightTokens.onBone,
    signalInk: LightTokens.signalInk,
    ok: LightTokens.good,
    warn: LightTokens.watch,
    bad: LightTokens.critical,
    scrim: LightTokens.scrim,
    hues: kLightHues,
  );

  static const darkColors = LynColors._(
    dark: true,
    ground: DarkTokens.page,
    card: DarkTokens.tile,
    up: DarkTokens.up,
    float: DarkTokens.float,
    line: DarkTokens.line,
    lineStrong: DarkTokens.edge,
    body: DarkTokens.body,
    ink: DarkTokens.text,
    inkSoft: DarkTokens.text2,
    ink3: DarkTokens.text3,
    brand: DarkTokens.bone,
    onBrand: DarkTokens.onBone,
    signalInk: DarkTokens.signalInk,
    ok: DarkTokens.good,
    warn: DarkTokens.watch,
    bad: DarkTokens.critical,
    scrim: DarkTokens.scrim,
    hues: kDarkHues,
  );

  final bool dark;

  /// الأرض، البلاطة، وما ارتفع عليها، وما يطفو فوق الصفحة.
  final Color ground, card, up, float;

  /// `line` فاصل صفوف، و`lineStrong` حد حقل (3:1)، و`body` ملء علامة ساكنة.
  final Color line, lineStrong, body;
  final Color ink, inkSoft, ink3;

  /// «العظم»: أسود على الفاتح وأبيض على الداكن — الفعل الرئيس والمختار.
  final Color brand, onBrand;
  final Color signalInk, ok, warn, bad, scrim;
  final Map<Hue, HueTokens> hues;

  /// الإشارة: «الآن» و«الدور عليك» وحدهما — لا تُستعمل زينة.
  Color get hot => LightTokens.signal;
  Color get onHot => LightTokens.onSignal;
  Color get info => hue(Hue.azure).ink;

  HueTokens hue(Hue h) => hues[h]!;

  /// صبغة باهتة فوق البلاطة، يُقرأ عليها حبر الصبغة نفسها.
  Color wash(Hue h) =>
      Color.alphaBlend(hue(h).mark.withValues(alpha: dark ? .2 : .13), card);

  Color fg(Tone t) => switch (t) {
    Tone.neutral => inkSoft,
    Tone.brand => ink,
    Tone.ok => ok,
    Tone.warn => warn,
    Tone.bad => bad,
    Tone.info => info,
  };

  Color bg(Tone t) => switch (t) {
    Tone.neutral || Tone.brand => up,
    _ => Color.alphaBlend(fg(t).withValues(alpha: dark ? .16 : .1), card),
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
  static const double s = Corner.small, m = 16, l = Corner.inner;
}

/// مدد الحركة ومنحناها — لا مدة مرتجلة في شاشة.
abstract final class Motion {
  static const fast = TimeTokens.quick;
  static const base = TimeTokens.base;
  static const slow = TimeTokens.slow;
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

/// صبغة الحالة من كلمتها كما بالويب (`StatusHue`): الانتظار بنفسجي، والجاري
/// مائي، وما يعمل فيروزي، والمتأخر مرجاني. اللون لا يأتي وحده أبداً.
Hue statusHue(String? status) {
  final s = status ?? '';
  for (final (hue, words) in kStatusWords) {
    if (words.any(s.contains)) return hue;
  }
  return switch (toneOf(s)) {
    Tone.ok => Hue.teal,
    Tone.bad => Hue.coral,
    Tone.warn => Hue.amber,
    Tone.info => Hue.azure,
    _ => Hue.graphite,
  };
}

/// صبغة الدلالة — لرسم العلامات والأيقونات لا للنص.
Hue toneHue(Tone t) => switch (t) {
  Tone.ok => Hue.teal,
  Tone.warn => Hue.amber,
  Tone.bad => Hue.coral,
  Tone.info => Hue.azure,
  _ => Hue.graphite,
};

/// صبغة ثابتة لاسم (شخص، شركة) — لا تتغير بين الشاشات والتشغيلات.
Hue nameHue(String name) {
  const hues = [
    Hue.orchid, Hue.teal, Hue.azure, Hue.coral, Hue.violet, Hue.amber, //
    Hue.sky, Hue.petrol,
  ];
  return hues[name.runes.fold(7, (a, r) => (a * 31 + r) & 0xffffff) %
      hues.length];
}
