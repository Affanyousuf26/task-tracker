import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/task.dart';
import '../platform/platform.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _enabled = true;

  Future<void> init() async {
    if (isWeb) {
      _enabled = false;
      return;
    }
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(settings);
      await _requestPermissions();
      await _configureLocalTimeZone();
    } catch (_) {
      _enabled = false;
    }
  }

  Future<void> _requestPermissions() async {
    if (isMobile) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();
    if (isMobile || isDesktop) {
      try {
        final timeZone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(timeZone));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    }
  }

  NotificationDetails _details() {
    const android = AndroidNotificationDetails(
      'tasks',
      'Task reminders',
      channelDescription: 'Notifications for upcoming and overdue tasks',
      importance: Importance.max,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails();
    return const NotificationDetails(android: android, iOS: ios);
  }

  Future<void> scheduleTaskNotifications(Task task) async {
    if (!_enabled) return;
    if (!isMobile) return;
    if (task.id == null ||
        task.dueAt == null ||
        task.status == TaskStatus.completed) {
      return;
    }
    final dueAt = task.dueAt!;
    final now = DateTime.now();
    if (dueAt.isBefore(now)) return;

    final baseId = task.id! * 10;
    await _plugin.zonedSchedule(
      baseId,
      'Task due now',
      task.title,
      tz.TZDateTime.from(dueAt, tz.local),
      _details(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    final reminderSet = <int>{...task.reminderMinutes, 10};
    final reminders = reminderSet.toList()..sort((a, b) => b.compareTo(a));
    for (var i = 0; i < reminders.length; i++) {
      final minutes = reminders[i];
      final reminderAt = dueAt.subtract(Duration(minutes: minutes));
      if (reminderAt.isAfter(now)) {
        await _plugin.zonedSchedule(
          baseId + i + 1,
          'Upcoming task',
          '${task.title} is due in ${_formatMinutes(minutes)}',
          tz.TZDateTime.from(reminderAt, tz.local),
          _details(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  Future<void> cancelTaskNotifications(int taskId) async {
    if (!_enabled) return;
    if (!isMobile) return;
    final baseId = taskId * 10;
    for (var i = 0; i < 5; i++) {
      await _plugin.cancel(baseId + i);
    }
  }

  Future<void> scheduleDailySummary({int hour = 9}) async {
    if (!_enabled) return;
    if (!isMobile) return;
    const summaryId = 999999;
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      summaryId,
      'Pending tasks',
      'Check your pending tasks and deadlines',
      next,
      _details(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  String _formatMinutes(int minutes) {
    if (minutes >= 1440) {
      final days = (minutes / 1440).round();
      return '$days day${days == 1 ? '' : 's'}';
    }
    if (minutes >= 60) {
      final hours = (minutes / 60).round();
      return '$hours hour${hours == 1 ? '' : 's'}';
    }
    return '$minutes min';
  }
}
