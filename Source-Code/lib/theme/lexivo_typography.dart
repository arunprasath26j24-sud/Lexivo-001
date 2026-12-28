import 'package:flutter/material.dart';

/// Builds a crisp, high-legibility Material 3 typography scale for Lexivo.
/// Uses platform-native sans-serif fonts so rendering stays fast and offline-safe.
TextTheme buildLexivoTextTheme(ColorScheme colorScheme) {
  final base = ThemeData(
    brightness: colorScheme.brightness,
    useMaterial3: true,
  ).textTheme;

  final onSurface = colorScheme.onSurface;
  final onSurfaceMuted = colorScheme.onSurfaceVariant;

  return base.copyWith(
    displaySmall: base.displaySmall?.copyWith(
      fontSize: 34,
      height: 1.15,
      letterSpacing: -0.8,
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontSize: 28,
      height: 1.2,
      letterSpacing: -0.5,
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontSize: 22,
      height: 1.28,
      letterSpacing: -0.3,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontSize: 20,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 16,
      height: 1.35,
      letterSpacing: -0.1,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    bodyLarge: base.bodyLarge?.copyWith(
      fontSize: 16,
      height: 1.5,
      color: onSurface,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.45,
      color: onSurface,
    ),
    bodySmall: base.bodySmall?.copyWith(
      fontSize: 12.5,
      height: 1.4,
      color: onSurfaceMuted,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 14,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontSize: 12,
      letterSpacing: 0.25,
      fontWeight: FontWeight.w600,
      color: onSurfaceMuted,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontSize: 11,
      letterSpacing: 0.6,
      fontWeight: FontWeight.w700,
      color: onSurfaceMuted,
    ),
  );
}
