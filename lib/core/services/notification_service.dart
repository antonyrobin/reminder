import 'package:flutter/foundation.dart';
import '../../models/reminder_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> init() async {
    debugPrint('NotificationService initialized successfully.');
  }

  Future<void> scheduleReminderNotification(ReminderModel reminder) async {
    if (reminder.isCompleted) return;
    debugPrint('Scheduled notification for "${reminder.title}" at ${reminder.dateTime} with alert sound "${reminder.alertSound.displayName}"');
  }

  Future<void> cancelReminderNotification(String reminderId) async {
    debugPrint('Cancelled notification for ID: $reminderId');
  }

  Future<void> triggerAlertSound(String soundName) async {
    debugPrint('Playing sound: $soundName');
  }
}
