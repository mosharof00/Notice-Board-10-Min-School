import 'package:flutter/painting.dart';

/// Raw colour values. Widgets never use these directly: they read the
/// [ColorScheme] or [AppColors] from the theme, so light and dark mode stay
/// consistent.
///
/// Brand palette from the brief: #0891B2 · #E6F6FA · #0F2530 · #E5484D.
abstract final class AppPalette {
  // Brand
  static const Color cyan = Color(0xFF0891B2);

  /// Darker cyan for small text and filled controls with white labels.
  /// [cyan] on white is 3.7:1, below WCAG AA for body text; this is 5.4:1.
  static const Color cyanStrong = Color(0xFF0E7490);
  static const Color cyanLight = Color(0xFF38C6E0);
  static const Color mist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);
  static const Color coralLight = Color(0xFFFF6B6F);
  static const Color amber = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFB45309);
  static const Color white = Color(0xFFFFFFFF);

  // Light neutrals
  static const Color lightBackground = Color(0xFFF5F9FA);
  static const Color lightReadSurface = Color(0xFFF9FBFC);
  static const Color lightMuted = Color(0xFF5A6B73);
  static const Color lightOutline = Color(0xFFCBD8DD);
  static const Color lightOutlineVariant = Color(0xFFE2EAED);
  static const Color lightErrorSoft = Color(0xFFFDECEC);
  static const Color lightSkeleton = Color(0xFFE4ECEF);
  static const Color lightSkeletonHighlight = Color(0xFFF3F7F8);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0A171D);
  static const Color darkReadSurface = Color(0xFF0C1E26);
  static const Color darkBrandSoft = Color(0xFF0E3A47);
  static const Color darkMuted = Color(0xFF9BB0B9);
  static const Color darkOutline = Color(0xFF2A4652);
  static const Color darkOutlineVariant = Color(0xFF1B3440);
  static const Color darkErrorSoft = Color(0xFF3A1C20);
  static const Color darkSkeleton = Color(0xFF17323E);
  static const Color darkSkeletonHighlight = Color(0xFF214552);
}
