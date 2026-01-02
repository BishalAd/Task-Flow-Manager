import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class AttendanceFilterDialog extends StatefulWidget {
  final String? initialStatus;
  
  const AttendanceFilterDialog({
    super.key,
    this.initialStatus,
  });
  
  @override
  State<AttendanceFilterDialog> createState() => _AttendanceFilterDialogState();
}

class _AttendanceFilterDialogState extends State<AttendanceFilterDialog> {
  late String? _selectedStatus;
  
  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Attendance'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Statuses'),
                ),
                ...AppConstants.attendanceStatuses.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.removeUnderscores().toTitleCase()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({'status': null});
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({'status': _selectedStatus});
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}