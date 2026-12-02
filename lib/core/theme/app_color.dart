import 'package:flutter/material.dart';

/// Token warna Atelier Retail yang memenuhi standar kontras WCAG AA.
abstract final class AppColor {
  static const Color surface = Color(0xFFF6F3EE);
  static const Color card = Color(0xFFFFFFFF);
  static const Color imageStage = Color(0xFFEFE9E0);
  static const Color border = Color(0xFFE3DDD3);
  static const Color outline = Color(0xFF786F66);

  static const Color ink = Color(0xFF171412);
  static const Color inkMuted = Color(0xFF5E564E);

  static const Color primary = Color(0xFFB84A27);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFF4E5DF);
  static const Color onPrimaryContainer = Color(0xFF7D2E15);

  static const Color rating = Color(0xFF9A5B13);
  static const Color inStockBg = Color(0xFFE7F2EB);
  static const Color inStockText = Color(0xFF215738);

  static const Color error = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorBg = Color(0xFFFCECEB);

  static const Color splashBg = Color(0xFF171412);
  static const Color splashMarkBorder = Color(0x59E88D6D);
  static const Color splashSubtitle = Color(0xFFD6CFC6);
  static const Color splashTrackBg = Color(0xFF2D2824);

  static const Color skeletonBase = Color(0xFFE7E0D5);
  static const Color skeletonHighlight = Color(0xFFFAF8F5);

  static const Color white = Color(0xFFFFFFFF);

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: inkMuted,
    onSecondary: white,
    secondaryContainer: imageStage,
    onSecondaryContainer: ink,
    error: error,
    onError: onError,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: inkMuted,
    surfaceContainerLowest: card,
    surfaceContainerHigh: imageStage,
    outline: outline,
    outlineVariant: border,
  );
}
