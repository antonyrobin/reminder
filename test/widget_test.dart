import 'package:flutter_test/flutter_test.dart';
import 'package:reminder/app.dart';
import 'package:reminder/core/services/local_storage_service.dart';
import 'package:reminder/core/services/firebase_sync_service.dart';
import 'package:reminder/core/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ReminderApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final syncService = FirebaseSyncService(storage);
    final notificationService = NotificationService();

    await tester.pumpWidget(
      ReminderApp(
        localStorageService: storage,
        firebaseSyncService: syncService,
        notificationService: notificationService,
      ),
    );

    expect(find.byType(ReminderApp), findsOneWidget);
  });
}
