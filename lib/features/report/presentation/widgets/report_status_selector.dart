import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/report.dart';

class ReportStatusSelector extends StatelessWidget {
  final String currentStatus;
  final ValueChanged<String> onStatusChanged;
  final bool enabled;

  const ReportStatusSelector({
    super.key,
    required this.currentStatus,
    required this.onStatusChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: AppConstants.reportStatuses.map((status) {
        final report = Report(
          id: '',
          title: '',
          category: 'general',
          status: status,
          reportedBy: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return ButtonSegment<String>(
          value: status,
          label: Text(status.toUpperCase()),
          icon: Icon(
            _getStatusIcon(status),
            size: 16,
          ),
        );
      }).toList(),
      selected: {currentStatus},
      onSelectionChanged: enabled ? (Set<String> newSelection) {
        if (newSelection.isNotEmpty) {
          onStatusChanged(newSelection.first);
        }
      } : null,
      multiSelectionEnabled: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'open':
        return Icons.circle_outlined;
      case 'in_progress':
        return Icons.hourglass_bottom;
      case 'resolved':
        return Icons.check_circle;
      default:
        return Icons.circle;
    }
  }
}