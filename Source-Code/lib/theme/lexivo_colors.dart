import 'package:flutter/material.dart';

/// Curated brand color palettes users can switch between in Settings.
enum LexivoAccent {
  indigo('Indigo', Color(0xFF3B49DF), Color(0xFF0D9488), Color(0xFFD97706)),
  teal('Teal', Color(0xFF0F766E), Color(0xFF4F46E5), Color(0xFFE07A5F)),
  rose('Rose', Color(0xFFBE123C), Color(0xFF0E7490), Color(0xFFD97706)),
  amber('Amber', Color(0xFFB45309), Color(0xFF2563EB), Color(0xFF059669));

  const LexivoAccent(this.label, this.primary, this.secondary, this.tertiary);

  final String label;
  final Color primary;
  final Color secondary;
  final Color tertiary;
}

/// Core surface & semantic color definitions for Lexivo's light and dark themes.
abstract final class LexivoColors {
  static const Color lightBackground = Color(0xFFF5F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFECEFF6);
  static const Color lightOutline = Color(0xFFDCE1EC);

  static const Color darkBackground = Color(0xFF0D1017);
  static const Color darkSurface = Color(0xFF151A24);
  static const Color darkSurfaceMuted = Color(0xFF1E2533);
  static const Color darkOutline = Color(0xFF2D3648);
}

/// Semantic accent colors exposed via `Theme.of(context).extension<LexivoSemanticColors>()`.
@immutable
class LexivoSemanticColors extends ThemeExtension<LexivoSemanticColors> {
  const LexivoSemanticColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;

  static const LexivoSemanticColors light = LexivoSemanticColors(
    success: Color(0xFF0F766E),
    successContainer: Color(0xFFCCFBF1),
    onSuccessContainer: Color(0xFF115E59),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    info: Color(0xFF1D4ED8),
    infoContainer: Color(0xFFDBEAFE),
    onInfoContainer: Color(0xFF1E3A8A),
  );

  static const LexivoSemanticColors dark = LexivoSemanticColors(
    success: Color(0xFF5EEAD4),
    successContainer: Color(0xFF134E4A),
    onSuccessContainer: Color(0xFFCCFBF1),
    warning: Color(0xFFFCD34D),
    warningContainer: Color(0xFF451A03),
    onWarningContainer: Color(0xFFFDE68A),
    info: Color(0xFF93C5FD),
    infoContainer: Color(0xFF172554),
    onInfoContainer: Color(0xFFDBEAFE),
  );

  @override
  LexivoSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return LexivoSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  LexivoSemanticColors lerp(
    covariant ThemeExtension<LexivoSemanticColors>? other,
    double t,
  ) {
    if (other is! LexivoSemanticColors) return this;
    return LexivoSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}
