import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/models/profile.dart';
import '../../../auth/presentation/providers/profile_provider.dart';

class TaskAssignmentSelector extends ConsumerStatefulWidget {
  final String? initialEmployeeId;
  final bool initialIsForAllEmployees;
  final ValueChanged<String?> onEmployeeSelected;
  final ValueChanged<bool> onAllEmployeesChanged;

  const TaskAssignmentSelector({
    super.key,
    this.initialEmployeeId,
    this.initialIsForAllEmployees = false,
    required this.onEmployeeSelected,
    required this.onAllEmployeesChanged,
  });

  @override
  ConsumerState<TaskAssignmentSelector> createState() =>
      _TaskAssignmentSelectorState();
}

class _TaskAssignmentSelectorState
    extends ConsumerState<TaskAssignmentSelector> {
  late String? _selectedEmployeeId;
  late bool _isForAllEmployees;
  List<Profile> _employees = [];

  @override
  void initState() {
    super.initState();
    _selectedEmployeeId = widget.initialEmployeeId;
    _isForAllEmployees = widget.initialIsForAllEmployees;
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    try {
      final employees =
          await ref.read(profileProvider.notifier).getAllEmployees();
      setState(() {
        _employees = employees;
      });
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Assign to all employees'),
          value: _isForAllEmployees,
          onChanged: (value) {
            setState(() {
              _isForAllEmployees = value;
              if (value) {
                _selectedEmployeeId = null;
              }
            });
            widget.onAllEmployeesChanged(value);
          },
        ),
        if (!_isForAllEmployees) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedEmployeeId,
            decoration: const InputDecoration(
              labelText: 'Assign to Employee',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('Select an employee'),
              ),
              ..._employees.map((employee) {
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
              widget.onEmployeeSelected(value);
            },
            validator: (value) {
              if (!_isForAllEmployees && value == null) {
                return 'Please select an employee';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }
}