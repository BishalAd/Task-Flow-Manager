import 'package:flutter/material.dart';

class PermissionEditor extends StatefulWidget {
  final bool initialCanCreateTasks;
  final bool initialCanAssignTasks;
  final bool initialCanManageReports;
  final bool initialCanExportData;
  final void Function(
    bool canCreateTasks,
    bool canAssignTasks,
    bool canManageReports,
    bool canExportData,
  ) onPermissionsChanged;

  const PermissionEditor({
    super.key,
    required this.initialCanCreateTasks,
    required this.initialCanAssignTasks,
    required this.initialCanManageReports,
    required this.initialCanExportData,
    required this.onPermissionsChanged,
  });

  @override
  State<PermissionEditor> createState() => _PermissionEditorState();
}

class _PermissionEditorState extends State<PermissionEditor> {
  late bool _canCreateTasks;
  late bool _canAssignTasks;
  late bool _canManageReports;
  late bool _canExportData;

  @override
  void initState() {
    super.initState();
    _canCreateTasks = widget.initialCanCreateTasks;
    _canAssignTasks = widget.initialCanAssignTasks;
    _canManageReports = widget.initialCanManageReports;
    _canExportData = widget.initialCanExportData;
  }

  void _updatePermissions() {
    widget.onPermissionsChanged(
      _canCreateTasks,
      _canAssignTasks,
      _canManageReports,
      _canExportData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Permissions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Create Tasks'),
              subtitle: const Text('Allow creating new tasks'),
              value: _canCreateTasks,
              onChanged: (value) {
                setState(() {
                  _canCreateTasks = value;
                });
                _updatePermissions();
              },
            ),
            SwitchListTile(
              title: const Text('Assign Tasks'),
              subtitle: const Text('Allow assigning tasks to others'),
              value: _canAssignTasks,
              onChanged: (value) {
                setState(() {
                  _canAssignTasks = value;
                });
                _updatePermissions();
              },
            ),
            SwitchListTile(
              title: const Text('Manage Reports'),
              subtitle: const Text('Allow managing reports and issues'),
              value: _canManageReports,
              onChanged: (value) {
                setState(() {
                  _canManageReports = value;
                });
                _updatePermissions();
              },
            ),
            SwitchListTile(
              title: const Text('Export Data'),
              subtitle: const Text('Allow exporting data to CSV'),
              value: _canExportData,
              onChanged: (value) {
                setState(() {
                  _canExportData = value;
                });
                _updatePermissions();
              },
            ),
          ],
        ),
      ),
    );
  }
}