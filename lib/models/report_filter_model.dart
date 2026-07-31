import 'package:flutter/material.dart';
import '../core/constants/app_enums.dart';

class ReportFilterModel {
  final DateTimeRange? dateRange;
  final PriorityLevel? priority;
  final TaskStatus? taskStatus;
  final ItemType? itemType;
  final String? categoryId;
  final String? searchQuery;
  final bool? isCompletedOnly;

  const ReportFilterModel({
    this.dateRange,
    this.priority,
    this.taskStatus,
    this.itemType,
    this.categoryId,
    this.searchQuery,
    this.isCompletedOnly,
  });

  bool get hasActiveFilter =>
      dateRange != null ||
      priority != null ||
      taskStatus != null ||
      itemType != null ||
      categoryId != null ||
      (searchQuery != null && searchQuery!.isNotEmpty) ||
      isCompletedOnly != null;

  ReportFilterModel copyWith({
    DateTimeRange? dateRange,
    PriorityLevel? priority,
    TaskStatus? taskStatus,
    ItemType? itemType,
    String? categoryId,
    String? searchQuery,
    bool? isCompletedOnly,
    bool clearDateRange = false,
    bool clearPriority = false,
    bool clearTaskStatus = false,
    bool clearItemType = false,
    bool clearCategory = false,
  }) {
    return ReportFilterModel(
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      priority: clearPriority ? null : (priority ?? this.priority),
      taskStatus: clearTaskStatus ? null : (taskStatus ?? this.taskStatus),
      itemType: clearItemType ? null : (itemType ?? this.itemType),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      isCompletedOnly: isCompletedOnly ?? this.isCompletedOnly,
    );
  }

  static ReportFilterModel empty() => const ReportFilterModel();
}
