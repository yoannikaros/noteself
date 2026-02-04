import 'package:flutter/material.dart';

class AppSettings {
  final ThemeMode themeMode;
  final List<String> defaultHabits;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;

  AppSettings({
    this.themeMode = ThemeMode.system,
    List<String>? defaultHabits,
    this.reminderEnabled = false,
    TimeOfDay? reminderTime,
  }) : defaultHabits =
           defaultHabits ??
           [
             'Exercise',
             'Meditation',
             'Reading',
             'Drink Water',
             'Sleep 8 hours',
           ],
       reminderTime = reminderTime ?? const TimeOfDay(hour: 20, minute: 0);

  AppSettings copyWith({
    ThemeMode? themeMode,
    List<String>? defaultHabits,
    bool? reminderEnabled,
    TimeOfDay? reminderTime,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultHabits: defaultHabits ?? this.defaultHabits,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.index,
      'defaultHabits': defaultHabits,
      'reminderEnabled': reminderEnabled,
      'reminderHour': reminderTime.hour,
      'reminderMinute': reminderTime.minute,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values[json['themeMode'] ?? 0],
      defaultHabits: (json['defaultHabits'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      reminderEnabled: json['reminderEnabled'] ?? false,
      reminderTime: TimeOfDay(
        hour: json['reminderHour'] ?? 20,
        minute: json['reminderMinute'] ?? 0,
      ),
    );
  }
}
