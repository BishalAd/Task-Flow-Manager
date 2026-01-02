import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/task.dart';

class TaskPrioritySelector extends StatelessWidget {
  final String currentPriority;
  final ValueChanged<String> onPriorityChanged;
  final bool enabled;

  const TaskPrioritySelector({
    super.key,
    required this.currentPriority,
    required this.onPriorityChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: AppConstants.taskPriorities.map((priority) {
        final task = Task(
          id: '',
          title: '',
          priority: priority,
          status: 'pending',
          dueDate: DateTime.now(),
          assignedDate: DateTime.now(),
          createdBy: '',
          isForAllEmployees: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return ButtonSegment<String>(
          value: priority,
          label: Text(priority.toUpperCase()),
          icon: Icon(
            _getPriorityIcon(priority),
            size: 16,
          ),
        );
      }).toList(),
      selected: {currentPriority},
      onSelectionChanged: enabled ? (Set<String> newSelection) {
        if (newSelection.isNotEmpty) {
          onPriorityChanged(newSelection.first);
        }
      } : null,
      multiSelectionEnabled: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority) {
      case 'high':
        return Icons.flag;
      case 'medium':
        return Icons.flag_outlined;
      case 'low':
        return Icons.flag_circle_outlined;
      default:
        return Icons.flag;
    }
  }
}