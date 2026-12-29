import 'package:flutter/material.dart';

import '../theme/lexivo_colors.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 5,
    this.accent = LexivoAccent.indigo,
    this.hasCompletedOnboarding = false,
    this.autoPronounceEnabled = false,
    this.soundVolume = 0.8,
  });

  final ThemeMode themeMode;
  final int dailyGoal;
  final LexivoAccent accent;
  final bool hasCompletedOnboarding;

  // Pronunciation controls (backed by SpeechService / flutter_tts)
  final bool autoPronounceEnabled;
  final double soundVolume;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
    LexivoAccent? accent,
    bool? hasCompletedOnboarding,
    bool? autoPronounceEnabled,
    double? soundVolume,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      accent: accent ?? this.accent,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      autoPronounceEnabled: autoPronounceEnabled ?? this.autoPronounceEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'dailyGoal': dailyGoal,
        'accent': accent.name,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'autoPronounceEnabled': autoPronounceEnabled,
        'soundVolume': soundVolume,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeName = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => ThemeMode.system,
    );
    final accentName = json['accent'] as String?;
    final accent = LexivoAccent.values.firstWhere(
      (a) => a.name == accentName,
      orElse: () => LexivoAccent.indigo,
    );
    return AppSettings(
      themeMode: themeMode,
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 5,
      accent: accent,
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      autoPronounceEnabled: json['autoPronounceEnabled'] as bool? ?? false,
      soundVolume: ((json['soundVolume'] as num?)?.toDouble() ?? 0.8)
          .clamp(0.0, 1.0),
    );
  }
}
