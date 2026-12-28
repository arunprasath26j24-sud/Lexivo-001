import 'package:flutter/material.dart';

import '../theme/lexivo_colors.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 5,
    this.accent = LexivoAccent.indigo,
    this.hasCompletedOnboarding = false,
    this.dailyRemindersEnabled = true,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.streakAlertsEnabled = true,
    this.weeklySummaryEnabled = false,
    this.soundEffectsEnabled = true,
    this.autoPronounceEnabled = false,
    this.soundVolume = 0.8,
  });

  final ThemeMode themeMode;
  final int dailyGoal;
  final LexivoAccent accent;
  final bool hasCompletedOnboarding;

  // Notification preferences
  final bool dailyRemindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool streakAlertsEnabled;
  final bool weeklySummaryEnabled;

  // Sound controls
  final bool soundEffectsEnabled;
  final bool autoPronounceEnabled;
  final double soundVolume;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  String get formattedReminderTime {
    final hour12 = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final minute = reminderMinute.toString().padLeft(2, '0');
    final period = reminderHour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
    LexivoAccent? accent,
    bool? hasCompletedOnboarding,
    bool? dailyRemindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? streakAlertsEnabled,
    bool? weeklySummaryEnabled,
    bool? soundEffectsEnabled,
    bool? autoPronounceEnabled,
    double? soundVolume,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      accent: accent ?? this.accent,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      dailyRemindersEnabled:
          dailyRemindersEnabled ?? this.dailyRemindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      streakAlertsEnabled: streakAlertsEnabled ?? this.streakAlertsEnabled,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      autoPronounceEnabled: autoPronounceEnabled ?? this.autoPronounceEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'dailyGoal': dailyGoal,
        'accent': accent.name,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'dailyRemindersEnabled': dailyRemindersEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'streakAlertsEnabled': streakAlertsEnabled,
        'weeklySummaryEnabled': weeklySummaryEnabled,
        'soundEffectsEnabled': soundEffectsEnabled,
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
      dailyRemindersEnabled: json['dailyRemindersEnabled'] as bool? ?? true,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 19,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      streakAlertsEnabled: json['streakAlertsEnabled'] as bool? ?? true,
      weeklySummaryEnabled: json['weeklySummaryEnabled'] as bool? ?? false,
      soundEffectsEnabled: json['soundEffectsEnabled'] as bool? ?? true,
      autoPronounceEnabled: json['autoPronounceEnabled'] as bool? ?? false,
      soundVolume: ((json['soundVolume'] as num?)?.toDouble() ?? 0.8)
          .clamp(0.0, 1.0),
    );
  }
}
