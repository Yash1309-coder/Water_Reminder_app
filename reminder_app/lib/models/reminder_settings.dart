import 'package:flutter/material.dart';

class ReminderSettings {
  final bool enabled;
  final int frequencyMinutes; // e.g., 60, 120
  final TimeOfDay quietStart;
  final TimeOfDay quietEnd;
  final String frequencyLabel; // 'every1h', 'every2h', 'smart'

  const ReminderSettings({
    this.enabled = true,
    this.frequencyMinutes = 60,
    this.quietStart = const TimeOfDay(hour: 22, minute: 0),
    this.quietEnd = const TimeOfDay(hour: 7, minute: 0),
    this.frequencyLabel = 'every1h',
  });

  ReminderSettings copyWith({
    bool? enabled,
    int? frequencyMinutes,
    TimeOfDay? quietStart,
    TimeOfDay? quietEnd,
    String? frequencyLabel,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      frequencyMinutes: frequencyMinutes ?? this.frequencyMinutes,
      quietStart: quietStart ?? this.quietStart,
      quietEnd: quietEnd ?? this.quietEnd,
      frequencyLabel: frequencyLabel ?? this.frequencyLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'frequencyMinutes': frequencyMinutes,
    'quietStartHour': quietStart.hour,
    'quietStartMinute': quietStart.minute,
    'quietEndHour': quietEnd.hour,
    'quietEndMinute': quietEnd.minute,
    'frequencyLabel': frequencyLabel,
  };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) =>
      ReminderSettings(
        enabled: json['enabled'] ?? true,
        frequencyMinutes: json['frequencyMinutes'] ?? 60,
        quietStart: TimeOfDay(
          hour: json['quietStartHour'] ?? 22,
          minute: json['quietStartMinute'] ?? 0,
        ),
        quietEnd: TimeOfDay(
          hour: json['quietEndHour'] ?? 7,
          minute: json['quietEndMinute'] ?? 0,
        ),
        frequencyLabel: json['frequencyLabel'] ?? 'every1h',
      );
}
