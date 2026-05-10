import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInsets {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  static const double radiusSm = 8.0;
  static const double radius = 14.0;
  static const double radiusLg = 24.0;
}


class AppTheme {
  AppTheme._();

  // ── Brand Palette ────────────────────────────────────────────
  static const Color blue        = Color(0xFF1A7FE8);
  static const Color blueLight   = Color(0xFF4FA3F7);
  static const Color blueDark    = Color(0xFF0D5CB5);
  static const Color teal        = Color(0xFF2ECFB8);
  static const Color tealLight   = Color(0xFF5EEADA);
  static const Color tealDark    = Color(0xFF1A9E8A);

  // ── Neutrals ─────────────────────────────────────────────────
  static const Color bgDeep      = Color(0xFF040912);
  static const Color bgDark      = Color(0xFF080E1E);
  static const Color bgCard      = Color(0xFF0D1628);
  static const Color bgCardLight = Color(0xFF111D34);
  static const Color border      = Color(0xFF1E2E4A);
  static const Color borderGlow  = Color(0xFF1A3A6A);

  // ── Text ─────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0BDD4);
  static const Color textHint      = Color(0xFF4A5A7A);
  static const Color textDisabled  = Color(0xFF2A3A5A);

  // ── Semantic ─────────────────────────────────────────────────
  static const Color error   = Color(0xFFFF4E6A);
  static const Color success = Color(0xFF2ECFB8);
  static const Color warning = Color(0xFFFFB84D);

  // ── Gradients ────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blue, teal],
  );

  static const LinearGradient brandGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [blue, teal],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF1A7FE8), Color(0xFF2ECFB8)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F1A30), Color(0xFF080E1E)],
  );

  // ── Shadows ──────────────────────────────────────────────────
  static List<BoxShadow> get glowShadow => [
    BoxShadow(
      color: blue.withOpacity(0.30),
      blurRadius: 32,
      spreadRadius: -4,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: teal.withOpacity(0.12),
      blurRadius: 64,
      spreadRadius: -8,
      offset: const Offset(0, 16),
    ),
  ];

  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: blue.withOpacity(0.45),
      blurRadius: 20,
      spreadRadius: -4,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.5),
      blurRadius: 40,
      spreadRadius: 0,
      offset: const Offset(0, 20),
    ),
    BoxShadow(
      color: blue.withOpacity(0.08),
      blurRadius: 80,
      spreadRadius: 0,
      offset: const Offset(0, 0),
    ),
  ];

  // ── Typography ───────────────────────────────────────────────
  static TextStyle get displayLarge => const TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static TextStyle get displayMedium => const TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static TextStyle get headingLarge => const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  static TextStyle get headingMedium => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.2,
  );

  static TextStyle get bodyLarge => const TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
  );

  static TextStyle get bodyMedium => const TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
  );

  static TextStyle get labelLarge => const TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.1,
  );

  static TextStyle get labelMedium => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.2,
  );

  static TextStyle get caption => const TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    color: textHint,
    letterSpacing: 0.3,
  );

  // ── Input Decoration ─────────────────────────────────────────
  static InputDecoration fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: textHint,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Icon(icon, color: textHint, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 52),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.transparent,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    );
  }

  // ── Theme Data ───────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bgDeep,
    colorScheme: const ColorScheme.dark(
      primary: blue,
      secondary: teal,
      surface: bgCard,
      error: error,
    ),
    fontFamily: 'SF Pro Display',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
    ),
    textTheme: TextTheme(
      displayLarge: displayLarge,
      displayMedium: displayMedium,
      headlineLarge: headingLarge,
      headlineMedium: headingMedium,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      labelLarge: labelLarge,
      labelMedium: labelMedium,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: bgCardLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
    ),
  );
}