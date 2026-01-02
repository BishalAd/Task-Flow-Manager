import 'package:flutter/material.dart';
import '../../domain/models/attendance.dart';

class AttendanceStatusChip extends StatelessWidget {
  final String status;
  final bool small;
  
  const AttendanceStatusChip({
    super.key,
    required this.status,
    this.small = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final attendance = Attendance(
      id: '',
      userId: '',
      date: DateTime.now(),
      status: status,
      lateMark: false,
      isOvertime: false,
    );
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: attendance.statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: attendance.statusColor),
      ),
      child: Text(
        attendance.statusDisplay.toUpperCase(),
        style: TextStyle(
          color: attendance.statusColor,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}