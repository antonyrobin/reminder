import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/reminder_model.dart';
import '../../models/category_model.dart';
import '../../models/user_model.dart';
import '../constants/app_enums.dart';

class LocalStorageService {
  static const String _keyReminders = 'app_reminders_v1';
  static const String _keyCategories = 'app_categories_v1';
  static const String _keyUser = 'app_user_v1';
  static const String _keyTheme = 'app_theme_v1';
  static const String _keyLocale = 'app_locale_v1';
  static const String _keySyncQueue = 'app_sync_queue_v1';

  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalStorageService(prefs);
    await service._seedInitialDataIfNeeded();
    return service;
  }

  Future<void> _seedInitialDataIfNeeded() async {
    if (!_prefs.containsKey(_keyCategories)) {
      final defaultCats = CategoryModel.defaultCategories;
      await saveCategories(defaultCats);
    }

    if (!_prefs.containsKey(_keyReminders)) {
      final now = DateTime.now();
      final sampleItems = [
        ReminderModel(
          id: 'sample_1',
          title: 'Quarterly Team Review & Strategy',
          description: 'Review Q2 metrics, progress bars, and set Q3 key results.',
          priority: PriorityLevel.critical,
          itemType: ItemType.task,
          isFullDay: false,
          dateTime: now.add(const Duration(hours: 3)),
          dueDate: now.add(const Duration(hours: 3)),
          categoryId: 'cat_work',
          taskStatus: TaskStatus.inProgress,
          completionPercentage: 65.0,
          ownerId: 'sample_user',
          syncStatus: SyncStatusState.synced,
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(days: 1)),
          sharedWithUserIds: const ['colleague@company.com'],
        ),
        ReminderModel(
          id: 'sample_2',
          title: 'Daily Fitness Workout & Hydration',
          description: '30 min cardio and core workout.',
          priority: PriorityLevel.high,
          itemType: ItemType.habit,
          isFullDay: false,
          dateTime: now.add(const Duration(hours: 1)),
          repeatInterval: RepeatInterval.daily,
          categoryId: 'cat_health',
          taskStatus: TaskStatus.completed,
          completionPercentage: 100.0,
          isCompleted: true,
          completedAt: now,
          ownerId: 'sample_user',
          syncStatus: SyncStatusState.synced,
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now,
        ),
        ReminderModel(
          id: 'sample_3',
          title: 'Pay Annual Insurance Premium',
          description: 'Check half yearly and annual invoices before deadline.',
          priority: PriorityLevel.medium,
          itemType: ItemType.reminder,
          isFullDay: true,
          dateTime: now.add(const Duration(days: 4)),
          repeatInterval: RepeatInterval.annually,
          categoryId: 'cat_finance',
          ownerId: 'sample_user',
          syncStatus: SyncStatusState.pendingSync,
          createdAt: now.subtract(const Duration(hours: 5)),
          updatedAt: now.subtract(const Duration(hours: 5)),
        ),
        ReminderModel(
          id: 'sample_4',
          title: 'Read Chapter 4 of Clean Architecture',
          description: 'Take notes on Repository pattern & sync engine.',
          priority: PriorityLevel.low,
          itemType: ItemType.task,
          dateTime: now.add(const Duration(days: 1)),
          categoryId: 'cat_education',
          taskStatus: TaskStatus.notStarted,
          completionPercentage: 0.0,
          ownerId: 'sample_user',
          syncStatus: SyncStatusState.synced,
          createdAt: now.subtract(const Duration(hours: 2)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
      ];
      await saveReminders(sampleItems);
    }
  }

  // --- Reminders CRUD ---
  List<ReminderModel> getReminders() {
    final raw = _prefs.getString(_keyReminders);
    if (raw == null || raw.isEmpty) return [];
    try {
      final List<dynamic> jsonList = jsonDecode(raw);
      return jsonList.map((e) => ReminderModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReminders(List<ReminderModel> items) async {
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyReminders, raw);
  }

  Future<void> saveReminder(ReminderModel item) async {
    final items = getReminders();
    final index = items.indexWhere((element) => element.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.add(item);
    }
    await saveReminders(items);
    await enqueueSyncOperation(item.id, 'save');
  }

  Future<void> deleteReminder(String id) async {
    final items = getReminders();
    items.removeWhere((element) => element.id == id);
    await saveReminders(items);
    await enqueueSyncOperation(id, 'delete');
  }

  // --- Categories ---
  List<CategoryModel> getCategories() {
    final raw = _prefs.getString(_keyCategories);
    if (raw == null || raw.isEmpty) return CategoryModel.defaultCategories;
    try {
      final List<dynamic> jsonList = jsonDecode(raw);
      return jsonList.map((e) => CategoryModel.fromJson(e)).toList();
    } catch (_) {
      return CategoryModel.defaultCategories;
    }
  }

  Future<void> saveCategories(List<CategoryModel> categories) async {
    final raw = jsonEncode(categories.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyCategories, raw);
  }

  Future<void> addCategory(CategoryModel category) async {
    final list = getCategories();
    list.add(category);
    await saveCategories(list);
  }

  // --- Auth User ---
  UserModel? getUser() {
    final raw = _prefs.getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  Future<void> clearUser() async {
    await _prefs.remove(_keyUser);
  }

  // --- Theme & Locale ---
  AppThemeMode getThemeMode() {
    final val = _prefs.getInt(_keyTheme);
    if (val != null && val < AppThemeMode.values.length) {
      return AppThemeMode.values[val];
    }
    return AppThemeMode.specialNeon; // Impressive default theme!
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    await _prefs.setInt(_keyTheme, mode.index);
  }

  String getLocaleCode() {
    return _prefs.getString(_keyLocale) ?? 'en';
  }

  Future<void> setLocaleCode(String code) async {
    await _prefs.setString(_keyLocale, code);
  }

  // --- Sync Queue ---
  Future<void> enqueueSyncOperation(String id, String op) async {
    final queue = getSyncQueue();
    queue.add({'id': id, 'operation': op, 'timestamp': DateTime.now().toIso8601String()});
    await _prefs.setString(_keySyncQueue, jsonEncode(queue));
  }

  List<Map<String, dynamic>> getSyncQueue() {
    final raw = _prefs.getString(_keySyncQueue);
    if (raw == null || raw.isEmpty) return [];
    try {
      return List<Map<String, dynamic>>.from(jsonDecode(raw));
    } catch (_) {
      return [];
    }
  }

  Future<void> clearSyncQueue() async {
    await _prefs.remove(_keySyncQueue);
  }
}
