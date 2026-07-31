import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/firebase_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/constants/app_enums.dart';
import '../../../models/reminder_model.dart';
import '../../../models/report_filter_model.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final LocalStorageService _storage;
  final FirebaseSyncService _syncService;
  final NotificationService _notificationService;

  StreamSubscription? _syncSub;
  StreamSubscription? _connSub;
  SyncStatusState _currentSyncStatus = SyncStatusState.synced;
  bool _isOnline = true;
  ReportFilterModel _filter = ReportFilterModel.empty();

  ReminderBloc(this._storage, this._syncService, this._notificationService)
      : super(ReminderInitialState()) {
    on<LoadRemindersEvent>(_onLoadReminders);
    on<AddReminderEvent>(_onAddReminder);
    on<UpdateReminderEvent>(_onUpdateReminder);
    on<ToggleReminderCompletionEvent>(_onToggleCompletion);
    on<UpdateTaskProgressEvent>(_onUpdateProgress);
    on<DeleteReminderEvent>(_onDeleteReminder);
    on<ApplyReportFilterEvent>(_onApplyFilter);
    on<TriggerSyncEvent>(_onTriggerSync);

    _syncSub = _syncService.syncStatusStream.listen((status) {
      _currentSyncStatus = status;
      add(LoadRemindersEvent());
    });

    _connSub = _syncService.connectivityStream.listen((online) {
      _isOnline = online;
      add(LoadRemindersEvent());
    });
  }

  @override
  Future<void> close() {
    _syncSub?.cancel();
    _connSub?.cancel();
    return super.close();
  }

  Future<void> _onLoadReminders(
      LoadRemindersEvent event, Emitter<ReminderState> emit) async {
    final all = _storage.getReminders();
    final filtered = _applyFilterLogic(all, _filter);
    emit(ReminderLoadedState(
      allItems: all,
      filteredItems: filtered,
      activeFilter: _filter,
      syncStatus: _currentSyncStatus,
      isOnline: _isOnline,
    ));
  }

  Future<void> _onAddReminder(
      AddReminderEvent event, Emitter<ReminderState> emit) async {
    await _storage.saveReminder(event.reminder);
    await _notificationService.scheduleReminderNotification(event.reminder);
    add(LoadRemindersEvent());
  }

  Future<void> _onUpdateReminder(
      UpdateReminderEvent event, Emitter<ReminderState> emit) async {
    await _storage.saveReminder(event.reminder);
    await _notificationService.scheduleReminderNotification(event.reminder);
    add(LoadRemindersEvent());
  }

  Future<void> _onToggleCompletion(
      ToggleReminderCompletionEvent event, Emitter<ReminderState> emit) async {
    final all = _storage.getReminders();
    final index = all.indexWhere((i) => i.id == event.reminderId);
    if (index >= 0) {
      final current = all[index];
      final nextStatus = !current.isCompleted;
      final updated = current.copyWith(
        isCompleted: nextStatus,
        completedAt: nextStatus ? DateTime.now() : null,
        taskStatus: nextStatus ? TaskStatus.completed : TaskStatus.inProgress,
        completionPercentage: nextStatus ? 100.0 : current.completionPercentage,
        syncStatus: SyncStatusState.pendingSync,
      );
      await _storage.saveReminder(updated);
      if (nextStatus) {
        await _notificationService.triggerAlertSound(current.alertSound.displayName);
      }
      add(LoadRemindersEvent());
    }
  }

  Future<void> _onUpdateProgress(
      UpdateTaskProgressEvent event, Emitter<ReminderState> emit) async {
    final all = _storage.getReminders();
    final index = all.indexWhere((i) => i.id == event.reminderId);
    if (index >= 0) {
      final current = all[index];
      final isDone = event.progress >= 100.0;
      final updated = current.copyWith(
        completionPercentage: event.progress,
        isCompleted: isDone,
        completedAt: isDone ? DateTime.now() : null,
        taskStatus: isDone
            ? TaskStatus.completed
            : (event.progress > 0 ? TaskStatus.inProgress : TaskStatus.notStarted),
        syncStatus: SyncStatusState.pendingSync,
      );
      await _storage.saveReminder(updated);
      add(LoadRemindersEvent());
    }
  }

  Future<void> _onDeleteReminder(
      DeleteReminderEvent event, Emitter<ReminderState> emit) async {
    await _storage.deleteReminder(event.reminderId);
    await _notificationService.cancelReminderNotification(event.reminderId);
    add(LoadRemindersEvent());
  }

  Future<void> _onApplyFilter(
      ApplyReportFilterEvent event, Emitter<ReminderState> emit) async {
    _filter = event.filter;
    add(LoadRemindersEvent());
  }

  Future<void> _onTriggerSync(
      TriggerSyncEvent event, Emitter<ReminderState> emit) async {
    await _syncService.triggerBackgroundSync();
  }

  List<ReminderModel> _applyFilterLogic(
      List<ReminderModel> items, ReportFilterModel f) {
    return items.where((item) {
      if (f.priority != null && item.priority != f.priority) return false;
      if (f.taskStatus != null && item.taskStatus != f.taskStatus) return false;
      if (f.itemType != null && item.itemType != f.itemType) return false;
      if (f.categoryId != null && item.categoryId != f.categoryId) return false;
      if (f.isCompletedOnly != null && item.isCompleted != f.isCompletedOnly) return false;

      if (f.searchQuery != null && f.searchQuery!.isNotEmpty) {
        final query = f.searchQuery!.toLowerCase();
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchDesc = item.description.toLowerCase().contains(query);
        if (!matchTitle && !matchDesc) return false;
      }

      if (f.dateRange != null) {
        if (item.dateTime.isBefore(f.dateRange!.start) ||
            item.dateTime.isAfter(f.dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
