import 'package:flutter/material.dart';

import '../theme/lexivo_colors.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 5,
    this.accent = LexivoAccent.indigo,
    this.hasCompletedOnboarding = false,
  });

  final ThemeMode themeMode;
  final int dailyGoal;
  final LexivoAccent accent;
  final bool hasCompletedOnboarding;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
    LexivoAccent? accent,
    bool? hasCompletedOnboarding,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      accent: accent ?? this.accent,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}
