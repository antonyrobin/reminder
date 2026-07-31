import 'package:equatable/equatable.dart';
import '../../../models/reminder_model.dart';
import '../../../models/report_filter_model.dart';
import '../../../core/constants/app_enums.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();
  @override
  List<Object?> get props => [];
}

class ReminderInitialState extends ReminderState {}

class ReminderLoadingState extends ReminderState {}

class ReminderLoadedState extends ReminderState {
  final List<ReminderModel> allItems;
  final List<ReminderModel> filteredItems;
  final ReportFilterModel activeFilter;
  final SyncStatusState syncStatus;
  final bool isOnline;

  const ReminderLoadedState({
    required this.allItems,
    required this.filteredItems,
    required this.activeFilter,
    required this.syncStatus,
    required this.isOnline,
  });

  int get totalCount => allItems.length;
  int get completedCount => allItems.where((i) => i.isCompleted).length;
  int get overdueCount => allItems.where((i) => i.isOverdue).length;
  int get pendingTasksCount => allItems.where((i) => !i.isCompleted && i.itemType == ItemType.task).length;

  @override
  List<Object?> get props => [allItems, filteredItems, activeFilter, syncStatus, isOnline];
}

class ReminderErrorState extends ReminderState {
  final String message;
  const ReminderErrorState(this.message);
  @override
  List<Object?> get props => [message];
}
