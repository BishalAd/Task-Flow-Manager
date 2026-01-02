import 'package:flutter/material.dart';
import '../../../auth/domain/models/profile.dart';

class Attendance {
  final String id;
  final String userId;
  final DateTime date;
  final String status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? notes;
  final bool lateMark;
  final bool isOvertime;
  final Profile? userProfile;

  const Attendance({
    required this.id,
    required this.userId,
    required this.date,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.notes,
    required this.lateMark,
    required this.isOvertime,
    this.userProfile,
  });

  /// ✅ JSON → MODEL
  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      status: json['status'] as String,
      checkInTime: json['check_in_time'] != null
          ? DateTime.parse(json['check_in_time'] as String)
          : null,
      checkOutTime: json['check_out_time'] != null
          ? DateTime.parse(json['check_out_time'] as String)
          : null,
      notes: json['notes'] as String?,
      lateMark: json['late_mark'] as bool? ?? false,
      isOvertime: json['is_overtime'] as bool? ?? false,
      userProfile: json['user'] != null
          ? Profile.fromJson(json['user'])
          : null,
    );
  }

  /// ✅ MODEL → JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'date': date.toIso8601String(),
      'status': status,
      'check_in_time': checkInTime?.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'notes': notes,
      'late_mark': lateMark,
      'is_overtime': isOvertime,
    };
  }

  /// ✅ REQUIRED FIX (used by repository)
  Attendance copyWith({
    String? id,
    String? userId,
    DateTime? date,
    String? status,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? notes,
    bool? lateMark,
    bool? isOvertime,
    Profile? userProfile,
  }) {
    return Attendance(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      status: status ?? this.status,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      notes: notes ?? this.notes,
      lateMark: lateMark ?? this.lateMark,
      isOvertime: isOvertime ?? this.isOvertime,
      userProfile: userProfile ?? this.userProfile,
    );
  }

  /// 🎨 UI HELPERS
  Color get statusColor {
    switch (status) {
      case 'present':
        return Colors.green;
      case 'half_day':
        return Colors.orange;
      case 'leave':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String get statusDisplay {
    switch (status) {
      case 'present':
        return 'Present';
      case 'half_day':
        return 'Half Day';
      case 'leave':
        return 'Leave';
      default:
        return 'Unknown';
    }
  }
}
