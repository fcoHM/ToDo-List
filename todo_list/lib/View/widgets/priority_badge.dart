import 'package:flutter/material.dart';
import 'package:todo_list/core/constants.dart';
import 'package:todo_list/core/models/task.dart';

class PriorityBadge extends StatelessWidget {
  final int priority;
  final bool compact;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = kPriorityColors[priority] ?? Colors.grey;
    final bgColor = kPriorityBgColors[priority] ?? Colors.grey.withOpacity(0.2);
    final label = kPriorityLabels[priority] ?? '—';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// Helper extension for quick priority label/color access from a Task
extension TaskPriorityX on Task {
  Color get priorityColor => kPriorityColors[priority] ?? Colors.grey;
  String get priorityLabel => kPriorityLabels[priority] ?? '—';
}
