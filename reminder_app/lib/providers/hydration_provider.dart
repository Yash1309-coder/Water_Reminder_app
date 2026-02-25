import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';
import '../models/reminder_settings.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class HydrationProvider extends ChangeNotifier {
  final StorageService _storage;
  final NotificationService _notifications;

  UserProfile _profile = const UserProfile();
  List<WaterLog> _allLogs = [];
  ReminderSettings _reminderSettings = const ReminderSettings();

  HydrationProvider(this._storage, this._notifications);

  // Getters
  UserProfile get profile => _profile;
  ReminderSettings get reminderSettings => _reminderSettings;

  List<WaterLog> get todayLogs {
    final now = DateTime.now();
    return _allLogs.where((log) {
      return log.timestamp.year == now.year &&
          log.timestamp.month == now.month &&
          log.timestamp.day == now.day;
    }).toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  int get todayTotal => todayLogs.fold(0, (sum, log) => sum + log.amountMl);

  double get todayProgress {
    if (_profile.dailyGoalMl == 0) return 0;
    return (todayTotal / _profile.dailyGoalMl).clamp(0.0, 1.0);
  }

  int get todayPercentage => (todayProgress * 100).round();

  bool get goalAchieved => todayTotal >= _profile.dailyGoalMl;

  // Get logs for a specific date
  List<WaterLog> getLogsForDate(DateTime date) {
    return _allLogs.where((log) {
      return log.timestamp.year == date.year &&
          log.timestamp.month == date.month &&
          log.timestamp.day == date.day;
    }).toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  int getTotalForDate(DateTime date) {
    return getLogsForDate(date).fold(0, (sum, log) => sum + log.amountMl);
  }

  // Weekly stats
  List<int> getWeeklyData() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      return getTotalForDate(day);
    });
  }

  int getWeeklyTotal() => getWeeklyData().fold(0, (sum, v) => sum + v);

  double getWeeklyAverage() {
    final data = getWeeklyData();
    final activeDays = data.where((d) => d > 0).length;
    if (activeDays == 0) return 0;
    return getWeeklyTotal() / activeDays;
  }

  int getCompletionPercentage() {
    final data = getWeeklyData();
    final goal = _profile.dailyGoalMl;
    if (goal == 0) return 0;
    final completed = data.where((d) => d >= goal).length;
    final activeDays = data.where((d) => d > 0).length;
    if (activeDays == 0) return 0;
    return ((completed / activeDays) * 100).round();
  }

  int getStreak() {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final total = getTotalForDate(date);
      if (total >= _profile.dailyGoalMl) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  String getBestDay() {
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final data = getWeeklyData();
    int maxIndex = 0;
    int maxValue = 0;
    for (int i = 0; i < data.length; i++) {
      if (data[i] > maxValue) {
        maxValue = data[i];
        maxIndex = i;
      }
    }
    if (maxValue == 0) return '—';
    return weekDays[maxIndex];
  }

  // Monthly data
  List<int> getMonthlyData() {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return List.generate(daysInMonth, (i) {
      final day = DateTime(now.year, now.month, i + 1);
      return getTotalForDate(day);
    });
  }

  // Initialize from storage
  Future<void> loadData() async {
    _profile = _storage.loadProfile();
    _allLogs = _storage.loadLogs();
    _reminderSettings = _storage.loadReminderSettings();
    notifyListeners();
  }

  // Profile operations
  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _storage.saveProfile(profile);
    notifyListeners();
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    _profile = profile.copyWith(onboardingComplete: true);
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  // Log operations
  Future<void> addLog(WaterLog log) async {
    _allLogs.add(log);
    await _storage.saveLogs(_allLogs);

    // Check if goal just achieved
    if (goalAchieved) {
      _notifications.showGoalAchievedNotification();
    }

    notifyListeners();
  }

  Future<void> removeLog(String id) async {
    _allLogs.removeWhere((log) => log.id == id);
    await _storage.saveLogs(_allLogs);
    notifyListeners();
  }

  Future<void> quickAdd(int amountMl, {String type = 'water'}) async {
    final names = {
      'water': 'Water',
      'coffee': 'Coffee',
      'tea': 'Tea',
      'juice': 'Juice',
    };
    final log = WaterLog(
      name: names[type] ?? 'Water',
      amountMl: amountMl,
      type: type,
    );
    await addLog(log);
  }

  // Reminder operations
  Future<void> updateReminderSettings(ReminderSettings settings) async {
    _reminderSettings = settings;
    await _storage.saveReminderSettings(settings);
    await _notifications.scheduleReminders(settings);
    notifyListeners();
  }

  // Update daily goal
  Future<void> updateDailyGoal(int goalMl) async {
    _profile = _profile.copyWith(dailyGoalMl: goalMl);
    await _storage.saveProfile(_profile);
    notifyListeners();
  }
}
