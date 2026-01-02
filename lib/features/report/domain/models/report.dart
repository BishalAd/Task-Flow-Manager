import '../../../auth/domain/models/profile.dart';
import 'package:flutter/material.dart';

class Report {
  final String id;
  final String title;
  final String? description;
  final String category;
  final String status;
  final String? severity;
  final String reportedBy;
  final String? assignedTo;
  final DateTime? resolvedAt;
  final String? resolutionNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Profile? reporterProfile;
  final Profile? assigneeProfile;
  
  const Report({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.status,
    this.severity,
    required this.reportedBy,
    this.assignedTo,
    this.resolvedAt,
    this.resolutionNotes,
    required this.createdAt,
    required this.updatedAt,
    this.reporterProfile,
    this.assigneeProfile,
  });
  
  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String,
      status: json['status'] as String,
      severity: json['severity'] as String?,
      reportedBy: json['reported_by'] as String,
      assignedTo: json['assigned_to'] as String?,
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
      resolutionNotes: json['resolution_notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'severity': severity,
      'reported_by': reportedBy,
      'assigned_to': assignedTo,
      'resolution_notes': resolutionNotes,
    };
  }
  
  Report copyWith({
    String? title,
    String? description,
    String? category,
    String? status,
    String? severity,
    String? assignedTo,
    DateTime? resolvedAt,
    String? resolutionNotes,
    Profile? assigneeProfile,
  }) {
    return Report(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      reportedBy: reportedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      reporterProfile: reporterProfile,
      assigneeProfile: assigneeProfile ?? this.assigneeProfile,
    );
  }
  
  bool get isOpen => status == 'open';
  bool get isInProgress => status == 'in_progress';
  bool get isResolved => status == 'resolved';
  
  Color get statusColor {
    switch (status) {
      case 'open':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
  
  Color? get severityColor {
    switch (severity) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow;
      case 'low':
        return Colors.green;
      default:
        return null;
    }
  }
}