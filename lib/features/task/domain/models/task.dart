import '../../../auth/domain/models/profile.dart';
import 'package:flutter/material.dart';

class Task {
  final String id;
  final String title;
  final String? description;
  final String priority;
  final String status;
  final DateTime dueDate;
  final DateTime assignedDate;
  final String createdBy;
  final String? assignedTo;
  final bool isForAllEmployees;
  final DateTime? completedAt;
  final double? estimatedHours;
  final double? actualHours;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Profile? creatorProfile;
  final Profile? assigneeProfile;
  
  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.assignedDate,
    required this.createdBy,
    this.assignedTo,
    required this.isForAllEmployees,
    this.completedAt,
    this.estimatedHours,
    this.actualHours,
    required this.createdAt,
    required this.updatedAt,
    this.creatorProfile,
    this.assigneeProfile,
  });
  
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      priority: json['priority'] as String,
      status: json['status'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      assignedDate: DateTime.parse(json['assigned_date'] as String),
      createdBy: json['created_by'] as String,
      assignedTo: json['assigned_to'] as String?,
      isForAllEmployees: json['is_for_all_employees'] as bool,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      estimatedHours: json['estimated_hours'] != null
          ? double.parse(json['estimated_hours'].toString())
          : null,
      actualHours: json['actual_hours'] != null
          ? double.parse(json['actual_hours'].toString())
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'status': status,
      'due_date': dueDate.toIso8601String(),
      'assigned_date': assignedDate.toIso8601String(),
      'assigned_to': assignedTo,
      'is_for_all_employees': isForAllEmployees,
      'estimated_hours': estimatedHours,
      'actual_hours': actualHours,
    };
  }
  
  Task copyWith({
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    String? assignedTo,
    bool? isForAllEmployees,
    DateTime? completedAt,
    double? estimatedHours,
    double? actualHours,
    Profile? assigneeProfile,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      assignedDate: assignedDate,
      createdBy: createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      isForAllEmployees: isForAllEmployees ?? this.isForAllEmployees,
      completedAt: completedAt ?? this.completedAt,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      createdAt: createdAt,
      updatedAt: updatedAt,
      creatorProfile: creatorProfile,
      assigneeProfile: assigneeProfile ?? this.assigneeProfile,
    );
  }
  
  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isRevision => status == 'revision';
  bool get isMistake => status == 'mistake';
  
  Color get statusColor {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'revision':
        return Colors.orange;
      case 'mistake':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  
  Color get priorityColor {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }
}