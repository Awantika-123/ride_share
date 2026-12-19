import 'package:flutter/material.dart';

/// SafarShare Refined Palette — Golden Yellow + Obsidian Charcoal + Crisp Neutral White.
/// Inspired by modern high-contrast mobility apps (clean gray canvas, bold yellow CTAs,
/// dark graphite typography, and warm amber-cream highlight surfaces).
class AppColors {
  AppColors._();

  // Brand & Semantic Accents
  static const brandSky = Color(0xFFFFC107);
  static const success = Color(0xFF059669);
  static const onSuccess = Color(0xFFFFFFFF);
  static const warning = Color(0xFFD97706);
  static const onWarning = Color(0xFFFFFFFF);

  // Light Mode Palette — Crisp Neutral + Golden Yellow + Obsidian
  static const primary = Color(0xFFF5B700); // Signature Golden Yellow
  static const primaryDark = Color(0xFFD99E00);
  static const primaryLight = Color(0xFFFFE07D);
  static const primaryContainer = Color(0xFFFFC517);
  static const onPrimaryContainer = Color(0xFF111827);

  static const secondary = Color(0xFF111827); // Deep Obsidian for high-contrast accents
  static const secondaryContainer = Color(0xFFFFF5D1); // Soft warm butter-yellow tint
  static const onSecondaryContainer = Color(0xFF1F2937);

  static const tertiary = Color(0xFFB45309); // Rich readable amber for small text & stars
  static const tertiaryContainer = Color(0xFFFEF3C7);
  static const onTertiaryContainer = Color(0xFF78350F);

  // Backgrounds & Surfaces (Clean neutral gray canvas makes yellow pop!)
  static const background = Color(0xFFF6F7F9);
  static const onBackground = Color(0xFF111827);
  static const surface = Color(0xFFF6F7F9);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF3F4F6);
  static const surfaceContainer = Color(0xFFECEDF0);
  static const surfaceContainerHigh = Color(0xFFE5E7EB);
  static const surfaceContainerHighest = Color(0xFFD1D5DB);
  static const surfaceVariant = Color(0xFFE5E7EB);

  // Text
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF4B5563);

  // Borders & Errors
  static const error = Color(0xFFDC2626);
  static const errorContainer = Color(0xFFFEE2E2);
  static const onErrorContainer = Color(0xFF991B1B);
  static const outline = Color(0xFF9CA3AF);
  static const outlineVariant = Color(0xFFE5E7EB);
  static const divider = Color(0xFFE5E7EB);

  static const lightScheme = ColorScheme.light(
    primary: primary,
    onPrimary: Color(0xFF111827),
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,

    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,

    tertiary: tertiary,
    onTertiary: Colors.white,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer,

    error: error,
    onError: Colors.white,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,

    surface: surface,
    onSurface: onBackground,
    onSurfaceVariant: textSecondary,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,

    outline: outline,
    outlineVariant: outlineVariant,

    shadow: Colors.black,
    scrim: Colors.black54,
    inverseSurface: Color(0xFF1F2937),
    onInverseSurface: Color(0xFFF9FAFB),
    inversePrimary: Color(0xFFFFD859),
    surfaceTint: primary,
  );

  static const darkScheme = ColorScheme.dark(
    primary: Color(0xFFFFC517),
    onPrimary: Color(0xFF111827),
    primaryContainer: Color(0xFF3F330A),
    onPrimaryContainer: Color(0xFFFFE58F),

    secondary: Color(0xFFF3F4F6),
    onSecondary: Color(0xFF111827),
    secondaryContainer: Color(0xFF2B271A),
    onSecondaryContainer: Color(0xFFFFF0B8),

    tertiary: Color(0xFFFBBF24),
    onTertiary: Color(0xFF111827),
    tertiaryContainer: Color(0xFF451A03),
    onTertiaryContainer: Color(0xFFFEF3C7),

    error: Color(0xFFFCA5A5),
    onError: Color(0xFF7F1D1D),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),

    surface: Color(0xFF0F1115),
    onSurface: Color(0xFFF3F4F6),
    onSurfaceVariant: Color(0xFF9CA3AF),
    surfaceContainerLowest: Color(0xFF090A0D),
    surfaceContainerLow: Color(0xFF16191F),
    surfaceContainer: Color(0xFF1D2129),
    surfaceContainerHigh: Color(0xFF262B35),
    surfaceContainerHighest: Color(0xFF323845),

    outline: Color(0xFF4B5563),
    outlineVariant: Color(0xFF2A2F3A),

    shadow: Colors.black,
    scrim: Colors.black54,
    inverseSurface: Color(0xFFF3F4F6),
    onInverseSurface: Color(0xFF111827),
    inversePrimary: Color(0xFFD99E00),
    surfaceTint: Color(0xFFFFC517),
  );
}
