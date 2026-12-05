import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Visual direction: deep ink + cool mint — calm commitment, not purple-AI or cream cliché.
abstract final class FocusColors {
  static const ink = Color(0xFF0B1210);
  static const inkElevated = Color(0xFF121A17);
  static const surface = Color(0xFF17201C);
  static const mist = Color(0xFF9BB5A8);
  static const mint = Color(0xFF5FE0B7);
  static const mintDim = Color(0xFF2A6B56);
  static const bone = Color(0xFFE8F0EB);
  static const broken = Color(0xFFD4896A);
  static const completed = Color(0xFF5FE0B7);
  static const line = Color(0xFF2A3832);
}

ThemeData buildFocusTheme() {
  final outfit = GoogleFonts.outfit();
  final fraunces = GoogleFonts.fraunces();

  TextStyle display(double size, {FontWeight weight = FontWeight.w600}) =>
      fraunces.copyWith(
        color: FocusColors.bone,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: -0.8,
        decoration: TextDecoration.none,
      );

  TextStyle body(
    double size, {
    Color color = FocusColors.mist,
    FontWeight weight = FontWeight.w400,
  }) =>
      outfit.copyWith(
        color: color,
        fontSize: size,
        fontWeight: weight,
        decoration: TextDecoration.none,
      );

  final textTheme = TextTheme(
    displayLarge: display(52, weight: FontWeight.w600),
    displayMedium: display(40, weight: FontWeight.w600),
    headlineLarge: display(32),
    headlineMedium: display(26, weight: FontWeight.w500),
    titleLarge: body(20, color: FocusColors.bone, weight: FontWeight.w600),
    titleMedium: body(16, color: FocusColors.bone, weight: FontWeight.w500),
    bodyLarge: body(16, color: FocusColors.bone),
    bodyMedium: body(14),
    bodySmall: body(12),
    labelLarge: body(14, color: FocusColors.ink, weight: FontWeight.w600)
        .copyWith(letterSpacing: 0.4),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: FocusColors.ink,
    colorScheme: const ColorScheme.dark(
      surface: FocusColors.inkElevated,
      primary: FocusColors.mint,
      onPrimary: FocusColors.ink,
      secondary: FocusColors.mintDim,
      onSecondary: FocusColors.bone,
      error: FocusColors.broken,
      onSurface: FocusColors.bone,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      foregroundColor: FocusColors.bone,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FocusColors.mint,
        foregroundColor: FocusColors.ink,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FocusColors.mist,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: FocusColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: FocusColors.mist),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FocusColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: FocusColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: FocusColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: FocusColors.mint),
      ),
    ),
    dividerColor: FocusColors.line,
  );
}
