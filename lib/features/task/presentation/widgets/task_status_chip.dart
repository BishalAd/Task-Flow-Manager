import 'package:flutter/material.dart';
import '../../domain/models/task.dart';

class TaskStatusChip extends StatelessWidget {
  final String status;
  final bool small;
  
  const TaskStatusChip({
    super.key,
    required this.status,
    this.small = false,
  });
  
  @override
  Widget build(BuildContext context) {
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
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: task.statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: task.statusColor),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          color: task.statusColor,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}