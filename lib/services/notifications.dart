import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class Notifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const String _channelId = 'tasks_channel';
  static const String _channelName = 'التذكيرات';
  static const String _channelDesc = 'تذكيرات المهمات حتى موعد الاستحقاق';

  static Future<void> init() async {
    final androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    // Android 13+ runtime permission prompt is not available in this plugin version.
    // Rely on manifest POST_NOTIFICATIONS and system settings.

    // Initialize timezone
    tz.initializeTimeZones();
    // Use UTC if platform timezone lookup plugin is unavailable.
    // For most reminders this is sufficient; you can switch to local city name later.
    tz.setLocalLocation(tz.getLocation('UTC'));
  }

  static int _baseId(String taskId) => taskId.hashCode & 0x7fffffff;

  static AndroidNotificationDetails _androidDetails() =>
      AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );

  static Future<void> scheduleHourlyUntil(
    String taskId, {
    required String title,
    required DateTime dueAt,
    int maxHours = 24,
  }) async {
    final now = DateTime.now();
    if (dueAt.isBefore(now)) return;

    // Cancel any previously scheduled notifications for this task
    await cancelTask(taskId, maxHours: maxHours);

    final details = NotificationDetails(android: _androidDetails());
    final tzNow = tz.TZDateTime.now(tz.local);
    final tzDue = tz.TZDateTime.from(dueAt, tz.local);

    // Next full hour from now
    var next = tz.TZDateTime(
      tz.local,
      tzNow.year,
      tzNow.month,
      tzNow.day,
      tzNow.hour,
    ).add(const Duration(hours: 1));
    if (next.isBefore(tzNow)) next = tzNow.add(const Duration(hours: 1));

    int count = 0;
    final base = _baseId(taskId);
    while (!next.isAfter(tzDue) && count < maxHours) {
      final id = base + count;
      await _plugin.zonedSchedule(
        id,
        'تذكير المهمة',
        title,
        next,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: null,
      );
      count++;
      next = next.add(const Duration(hours: 1));
    }

    // Ensure a final notification exactly at due time if we haven't scheduled it
    if (count < maxHours && tzDue.isAfter(tzNow)) {
      final id = base + (count < 1 ? 1 : count);
      await _plugin.zonedSchedule(
        id,
        'حان موعد المهمة',
        title,
        tzDue,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: null,
      );
    }
  }

  static Future<void> cancelTask(String taskId, {int maxHours = 24}) async {
    final base = _baseId(taskId);
    for (var i = 0; i <= maxHours + 1; i++) {
      await _plugin.cancel(base + i);
    }
  }
}
