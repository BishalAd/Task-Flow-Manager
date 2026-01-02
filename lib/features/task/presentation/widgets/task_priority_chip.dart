import 'package:flutter/material.dart';
import '../../domain/models/task.dart';

class TaskPriorityChip extends StatelessWidget {
  final String priority;
  final bool small;
  
  const TaskPriorityChip({
    super.key,
    required this.priority,
    this.small = false,
  });
  
  @override
  Widget build(BuildContext context) {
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
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: task.priorityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: task.priorityColor),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          color: task.priorityColor,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}