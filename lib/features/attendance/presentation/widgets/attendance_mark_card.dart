import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/attendance.dart';

class AttendanceMarkCard extends StatelessWidget {
  final Attendance? todayAttendance;
  final ValueChanged<String> onStatusSelected;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;
  final bool canCheckIn;
  final bool canCheckOut;

  const AttendanceMarkCard({
    super.key,
    this.todayAttendance,
    required this.onStatusSelected,
    this.onCheckIn,
    this.onCheckOut,
    this.canCheckIn = true,
    this.canCheckOut = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Today's Attendance",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (todayAttendance != null)
              _buildAttendanceStatus(todayAttendance!)
            else
              _buildAttendanceButtons(),
            const SizedBox(height: 16),
            if (todayAttendance != null && todayAttendance!.status == 'present')
              _buildCheckInOutButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceStatus(Attendance attendance) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Status:'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: attendance.statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: attendance.statusColor),
              ),
              child: Text(
                attendance.statusDisplay.toUpperCase(),
                style: TextStyle(
                  color: attendance.statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (attendance.checkInTime != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Check-in:'),
              Text(
                '${attendance.checkInTime!.hour.toString().padLeft(2, '0')}:${attendance.checkInTime!.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        if (attendance.checkOutTime != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Check-out:'),
                Text(
                  '${attendance.checkOutTime!.hour.toString().padLeft(2, '0')}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAttendanceButtons() {
    return Column(
      children: [
        const Text(
          'Mark your attendance',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: AppConstants.attendanceStatuses.map((status) {
            final attendance = Attendance(
              id: '',
              userId: '',
              date: DateTime.now(),
              status: status,
              lateMark: false,
              isOvertime: false,
            );

            return ElevatedButton.icon(
              onPressed: () => onStatusSelected(status),
              icon: Icon(_getStatusIcon(status)),
              label: Text(attendance.statusDisplay),
              style: ElevatedButton.styleFrom(
                backgroundColor: attendance.statusColor.withOpacity(0.1),
                foregroundColor: attendance.statusColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCheckInOutButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: canCheckIn ? onCheckIn : null,
            icon: const Icon(Icons.login),
            label: const Text('Check In'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade50,
              foregroundColor: Colors.green,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: canCheckOut ? onCheckOut : null,
            icon: const Icon(Icons.logout),
            label: const Text('Check Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade50,
              foregroundColor: Colors.blue,
            ),
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'present':
        return Icons.check_circle;
      case 'half_day':
        return Icons.hourglass_half;
      case 'leave':
        return Icons.beach_access;
      default:
        return Icons.circle;
    }
  }
}