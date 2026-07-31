import 'package:flutter/material.dart';
import '../constants/app_enums.dart';
import '../constants/app_colors.dart';

class PriorityBadge extends StatelessWidget {
  final PriorityLevel priority;

  const PriorityBadge({super.key, required this.priority});

  Color _getPriorityColor() {
    switch (priority) {
      case PriorityLevel.critical:
        return AppColors.priorityCritical;
      case PriorityLevel.high:
        return AppColors.priorityHigh;
      case PriorityLevel.medium:
        return AppColors.priorityMedium;
      case PriorityLevel.low:
        return AppColors.priorityLow;
      case PriorityLevel.none:
        return AppColors.priorityNone;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getPriorityColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            priority.displayName,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
