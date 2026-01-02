import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/profile_provider.dart';

class QuickActions extends ConsumerWidget {
  final bool isAdmin;
  
  const QuickActions({super.key, required this.isAdmin});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isAdmin ? 4 : 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: isAdmin ? _buildAdminActions() : _buildEmployeeActions(),
        ),
      ],
    );
  }
  
  List<Widget> _buildAdminActions() {
    return [
      _buildActionButton(
        icon: Icons.add_task,
        label: 'Create Task',
        onTap: () {
          // Navigate to create task
        },
      ),
      _buildActionButton(
        icon: Icons.people,
        label: 'Employees',
        onTap: () {
          // Navigate to employees
        },
      ),
      _buildActionButton(
        icon: Icons.assignment,
        label: 'Reports',
        onTap: () {
          // Navigate to reports
        },
      ),
      _buildActionButton(
        icon: Icons.download,
        label: 'Export',
        onTap: () {
          // Navigate to export
        },
      ),
    ];
  }
  
  List<Widget> _buildEmployeeActions() {
    return [
      _buildActionButton(
        icon: Icons.task,
        label: 'My Tasks',
        onTap: () {
          // Navigate to tasks
        },
      ),
      _buildActionButton(
        icon: Icons.calendar_view_day,
        label: 'Attendance',
        onTap: () {
          // Navigate to attendance
        },
      ),
      _buildActionButton(
        icon: Icons.report,
        label: 'Submit Report',
        onTap: () {
          // Navigate to create report
        },
      ),
    ];
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: Colors.blue),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}