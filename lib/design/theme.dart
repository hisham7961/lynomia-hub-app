/// سمة التطبيق من الرموز — كل مكوّن Material مضبوط هنا مرة واحدة.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// رموز الخادم التعبيرية (📁 ✅ …) تُرسم أيقونات خطية كما بالويب.
const kFontFallback = ['LynomiaEmoji'];
const kDisplayFont = 'Alexandria';

/// تراخيص الخطوط والأيقونات في شاشة التراخيص الأصيلة.
void registerLynomiaLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in const [
      ('Alexandria (font)', 'alexandria.LICENSE'),
      ('IBM Plex Sans Arabic (font)', 'plex.LICENSE'),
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
  final c = dark ? LynColors.dark : LynColors.light;
  final onBrand = dark ? const Color(0xFF06231C) : Colors.white;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brand,
    onPrimary: onBrand,
    primaryContainer: c.brandSoft,
    onPrimaryContainer: c.ink,
    secondary: c.inkSoft,
    onSecondary: c.card,
    secondaryContainer: c.brandSoft,
    onSecondaryContainer: c.ink,
    tertiary: c.hot,
    onTertiary: const Color(0xFF241800),
    error: c.bad,
    onError: dark ? const Color(0xFF2A0D08) : Colors.white,
    errorContainer: c.badBg,
    onErrorContainer: c.bad,
    surface: c.ground,
    onSurface: c.ink,
    onSurfaceVariant: c.inkSoft,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.line,
    outline: c.lineStrong,
    outlineVariant: c.line,
    inverseSurface: c.ink,
    onInverseSurface: c.card,
    shadow: Colors.black,
  );

  TextStyle body(double size, FontWeight w, {double h = 1.55, Color? color}) =>
      TextStyle(
        fontFamily: 'PlexArabic',
        fontFamilyFallback: kFontFallback,
        fontSize: size,
        fontWeight: w,
        height: h,
        color: color ?? c.ink,
      );
  TextStyle head(double size, {double h = 1.35}) => TextStyle(
    fontFamily: kDisplayFont,
    fontFamilyFallback: kFontFallback,
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: h,
    color: c.ink,
  );

  final text = TextTheme(
    displaySmall: head(34, h: 1.15),
    headlineMedium: head(26, h: 1.25),
    headlineSmall: head(22, h: 1.3),
    titleLarge: head(19),
    titleMedium: head(15.5),
    titleSmall: body(14, FontWeight.w600),
    bodyLarge: body(16, FontWeight.w400),
    bodyMedium: body(14.5, FontWeight.w400),
    bodySmall: body(12.5, FontWeight.w400, color: c.inkSoft),
    labelLarge: body(14.5, FontWeight.w600, h: 1.3),
    labelMedium: body(12.5, FontWeight.w500, h: 1.3),
    labelSmall: body(11.5, FontWeight.w500, h: 1.3, color: c.inkSoft),
  );

  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Radii.m),
  );
  OutlineInputBorder field(Color color, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.m),
    borderSide: BorderSide(color: color, width: w),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    fontFamily: 'PlexArabic',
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
        borderRadius: BorderRadius.circular(Radii.l),
        side: BorderSide(color: c.line),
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
        shape: shape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: shape,
        foregroundColor: c.ink,
        side: BorderSide(color: c.lineStrong),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: shape,
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.brand,
      foregroundColor: onBrand,
      elevation: 2,
      shape: shape,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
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
      selectedColor: c.brandSoft,
      side: BorderSide(color: c.lineStrong),
      labelStyle: text.labelMedium,
      shape: const StadiumBorder(),
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        side: WidgetStatePropertyAll(BorderSide(color: c.lineStrong)),
        shape: WidgetStatePropertyAll(shape),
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
        borderSide: BorderSide(color: c.hot, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.l),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.lineStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.l)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.card),
      actionTextColor: c.hot,
      shape: shape,
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: c.bad,
      textColor: scheme.onError,
      textStyle: text.labelSmall!.copyWith(fontWeight: FontWeight.w600),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.brand,
      linearTrackColor: c.line,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
