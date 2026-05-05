import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../core/constants/app_constants.dart';
import '../models/task_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create notification channels
    await _createChannels();
    _initialized = true;
  }

  static Future<void> _createChannels() async {
    const taskChannel = AndroidNotificationChannel(
      AppConstants.taskReminderChannelId,
      AppConstants.taskReminderChannelName,
      description: 'Reminders for scheduled tasks',
      importance: Importance.high,
    );

    const alarmChannel = AndroidNotificationChannel(
      AppConstants.persistentAlarmChannelId,
      AppConstants.persistentAlarmChannelName,
      description: 'Persistent alarms for important tasks',
      importance: Importance.max,
    );

    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(taskChannel);
    await androidPlugin?.createNotificationChannel(alarmChannel);
  }

  static void _onNotificationResponse(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  static Future<void> scheduleTaskReminder(TaskModel task) async {
    if (!task.hasAlarm) return;

    final scheduledDate = tz.TZDateTime.from(task.dateTime, tz.local);

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    final androidDetails = AndroidNotificationDetails(
      task.persistentAlarm
          ? AppConstants.persistentAlarmChannelId
          : AppConstants.taskReminderChannelId,
      task.persistentAlarm
          ? AppConstants.persistentAlarmChannelName
          : AppConstants.taskReminderChannelName,
      importance: task.persistentAlarm ? Importance.max : Importance.high,
      priority: Priority.high,
      ongoing: task.persistentAlarm,
      autoCancel: !task.persistentAlarm,
      category: AndroidNotificationCategory.alarm,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      task.id.hashCode,
      'Task Reminder',
      task.title,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: task.id,
      matchDateTimeComponents:
          task.repeatAlarm ? DateTimeComponents.time : null,
    );
  }

  static Future<void> cancelTaskReminder(String taskId) async {
    await _notifications.cancel(taskId.hashCode);
  }

  static Future<void> cancelAllReminders() async {
    await _notifications.cancelAll();
  }

  static Future<void> snoozeTask(TaskModel task, int minutes) async {
    final snoozeTime = tz.TZDateTime.now(tz.local).add(
      Duration(minutes: minutes),
    );

    final androidDetails = AndroidNotificationDetails(
      AppConstants.taskReminderChannelId,
      AppConstants.taskReminderChannelName,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      task.id.hashCode + 1000,
      'Snoozed: ${task.title}',
      'This task was snoozed for $minutes minutes',
      snoozeTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: task.id,
    );
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.taskReminderChannelId,
      AppConstants.taskReminderChannelName,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }
}
