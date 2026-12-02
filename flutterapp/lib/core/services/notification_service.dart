import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Initialize timezone database
    tz.initializeTimeZones();

    // Cambodia timezone
    tz.setLocalLocation(tz.getLocation('Asia/Phnom_Penh'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings: settings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();

    await androidPlugin?.requestExactAlarmsPermission();
  }

  static Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'task_reminder_channel',
      'Task Reminders',
      channelDescription: 'Notifications for scheduled tasks',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: 999,
      title: '🔔 Task Reminder',
      body: 'Time to complete your task!',
      notificationDetails: details,
    );
  }

  static Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required DateTime deadline,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    final scheduledDate = tz.TZDateTime(
      tz.local,
      deadline.year,
      deadline.month,
      deadline.day,
      deadline.hour,
      deadline.minute,
      deadline.second,
    );

    print('========== NOTIFICATION DEBUG ==========');
    print('Deadline: $deadline');
    print('Timezone: ${tz.local.name}');
    print('Now: $now');
    print('Scheduled: $scheduledDate');
    print('Is future: ${scheduledDate.isAfter(now)}');
    print('========================================');

    // Don't schedule past deadline
    if (!scheduledDate.isAfter(now)) {
      print('❌ Notification NOT scheduled: deadline is in the past.');
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'task_reminder_channel',
      'Task Reminders',
      channelDescription: 'Notifications for scheduled tasks',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      id: id,
      title: '⏰ Task Reminder',
      body: 'Time to complete: $title',
      notificationDetails: details,
      scheduledDate: scheduledDate,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print('✅ Notification scheduled successfully');
  }
}
