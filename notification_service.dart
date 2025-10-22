import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/event_model.dart';
import '../main.dart';

class NotificationService {
  static Future<void> scheduleNotification(Event event) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      event.id.hashCode, // unique ID
      event.title,
      event.description.isNotEmpty ? event.description : "Event Reminder",
      tz.TZDateTime.from(event.dateTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'Event Reminders',
          channelDescription: 'Reminders for your events',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelNotification(Event event) async {
    await flutterLocalNotificationsPlugin.cancel(event.id.hashCode);
  }
}
