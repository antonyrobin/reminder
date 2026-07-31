enum PriorityLevel {
  critical,
  high,
  medium,
  low,
  none;

  String get displayName {
    switch (this) {
      case PriorityLevel.critical:
        return 'Critical';
      case PriorityLevel.high:
        return 'High';
      case PriorityLevel.medium:
        return 'Medium';
      case PriorityLevel.low:
        return 'Low';
      case PriorityLevel.none:
        return 'None';
    }
  }
}

enum RepeatInterval {
  none,
  daily,
  everyNthDay,
  weekly,
  monthly,
  quarterly,
  halfYearly,
  annually;

  String get displayName {
    switch (this) {
      case RepeatInterval.none:
        return 'Never';
      case RepeatInterval.daily:
        return 'Daily';
      case RepeatInterval.everyNthDay:
        return 'Custom Days';
      case RepeatInterval.weekly:
        return 'Weekly';
      case RepeatInterval.monthly:
        return 'Monthly';
      case RepeatInterval.quarterly:
        return 'Quarterly';
      case RepeatInterval.halfYearly:
        return 'Half Yearly';
      case RepeatInterval.annually:
        return 'Annually';
    }
  }
}

enum ItemType {
  reminder,
  task,
  event,
  habit;

  String get displayName {
    switch (this) {
      case ItemType.reminder:
        return 'Reminder';
      case ItemType.task:
        return 'Task';
      case ItemType.event:
        return 'Event';
      case ItemType.habit:
        return 'Habit';
    }
  }
}

enum TaskStatus {
  notStarted,
  inProgress,
  onHold,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case TaskStatus.notStarted:
        return 'Not Started';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.onHold:
        return 'On Hold';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum AlertSound {
  chime,
  gentleBell,
  digitalAlarm,
  radarAlert,
  cosmicBeep;

  String get displayName {
    switch (this) {
      case AlertSound.chime:
        return 'Classic Chime';
      case AlertSound.gentleBell:
        return 'Gentle Bell';
      case AlertSound.digitalAlarm:
        return 'Digital Alarm';
      case AlertSound.radarAlert:
        return 'Radar Alert';
      case AlertSound.cosmicBeep:
        return 'Cosmic Beep';
    }
  }
}

enum LeadTime {
  atTime,
  min5,
  min10,
  min15,
  min30,
  hour1,
  hour2,
  day1,
  day2,
  week1;

  String get displayName {
    switch (this) {
      case LeadTime.atTime:
        return 'At time of event';
      case LeadTime.min5:
        return '5 minutes before';
      case LeadTime.min10:
        return '10 minutes before';
      case LeadTime.min15:
        return '15 minutes before';
      case LeadTime.min30:
        return '30 minutes before';
      case LeadTime.hour1:
        return '1 hour before';
      case LeadTime.hour2:
        return '2 hours before';
      case LeadTime.day1:
        return '1 day before';
      case LeadTime.day2:
        return '2 days before';
      case LeadTime.week1:
        return '1 week before';
    }
  }
}

enum SyncStatusState {
  synced,
  pendingSync,
  syncing,
  error;

  String get label {
    switch (this) {
      case SyncStatusState.synced:
        return 'Synced with Firebase';
      case SyncStatusState.pendingSync:
        return 'Saved Offline (Pending Sync)';
      case SyncStatusState.syncing:
        return 'Syncing...';
      case SyncStatusState.error:
        return 'Sync Error';
    }
  }
}

enum AppThemeMode {
  light,
  dark,
  specialNeon;

  String get label {
    switch (this) {
      case AppThemeMode.light:
        return 'Clean Light';
      case AppThemeMode.dark:
        return 'Deep Dark';
      case AppThemeMode.specialNeon:
        return 'Midnight Aurora (Special)';
    }
  }
}
