import 'package:equatable/equatable.dart';
import '../core/constants/app_enums.dart';

class ReminderModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final PriorityLevel priority;
  final ItemType itemType;
  final bool isFullDay;
  final DateTime dateTime;
  final DateTime? endDateTime;
  final LeadTime leadTime;
  final AlertSound alertSound;
  final RepeatInterval repeatInterval;
  final int repeatNthDay; // e.g. every 3 days
  final String categoryId;
  final List<String> tags;
  final bool isCompleted;
  final DateTime? completedAt;
  final SyncStatusState syncStatus;
  final String ownerId;
  final List<String> sharedWithUserIds; // Multi-user sharing
  final DateTime createdAt;
  final DateTime updatedAt;

  // Task-specific fields
  final TaskStatus taskStatus;
  final double completionPercentage; // 0.0 to 100.0
  final DateTime? dueDate;

  const ReminderModel({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = PriorityLevel.medium,
    this.itemType = ItemType.reminder,
    this.isFullDay = false,
    required this.dateTime,
    this.endDateTime,
    this.leadTime = LeadTime.atTime,
    this.alertSound = AlertSound.chime,
    this.repeatInterval = RepeatInterval.none,
    this.repeatNthDay = 1,
    this.categoryId = 'cat_personal',
    this.tags = const [],
    this.isCompleted = false,
    this.completedAt,
    this.syncStatus = SyncStatusState.pendingSync,
    required this.ownerId,
    this.sharedWithUserIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.taskStatus = TaskStatus.notStarted,
    this.completionPercentage = 0.0,
    this.dueDate,
  });

  bool get isOverdue {
    if (isCompleted) return false;
    return DateTime.now().isAfter(dateTime);
  }

  ReminderModel copyWith({
    String? id,
    String? title,
    String? description,
    PriorityLevel? priority,
    ItemType? itemType,
    bool? isFullDay,
    DateTime? dateTime,
    DateTime? endDateTime,
    LeadTime? leadTime,
    AlertSound? alertSound,
    RepeatInterval? repeatInterval,
    int? repeatNthDay,
    String? categoryId,
    List<String>? tags,
    bool? isCompleted,
    DateTime? completedAt,
    SyncStatusState? syncStatus,
    String? ownerId,
    List<String>? sharedWithUserIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    TaskStatus? taskStatus,
    double? completionPercentage,
    DateTime? dueDate,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      itemType: itemType ?? this.itemType,
      isFullDay: isFullDay ?? this.isFullDay,
      dateTime: dateTime ?? this.dateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      leadTime: leadTime ?? this.leadTime,
      alertSound: alertSound ?? this.alertSound,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      repeatNthDay: repeatNthDay ?? this.repeatNthDay,
      categoryId: categoryId ?? this.categoryId,
      tags: tags ?? this.tags,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      ownerId: ownerId ?? this.ownerId,
      sharedWithUserIds: sharedWithUserIds ?? this.sharedWithUserIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      taskStatus: taskStatus ?? this.taskStatus,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.index,
      'itemType': itemType.index,
      'isFullDay': isFullDay,
      'dateTime': dateTime.toIso8601String(),
      'endDateTime': endDateTime?.toIso8601String(),
      'leadTime': leadTime.index,
      'alertSound': alertSound.index,
      'repeatInterval': repeatInterval.index,
      'repeatNthDay': repeatNthDay,
      'categoryId': categoryId,
      'tags': tags,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'syncStatus': syncStatus.index,
      'ownerId': ownerId,
      'sharedWithUserIds': sharedWithUserIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'taskStatus': taskStatus.index,
      'completionPercentage': completionPercentage,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      priority: PriorityLevel.values[json['priority'] as int? ?? 2],
      itemType: ItemType.values[json['itemType'] as int? ?? 0],
      isFullDay: json['isFullDay'] as bool? ?? false,
      dateTime: DateTime.parse(json['dateTime'] as String),
      endDateTime: json['endDateTime'] != null
          ? DateTime.parse(json['endDateTime'] as String)
          : null,
      leadTime: LeadTime.values[json['leadTime'] as int? ?? 0],
      alertSound: AlertSound.values[json['alertSound'] as int? ?? 0],
      repeatInterval: RepeatInterval.values[json['repeatInterval'] as int? ?? 0],
      repeatNthDay: json['repeatNthDay'] as int? ?? 1,
      categoryId: json['categoryId'] as String? ?? 'cat_personal',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      syncStatus: SyncStatusState.values[json['syncStatus'] as int? ?? 0],
      ownerId: json['ownerId'] as String? ?? 'guest',
      sharedWithUserIds: (json['sharedWithUserIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      taskStatus: TaskStatus.values[json['taskStatus'] as int? ?? 0],
      completionPercentage: (json['completionPercentage'] as num? ?? 0.0).toDouble(),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        priority,
        itemType,
        isFullDay,
        dateTime,
        endDateTime,
        leadTime,
        alertSound,
        repeatInterval,
        repeatNthDay,
        categoryId,
        tags,
        isCompleted,
        completedAt,
        syncStatus,
        ownerId,
        sharedWithUserIds,
        createdAt,
        updatedAt,
        taskStatus,
        completionPercentage,
        dueDate,
      ];
}
