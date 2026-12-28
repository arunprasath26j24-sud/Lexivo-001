import 'package:flutter/material.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 5,
  });

  final ThemeMode themeMode;
  final int dailyGoal;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}
