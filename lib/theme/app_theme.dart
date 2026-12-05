import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Strict monochrome: black, white, gray only.
abstract final class FocusColors {
  static const black = Color(0xFF000000);
  static const nearBlack = Color(0xFF0A0A0A);
  static const elevated = Color(0xFF121212);
  static const surface = Color(0xFF1C1C1C);
  static const line = Color(0xFF2C2C2C);
  static const muted = Color(0xFF8A8A8A);
  static const soft = Color(0xFFB8B8B8);
  static const white = Color(0xFFFFFFFF);

  // Semantic aliases (all grayscale).
  static const ink = black;
  static const inkElevated = elevated;
  static const mist = muted;
  static const bone = white;
  static const mint = white;
  static const mintDim = Color(0xFF6A6A6A);
  static const broken = soft;
  static const completed = white;
}

ThemeData buildFocusTheme() {
  final sans = GoogleFonts.outfit();
  final display = GoogleFonts.fraunces();

  TextStyle headline(double size, {FontWeight weight = FontWeight.w600}) =>
      display.copyWith(
        color: FocusColors.white,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: -1.0,
        height: 1.1,
        decoration: TextDecoration.none,
      );

  TextStyle body(
    double size, {
    Color color = FocusColors.muted,
    FontWeight weight = FontWeight.w400,
  }) =>
      sans.copyWith(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: 1.4,
        decoration: TextDecoration.none,
      );

  final textTheme = TextTheme(
    displayLarge: headline(56, weight: FontWeight.w600),
    displayMedium: headline(42, weight: FontWeight.w600),
    headlineLarge: headline(34),
    headlineMedium: headline(28, weight: FontWeight.w500),
    titleLarge: body(20, color: FocusColors.white, weight: FontWeight.w600),
    titleMedium: body(16, color: FocusColors.white, weight: FontWeight.w500),
    bodyLarge: body(16, color: FocusColors.soft),
    bodyMedium: body(14),
    bodySmall: body(12, color: FocusColors.mintDim),
    labelLarge: body(15, color: FocusColors.black, weight: FontWeight.w600)
        .copyWith(letterSpacing: 0.2),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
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
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FocusColors.white,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: FocusColors.white, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: FocusColors.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FocusColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FocusColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FocusColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FocusColors.white),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FocusColors.soft),
      ),
    ),
    dividerColor: FocusColors.line,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: FocusColors.white,
    ),
  );
}
