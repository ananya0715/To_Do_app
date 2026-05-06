// lib/services/notification_service.dart

import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap — you can navigate here
      },
    );

    // Request permissions on Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Request permissions on iOS
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    _initialized = true;
  }

  NotificationDetails get _notificationDetails => NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_channel',
          'To-Do Reminders',
          channelDescription: 'Notifications for overdue or upcoming tasks',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: const BigTextStyleInformation(''),
          vibrationPattern: Int64List.fromList([
            0,
            400,
            100,
            400,
            100,
            400,
            100,
            400,
            100,
            400,
            100,
            400,
            100,
            400
          ]),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  NotificationDetails get _highPriorityDetails => NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_high_priority_channel_v2',
          'High Priority Alarms',
          channelDescription: 'Alarm sound for high priority tasks',
          importance: Importance.max,
          priority: Priority.max,
          icon: '@mipmap/ic_launcher',
          sound: const RawResourceAndroidNotificationSound('alarm'),
          audioAttributesUsage: AudioAttributesUsage.alarm,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true,
          ongoing: true,
          autoCancel: false,
          timeoutAfter: 6000,
          styleInformation: const BigTextStyleInformation(''),
          vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500, 200, 500, 200, 500, 200, 500]),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'alarm.aiff',
        ),
      );

  NotificationDetails _detailsFor(Task task) =>
      task.priority == TaskPriority.high
          ? _highPriorityDetails
          : _notificationDetails;

  /// Schedule a notification at the task's due date
  Future<void> scheduleTaskNotification(Task task) async {
    await initialize();

    // Cancel any existing notification for this task
    await cancelNotification(task.id);

    if (task.isCompleted || task.isOverdue) return;

    final now = DateTime.now();

    // Schedule at due time if in the future
    if (task.dueDate.isAfter(now)) {
      final scheduledDate = tz.TZDateTime.from(task.dueDate, tz.local);
      await _plugin.zonedSchedule(
        _taskIdToInt(task.id),
        '⏰ Task Due: ${task.title}',
        task.description.isNotEmpty
            ? task.description
            : 'Your task is due now!',
        scheduledDate,
        _detailsFor(task),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Show an immediate notification for an overdue task
  Future<void> showOverdueNotification(Task task) async {
    await initialize();
    await _plugin.show(
      _taskIdToInt(task.id),
      '🚨 Overdue: ${task.title}',
      task.description.isNotEmpty
          ? task.description
          : 'This task is past its due date!',
      _detailsFor(task),
    );
  }

  Future<void> cancelNotification(String taskId) async {
    await initialize();
    await _plugin.cancel(_taskIdToInt(taskId));
  }

  Future<void> cancelAllNotifications() async {
    await initialize();
    await _plugin.cancelAll();
  }

  /// Convert a UUID string to a stable integer for notification ID
  int _taskIdToInt(String id) {
    return id.hashCode.abs() % 2147483647;
  }
}
