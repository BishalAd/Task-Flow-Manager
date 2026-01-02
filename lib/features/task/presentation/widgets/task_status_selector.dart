import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/task.dart';

class TaskStatusSelector extends StatelessWidget {
  final String currentStatus;
  final ValueChanged<String> onStatusChanged;
  final bool enabled;

  const TaskStatusSelector({
    super.key,
    required this.currentStatus,
    required this.onStatusChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.taskStatuses.map((status) {
        final task = Task(
          id: '',
          title: '',
          priority: 'medium',
          status: status,
          dueDate: DateTime.now(),
          assignedDate: DateTime.now(),
          createdBy: '',
          isForAllEmployees: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return FilterChip(
          label: Text(status.replaceAll('_', ' ').toUpperCase()),
          selected: currentStatus == status,
          onSelected: enabled ? (selected) {
            if (selected) {
              onStatusChanged(status);
            }
          } : null,
          selectedColor: task.statusColor.withOpacity(0.2),
          backgroundColor: Colors.grey.shade100,
          checkmarkColor: task.statusColor,
          labelStyle: TextStyle(
            color: currentStatus == status ? task.statusColor : Colors.black,
            fontWeight: currentStatus == status ? FontWeight.bold : FontWeight.normal,
          ),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: currentStatus == status ? task.statusColor : Colors.grey.shade400,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
        );
      }).toList(),
    );
  }
}