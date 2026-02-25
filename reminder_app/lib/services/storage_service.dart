import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';
import '../models/reminder_settings.dart';

class StorageService {
  static const String _profileKey = 'user_profile';
  static const String _logsKey = 'water_logs';
  static const String _reminderKey = 'reminder_settings';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User Profile
  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  UserProfile loadProfile() {
    final data = _prefs.getString(_profileKey);
    if (data == null) return const UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(data));
    } catch (_) {
      return const UserProfile();
    }
  }

  // Water Logs
  Future<void> saveLogs(List<WaterLog> logs) async {
    final jsonList = logs.map((l) => l.toJson()).toList();
    await _prefs.setString(_logsKey, jsonEncode(jsonList));
  }

  List<WaterLog> loadLogs() {
    final data = _prefs.getString(_logsKey);
    if (data == null) return [];
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => WaterLog.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  // Reminder Settings
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await _prefs.setString(_reminderKey, jsonEncode(settings.toJson()));
  }

  ReminderSettings loadReminderSettings() {
    final data = _prefs.getString(_reminderKey);
    if (data == null) return const ReminderSettings();
    try {
      return ReminderSettings.fromJson(jsonDecode(data));
    } catch (_) {
      return const ReminderSettings();
    }
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
