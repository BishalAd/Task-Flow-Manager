import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/task.dart';
import '../providers/task_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../../../core/constants/app_constants.dart';



class TaskDetailPage extends ConsumerStatefulWidget {
  final String taskId;
  
  const TaskDetailPage({
    super.key,
    required this.taskId,
  });
  
  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  late Future<Task> _taskFuture;
  
  @override
  void initState() {
    super.initState();
    _taskFuture = _loadTask();
  }
  
  Future<Task> _loadTask() async {
    final repository = ref.read(taskRepositoryProvider);
    return repository.getTask(widget.taskId);
  }
  
  Future<void> _updateTaskStatus(Task task, String newStatus) async {
    try {
      final updatedTask = task.copyWith(status: newStatus);
      await ref.read(tasksProvider.notifier).updateTask(updatedTask);
      setState(() {
        _taskFuture = _loadTask();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task status updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await ref.read(tasksProvider.notifier).deleteTask(widget.taskId);
        Navigator.of(context).pop();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          if (profile?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: FutureBuilder<Task>(
        future: _taskFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }
          
          final task = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (task.description != null)
                          Text(
                            task.description!,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildInfoChip(
                              icon: Icons.flag,
                              label: task.priority.toUpperCase(),
                              color: task.priorityColor,
                            ),
                            const SizedBox(width: 8),
                            _buildInfoChip(
                              icon: Icons.circle,
                              label: task.status.replaceAll('_', ' ').toUpperCase(),
                              color: task.statusColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: Icons.calendar_today,
                          label: 'Assigned Date',
                          value: '${task.assignedDate.day}/${task.assignedDate.month}/${task.assignedDate.year}',
                        ),
                        _buildInfoRow(
                          icon: Icons.event,
                          label: 'Due Date',
                          value: '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                        ),
                        if (task.estimatedHours != null)
                          _buildInfoRow(
                            icon: Icons.timer,
                            label: 'Estimated Hours',
                            value: task.estimatedHours.toString(),
                          ),
                        if (task.actualHours != null)
                          _buildInfoRow(
                            icon: Icons.timer,
                            label: 'Actual Hours',
                            value: task.actualHours.toString(),
                          ),
                        if (task.creatorProfile != null)
                          _buildInfoRow(
                            icon: Icons.person_add,
                            label: 'Created By',
                            value: task.creatorProfile!.fullName,
                          ),
                        if (task.assigneeProfile != null)
                          _buildInfoRow(
                            icon: Icons.person,
                            label: 'Assigned To',
                            value: task.assigneeProfile!.fullName,
                          ),
                        if (task.completedAt != null)
                          _buildInfoRow(
                            icon: Icons.check_circle,
                            label: 'Completed At',
                            value: '${task.completedAt!.day}/${task.completedAt!.month}/${task.completedAt!.year} ${task.completedAt!.hour}:${task.completedAt!.minute}',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (profile?.isAdmin == true || profile?.id == task.assignedTo)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Update Status',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: AppConstants.taskStatuses.map((status) {
                              return FilterChip(
                                label: Text(status.replaceAll('_', ' ').toUpperCase()),
                                selected: task.status == status,
                                onSelected: (selected) {
                                  if (selected) {
                                    _updateTaskStatus(task, status);
                                  }
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      backgroundColor: color.withOpacity(0.1),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}