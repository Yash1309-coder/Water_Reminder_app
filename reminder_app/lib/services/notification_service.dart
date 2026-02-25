import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/reminder_settings.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
  }

  Future<void> requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  Future<void> scheduleReminders(ReminderSettings settings) async {
    // Cancel all existing
    await _plugin.cancelAll();

    if (!settings.enabled) return;

    final quietEnd = settings.quietEnd;
    final quietStart = settings.quietStart;

    // Schedule notifications during waking hours
    int startHour = quietEnd.hour;
    int endHour = quietStart.hour;

    final frequencyHours = (settings.frequencyMinutes ~/ 60).clamp(1, 24);

    for (int hour = startHour; hour < endHour; hour += frequencyHours) {
      await _plugin.periodicallyShowWithDuration(
        hour, // Unique ID per hour slot
        '💧 Time to Hydrate!',
        _getRandomMessage(),
        Duration(minutes: settings.frequencyMinutes),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'hydration_reminders',
            'Hydration Reminders',
            channelDescription: 'Reminders to drink water',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    }
  }

  Future<void> showGoalAchievedNotification() async {
    await _plugin.show(
      999,
      '🎉 Goal Achieved!',
      'Amazing! You\'ve reached your daily hydration goal!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'hydration_achievements',
          'Hydration Achievements',
          channelDescription: 'Goal achievement notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  String _getRandomMessage() {
    final messages = [
      'Your body needs water! Take a sip now.',
      'Stay hydrated, stay healthy! 💪',
      'A glass of water can boost your energy.',
      'Don\'t forget to drink water!',
      'Hydration time! Your body will thank you.',
      'Quick reminder: Have you had water recently?',
    ];
    messages.shuffle();
    return messages.first;
  }
}
