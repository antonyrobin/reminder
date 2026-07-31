import 'package:flutter/material.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/firebase_sync_service.dart';
import 'core/services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Core Services
  final localStorageService = await LocalStorageService.init();
  final firebaseSyncService = FirebaseSyncService(localStorageService);
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    ReminderApp(
      localStorageService: localStorageService,
      firebaseSyncService: firebaseSyncService,
      notificationService: notificationService,
    ),
  );
}
