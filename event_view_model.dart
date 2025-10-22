import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/event_model.dart';
import '../services/notification_service.dart';

class EventViewModel extends ChangeNotifier {
  final Box<Event> _box = Hive.box<Event>('events');
  List<Event> _events = [];

  List<Event> get events => _events;

  /// Load events from Hive
  void loadEvents() {
    _events = _box.values.toList();
    notifyListeners();
  }

  /// Add new event + schedule reminder
  void addEvent(
    String title,
    String description,
    DateTime dateTime, {
    bool isGlobal = false,
  }) {
    final newEvent = Event(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      dateTime: dateTime,
      isGlobal: isGlobal,
    );

    _box.add(newEvent);
    _events.add(newEvent);

    // 🔔 Schedule reminder
    NotificationService.scheduleNotification(newEvent);

    notifyListeners();
  }

  /// Delete event + cancel reminder
  void deleteEvent(Event event) async {
    await event.delete(); // Deletes from Hive
    _events.removeWhere((e) => e.id == event.id);

    // ❌ Cancel reminder
    await NotificationService.cancelNotification(event);

    notifyListeners();
  }
}
