import 'package:flutter/material.dart';
import '../../domain/models/report.dart';

class ReportStatusChip extends StatelessWidget {
  final String status;
  final bool small;
  
  const ReportStatusChip({
    super.key,
    required this.status,
    this.small = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final report = Report(
      id: '',
      title: '',
      category: 'general',
      status: status,
      reportedBy: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: report.statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: report.statusColor),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: report.statusColor,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}