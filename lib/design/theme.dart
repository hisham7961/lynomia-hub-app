/// سمة التطبيق من الرموز — كل مكوّن Material مضبوط هنا مرة واحدة.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';
import 'tokens.g.dart' show TypeScale;

/// رموز الخادم التعبيرية (📁 ✅ …) تُرسم أيقونات خطية كما بالويب.
const kFontFallback = ['Alexandria', 'LynomiaEmoji'];

/// Geist للاتيني والأرقام، وما غاب عنه (العربية) يأتي من Alexandria.
const kFont = 'Geist';

/// تراخيص الخطوط والأيقونات في شاشة التراخيص الأصيلة.
void registerLynomiaLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in const [
      ('Alexandria (font)', 'alexandria.LICENSE'),
      ('Geist (font)', 'geist.LICENSE'),
      ('Lucide (icons)', 'lucide.LICENSE'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        pkg,
      ], await rootBundle.loadString('assets/fonts/$file'));
    }
  });
}

ThemeData lynTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? LynColors.darkColors : LynColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brand,
    onPrimary: c.onBrand,
    primaryContainer: c.up,
    onPrimaryContainer: c.ink,
    secondary: c.inkSoft,
    onSecondary: c.card,
    secondaryContainer: c.up,
    onSecondaryContainer: c.ink,
    tertiary: c.hot,
    onTertiary: c.onHot,
    error: c.bad,
    onError: dark ? Colors.black : Colors.white,
    errorContainer: c.bg(Tone.bad),
    onErrorContainer: c.bad,
    surface: c.ground,
    onSurface: c.ink,
    onSurfaceVariant: c.inkSoft,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.up,
    surfaceContainerHighest: c.up,
    outline: c.lineStrong,
    outlineVariant: c.line,
    inverseSurface: c.ink,
    onInverseSurface: c.card,
    shadow: Colors.black,
  );

  TextStyle body(double size, FontWeight w, {double h = 1.55, Color? color}) =>
      TextStyle(
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
        fontSize: size,
        fontWeight: w,
        height: h,
        color: color ?? c.ink,
      );
  TextStyle head(double size, {double h = 1.35}) => TextStyle(
    fontFamily: kFont,
    fontFamilyFallback: kFontFallback,
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: h,
    color: c.ink,
  );

  // السلم من design/tokens.json: 12 · 13 · 15 · 17 · 21 · 30 · 46 — لا نص دون 12.
  final text = TextTheme(
    displayMedium: head(TypeScale.s6, h: 1.1),
    displaySmall: head(36, h: 1.15),
    headlineMedium: head(TypeScale.s5, h: 1.2),
    headlineSmall: head(24, h: 1.3),
    titleLarge: head(TypeScale.s4),
    titleMedium: head(TypeScale.s3),
    titleSmall: body(TypeScale.s2, FontWeight.w600),
    bodyLarge: body(16, FontWeight.w400, h: 1.7),
    bodyMedium: body(TypeScale.s2, FontWeight.w400),
    bodySmall: body(TypeScale.s1, FontWeight.w400, color: c.inkSoft),
    labelLarge: body(TypeScale.s2, FontWeight.w600, h: 1.3),
    labelMedium: body(TypeScale.s1, FontWeight.w500, h: 1.3),
    labelSmall: body(TypeScale.s0, FontWeight.w500, h: 1.35, color: c.ink3),
  );

  const pill = StadiumBorder();
  OutlineInputBorder field(Color color, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.m),
    borderSide: BorderSide(color: color, width: w),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    fontFamily: kFont,
    fontFamilyFallback: kFontFallback,
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: c.inkSoft, size: 20),
    appBarTheme: AppBarTheme(
      backgroundColor: c.ground,
      foregroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: c.ink, size: 22),
      systemOverlayStyle: dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Corner.tile),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.inkSoft,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: Gap.l),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        // رأسياً: نص من سطرين (شاشة ضيقة، خط مكبَّر) لا يلامس حافة الزر.
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: Gap.s),
        shape: pill,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        // رأسياً: نص من سطرين (شاشة ضيقة، خط مكبَّر) لا يلامس حافة الزر.
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: Gap.s),
        shape: pill,
        foregroundColor: c.ink,
        side: BorderSide(color: c.lineStrong),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: pill,
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.brand,
      foregroundColor: c.onBrand,
      elevation: 0,
      highlightElevation: 0,
      shape: pill,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.up,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: field(c.lineStrong),
      enabledBorder: field(c.lineStrong),
      focusedBorder: field(c.brand, 2),
      errorBorder: field(c.bad),
      focusedErrorBorder: field(c.bad, 2),
      hintStyle: text.bodyMedium!.copyWith(color: c.inkSoft),
      labelStyle: text.bodyMedium!.copyWith(color: c.inkSoft),
      prefixIconColor: c.inkSoft,
      suffixIconColor: c.inkSoft,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: c.brand,
      side: BorderSide.none,
      // رقاقة الاختيار المتعدد تأخذ هذا في الحالين، فاللون يتبع حالها.
      labelStyle: text.labelMedium!.copyWith(
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onBrand : c.ink,
        ),
      ),
      secondaryLabelStyle: text.labelMedium!.copyWith(color: c.onBrand),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      shape: const StadiumBorder(),
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        side: WidgetStatePropertyAll(BorderSide(color: c.lineStrong)),
        shape: WidgetStatePropertyAll(pill),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge!.copyWith(
        fontWeight: FontWeight.w500,
      ),
      labelColor: c.ink,
      unselectedLabelColor: c.inkSoft,
      dividerColor: c.line,
      tabAlignment: TabAlignment.start,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: c.brand, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.float,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Corner.tile),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.float,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.lineStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Corner.tile)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.ground),
      actionTextColor: c.hot,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.m),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: c.bad,
      textColor: scheme.onError,
      textStyle: text.labelSmall!.copyWith(fontWeight: FontWeight.w600),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.brand,
      linearTrackColor: c.body,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
