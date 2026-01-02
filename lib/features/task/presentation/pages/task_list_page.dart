import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/task.dart';
import '../providers/task_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import 'task_detail_page.dart';
import 'create_task_page.dart';
// import '../../../../features/profile/presentation/pages/profile_page.dart';
import '../../../../core/constants/app_constants.dart';

class TaskListPage extends ConsumerStatefulWidget {
  final bool showAllTasks;
  final String? employeeId;

  const TaskListPage({
    super.key,
    this.showAllTasks = false,
    this.employeeId,
  });

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  DateTime? _selectedDate;
  String? _selectedStatus;
  String? _selectedPriority;
  String? _selectedEmployee;
  List<Profile> _employees = [];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadData();
  }

  Future<void> _loadData() async {
    if (ref.read(profileProvider).value?.isAdmin == true) {
      try {
        _employees = await ref.read(profileProvider.notifier).getAllEmployees();
      } catch (e) {
        // Handle error
      }
    }
    _loadTasks();
  }

  void _loadTasks() {
    final profile = ref.read(profileProvider).value;
    if (profile == null) return;

    String? assignedTo;
    if (widget.employeeId != null) {
      assignedTo = widget.employeeId;
    } else if (!widget.showAllTasks && !profile.isAdmin) {
      assignedTo = profile.id;
    }

    ref.read(tasksProvider.notifier).loadTasks(
          assignedTo: assignedTo,
          startDate: _selectedDate,
          endDate: _selectedDate,
          statuses: _selectedStatus != null ? [_selectedStatus!] : null,
          priority: _selectedPriority,
        );
  }

  void _onDateSelected(DateTime? date) {
    setState(() {
      _selectedDate = date;
    });
    _loadTasks();
  }

  void _onStatusSelected(String? status) {
    setState(() {
      _selectedStatus = status;
    });
    _loadTasks();
  }

  void _onPrioritySelected(String? priority) {
    setState(() {
      _selectedPriority = priority;
    });
    _loadTasks();
  }

  void _onEmployeeSelected(String? employeeId) {
    setState(() {
      _selectedEmployee = employeeId;
    });
    _loadTasks();
  }

  void _clearFilters() {
    setState(() {
      _selectedDate = DateTime.now();
      _selectedStatus = null;
      _selectedPriority = null;
      _selectedEmployee = null;
    });
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.showAllTasks ? 'All Tasks' : 'My Tasks'),
        actions: [
          if (profile?.isAdmin == true && widget.employeeId == null)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateTaskPage(),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: tasksState.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(
              child: Text('No tasks found'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadTasks(),
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _buildTaskCard(task);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadTasks,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TaskDetailPage(taskId: task.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: task.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: task.statusColor),
                    ),
                    child: Text(
                      task.status.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        color: task.statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (task.description != null)
                Text(
                  task.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: task.priorityColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Priority: ${task.priority.toUpperCase()}',
                    style: TextStyle(
                      color: task.priorityColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              if (task.assigneeProfile != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      task.assigneeProfile!.fullName,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final profile = ref.read(profileProvider).value;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter Tasks'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (profile?.isAdmin == true && _employees.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: _selectedEmployee,
                        decoration: const InputDecoration(
                          labelText: 'Employee',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Employees'),
                          ),
                          ..._employees.map((employee) {
                            return DropdownMenuItem(
                              value: employee.id,
                              child: Text(employee.fullName),
                            );
                          }),
                        ],
                        onChanged: _onEmployeeSelected,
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
                            child:
                                Text(status.replaceAll('_', ' ').toUpperCase()),
                          );
                        }),
                      ],
                      onChanged: _onStatusSelected,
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
                            child: Text(priority.toUpperCase()),
                          );
                        }),
                      ],
                      onChanged: _onPrioritySelected,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _clearFilters();
                  },
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
