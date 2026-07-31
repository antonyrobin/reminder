import 'package:equatable/equatable.dart';
import '../../../models/reminder_model.dart';
import '../../../models/report_filter_model.dart';

abstract class ReminderEvent extends Equatable {
  const ReminderEvent();
  @override
  List<Object?> get props => [];
}

class LoadRemindersEvent extends ReminderEvent {}

class AddReminderEvent extends ReminderEvent {
  final ReminderModel reminder;
  const AddReminderEvent(this.reminder);
  @override
  List<Object?> get props => [reminder];
}

class UpdateReminderEvent extends ReminderEvent {
  final ReminderModel reminder;
  const UpdateReminderEvent(this.reminder);
  @override
  List<Object?> get props => [reminder];
}

class ToggleReminderCompletionEvent extends ReminderEvent {
  final String reminderId;
  const ToggleReminderCompletionEvent(this.reminderId);
  @override
  List<Object?> get props => [reminderId];
}

class UpdateTaskProgressEvent extends ReminderEvent {
  final String reminderId;
  final double progress;
  const UpdateTaskProgressEvent(this.reminderId, this.progress);
  @override
  List<Object?> get props => [reminderId, progress];
}

class DeleteReminderEvent extends ReminderEvent {
  final String reminderId;
  const DeleteReminderEvent(this.reminderId);
  @override
  List<Object?> get props => [reminderId];
}

class ApplyReportFilterEvent extends ReminderEvent {
  final ReportFilterModel filter;
  const ApplyReportFilterEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}

class TriggerSyncEvent extends ReminderEvent {}
