import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/domain/models/profile.dart';
import '../../../auth/presentation/providers/profile_provider.dart';

class TaskFilterDialog extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialStatus;
  final String? initialPriority;
  final String? initialEmployeeId;
  final List<Profile> employees;
  
  const TaskFilterDialog({
    super.key,
    this.initialDate,
    this.initialStatus,
    this.initialPriority,
    this.initialEmployeeId,
    required this.employees,
  });
  
  @override
  State<TaskFilterDialog> createState() => _TaskFilterDialogState();
}

class _TaskFilterDialogState extends State<TaskFilterDialog> {
  late DateTime? _selectedDate;
  late String? _selectedStatus;
  late String? _selectedPriority;
  late String? _selectedEmployeeId;
  
  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _selectedStatus = widget.initialStatus;
    _selectedPriority = widget.initialPriority;
    _selectedEmployeeId = widget.initialEmployeeId;
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Tasks'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _selectedDate != null
                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                      : 'Select date',
                ),
              ),
            ),
            const SizedBox(height: 16),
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
                ...AppConstants.taskStatuses.map((status) {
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
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Priorities'),
                ),
                ...AppConstants.taskPriorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.toTitleCase()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPriority = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedEmployeeId,
              decoration: const InputDecoration(
                labelText: 'Employee',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Employees'),
                ),
                ...widget.employees.map((employee) {
                  return DropdownMenuItem(
                    value: employee.id,
                    child: Text(employee.fullName),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedEmployeeId = value;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({
              'date': null,
              'status': null,
              'priority': null,
              'employeeId': null,
            });
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({
              'date': _selectedDate,
              'status': _selectedStatus,
              'priority': _selectedPriority,
              'employeeId': _selectedEmployeeId,
            });
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}