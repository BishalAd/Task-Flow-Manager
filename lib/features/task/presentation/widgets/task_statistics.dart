import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../data/task_repository.dart';

class TaskStatistics extends ConsumerWidget {
  final String? employeeId;
  
  const TaskStatistics({super.key, this.employeeId});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider).value;
    final repository = ref.read(taskRepositoryProvider);
    
    return FutureBuilder(
      future: _getStatistics(repository, profile, employeeId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        
        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: ${snapshot.error}'),
            ),
          );
        }
        
        final stats = snapshot.data as Map<String, int>;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Task Statistics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      value: stats['pending']?.toString() ?? '0',
                      label: 'Pending',
                      color: Colors.grey,
                    ),
                    _buildStatItem(
                      value: stats['in_progress']?.toString() ?? '0',
                      label: 'In Progress',
                      color: Colors.blue,
                    ),
                    _buildStatItem(
                      value: stats['completed']?.toString() ?? '0',
                      label: 'Completed',
                      color: Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      value: stats['revision']?.toString() ?? '0',
                      label: 'Revision',
                      color: Colors.orange,
                    ),
                    _buildStatItem(
                      value: stats['mistake']?.toString() ?? '0',
                      label: 'Mistake',
                      color: Colors.red,
                    ),
                    _buildStatItem(
                      value: stats['total']?.toString() ?? '0',
                      label: 'Total',
                      color: Colors.purple,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Future<Map<String, int>> _getStatistics(
    TaskRepository repository,
    Profile? profile,
    String? employeeId,
  ) async {
    String? assignedTo;
    
    if (employeeId != null) {
      assignedTo = employeeId;
    } else if (profile?.isAdmin != true) {
      assignedTo = profile?.id;
    }
    
    final tasks = await repository.getTasks(
      assignedTo: assignedTo,
      statuses: null,
    );
    
    final stats = {
      'pending': 0,
      'in_progress': 0,
      'completed': 0,
      'revision': 0,
      'mistake': 0,
      'total': tasks.length,
    };
    
    for (final task in tasks) {
      stats[task.status] = (stats[task.status] ?? 0) + 1;
    }
    
    return stats;
  }
  
  Widget _buildStatItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}