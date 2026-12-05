import 'package:material_ui/material_ui.dart';

/// 8-bit monochrome palette (black / white / gray).
abstract final class FocusColors {
  static const black = Color(0xFF000000);
  static const nearBlack = Color(0xFF0A0A0A);
  static const elevated = Color(0xFF121212);
  static const surface = Color(0xFF1A1A1A);
  static const line = Color(0xFF3A3A3A);
  static const muted = Color(0xFF8A8A8A);
  static const soft = Color(0xFFC0C0C0);
  static const white = Color(0xFFFFFFFF);

  static const ink = black;
  static const inkElevated = elevated;
  static const mist = muted;
  static const bone = white;
  static const mint = white;
  static const mintDim = Color(0xFF5A5A5A);
  static const broken = soft;
  static const completed = white;
}

/// Bundled Press Start 2P (OFL) — not fetched at runtime.
const String kPixelFontFamily = 'PressStart2P';

ThemeData buildFocusTheme() {
  TextStyle pixel(
    double size, {
    Color color = FocusColors.white,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: kPixelFontFamily,
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        decoration: TextDecoration.none,
      );

  final textTheme = TextTheme(
    displayLarge: pixel(28, height: 1.2),
    displayMedium: pixel(22, height: 1.2),
    headlineLarge: pixel(16, height: 1.3),
    headlineMedium: pixel(14, height: 1.35),
    titleLarge: pixel(12, height: 1.4),
    titleMedium: pixel(11, color: FocusColors.white, height: 1.4),
    bodyLarge: pixel(10, color: FocusColors.soft, height: 1.55),
    bodyMedium: pixel(9, color: FocusColors.muted, height: 1.55),
    bodySmall: pixel(8, color: FocusColors.mintDim, height: 1.5),
    labelLarge: pixel(10, color: FocusColors.black, height: 1.2),
  );

  const sharp = BorderRadius.zero;

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: kPixelFontFamily,
    scaffoldBackgroundColor: FocusColors.black,
    colorScheme: const ColorScheme.dark(
      surface: FocusColors.elevated,
      primary: FocusColors.white,
      onPrimary: FocusColors.black,
      secondary: FocusColors.soft,
      onSecondary: FocusColors.black,
      error: FocusColors.soft,
      onSurface: FocusColors.white,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      foregroundColor: FocusColors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FocusColors.white,
        foregroundColor: FocusColors.black,
        disabledBackgroundColor: FocusColors.surface,
        disabledForegroundColor: FocusColors.mintDim,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(borderRadius: sharp),
        side: const BorderSide(color: FocusColors.white, width: 3),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FocusColors.white,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: FocusColors.white, width: 3),
        shape: const RoundedRectangleBorder(borderRadius: sharp),
        textStyle: textTheme.titleMedium,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: FocusColors.muted,
        textStyle: textTheme.bodySmall,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FocusColors.surface,
      border: const OutlineInputBorder(
        borderRadius: sharp,
        borderSide: BorderSide(color: FocusColors.white, width: 2),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: sharp,
        borderSide: BorderSide(color: FocusColors.line, width: 2),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: sharp,
        borderSide: BorderSide(color: FocusColors.white, width: 3),
      ),
    ),
    dividerColor: FocusColors.line,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: FocusColors.white,
    ),
  );
}
