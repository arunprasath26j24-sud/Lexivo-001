import 'package:flutter/material.dart';

import 'lexivo_colors.dart';
import 'lexivo_spacing.dart';
import 'lexivo_typography.dart';

/// Unified Material 3 theme builder for Lexivo.
abstract final class LexivoTheme {
  static ThemeData light({LexivoAccent accent = LexivoAccent.indigo}) =>
      _build(Brightness.light, accent);

  static ThemeData dark({LexivoAccent accent = LexivoAccent.indigo}) =>
      _build(Brightness.dark, accent);

  static ThemeData _build(Brightness brightness, LexivoAccent accent) {
    final isDark = brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? LexivoColors.darkBackground : LexivoColors.lightBackground;
    final cardSurface =
        isDark ? LexivoColors.darkSurface : LexivoColors.lightSurface;
    final mutedSurface =
        isDark ? LexivoColors.darkSurfaceMuted : LexivoColors.lightSurfaceMuted;
    final outlineColor =
        isDark ? LexivoColors.darkOutline : LexivoColors.lightOutline;

    final scheme = ColorScheme.fromSeed(
      seedColor: accent.primary,
      secondary: accent.secondary,
      tertiary: accent.tertiary,
      brightness: brightness,
      surface: cardSurface,
      outlineVariant: outlineColor,
    );

    final textTheme = buildLexivoTextTheme(scheme);
    final semantics =
        isDark ? LexivoSemanticColors.dark : LexivoSemanticColors.light;

    final buttonPadding = const EdgeInsets.symmetric(
      horizontal: LexivoSpacing.lg,
      vertical: LexivoSpacing.sm,
    );
    const buttonMinSize = Size(0, 46);
    const buttonShape = RoundedRectangleBorder(
      borderRadius: LexivoRadii.mdAll,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: [semantics],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: LexivoRadii.lgAll,
          side: BorderSide(color: outlineColor),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: LexivoSpacing.sm,
            vertical: LexivoSpacing.xs,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: LexivoRadii.smAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: buttonShape,
          elevation: isDark ? 0 : 1,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: LexivoRadii.lgAll,
        ),
        extendedTextStyle: textTheme.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: mutedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: LexivoSpacing.md,
          vertical: LexivoSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: LexivoRadii.mdAll,
          borderSide: BorderSide(color: outlineColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: LexivoRadii.mdAll,
          borderSide: BorderSide(color: outlineColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: LexivoRadii.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: LexivoRadii.mdAll,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: LexivoRadii.mdAll,
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: mutedSurface,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: outlineColor),
        shape: const RoundedRectangleBorder(
          borderRadius: LexivoRadii.pillAll,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: LexivoSpacing.xs,
          vertical: LexivoSpacing.xxs,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(
            const RoundedRectangleBorder(borderRadius: LexivoRadii.mdAll),
          ),
          side: WidgetStateProperty.all(BorderSide(color: outlineColor)),
          textStyle: WidgetStateProperty.all(textTheme.labelMedium),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: LexivoSpacing.sm,
              vertical: LexivoSpacing.xs,
            ),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: mutedSurface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: LexivoRadii.xlAll,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(LexivoRadii.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: LexivoRadii.mdAll,
        ),
        backgroundColor: isDark ? scheme.surfaceContainerHighest : scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? scheme.onSurface : scheme.onInverseSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

extension LexivoThemeContext on BuildContext {
  LexivoSemanticColors get lexivoColors =>
      Theme.of(this).extension<LexivoSemanticColors>() ??
      LexivoSemanticColors.light;
}
