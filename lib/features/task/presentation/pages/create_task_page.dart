import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/task.dart';
import '../providers/task_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../../auth/domain/models/profile.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/auth_provider.dart';


class CreateTaskPage extends ConsumerStatefulWidget {
  const CreateTaskPage({super.key});
  
  @override
  ConsumerState<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends ConsumerState<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimatedHoursController = TextEditingController();
  
  String _priority = 'medium';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  String? _assignedTo;
  bool _isForAllEmployees = false;
  List<Profile> _employees = [];
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _estimatedHoursController.dispose();
    super.dispose();
  }
  
  Future<void> _loadEmployees() async {
    final profile = ref.read(profileProvider).value;
    if (profile?.isAdmin != true) return;
    
    try {
      _employees = await ref.read(profileProvider.notifier).getAllEmployees();
      setState(() {});
    } catch (e) {
      // Handle error
    }
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }
  
  Future<void> _createTask() async {
    if (!_formKey.currentState!.validate()) return;
    
    final profile = ref.read(profileProvider).value;
    final authUser = ref.read(authProvider).value;
    
    if (profile == null || authUser == null) return;
    
    if (!_isForAllEmployees && _assignedTo == null && profile.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an employee or mark for all employees')),
      );
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final task = Task(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _priority,
        status: 'pending',
        dueDate: _dueDate,
        assignedDate: DateTime.now(),
        createdBy: profile.id,
        assignedTo: _isForAllEmployees ? null : _assignedTo,
        isForAllEmployees: _isForAllEmployees,
        completedAt: null,
        estimatedHours: _estimatedHoursController.text.trim().isEmpty
            ? null
            : double.tryParse(_estimatedHoursController.text.trim()),
        actualHours: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await ref.read(tasksProvider.notifier).createTask(task);
      
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final profile = ref.read(profileProvider).value;
    final canAssign = profile?.isAdmin == true || _employees.isNotEmpty;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _createTask,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                textAlignVertical: TextAlignVertical.top,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority *',
                  border: OutlineInputBorder(),
                ),
                items: AppConstants.taskPriorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _priority = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _estimatedHoursController,
                decoration: const InputDecoration(
                  labelText: 'Estimated Hours',
                  border: OutlineInputBorder(),
                  suffixText: 'hours',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final hours = double.tryParse(value);
                    if (hours == null || hours <= 0) {
                      return 'Please enter valid hours';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Due Date *',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                  ),
                ),
              ),
              if (canAssign) ...[
                const SizedBox(height: 24),
                const Text(
                  'Assignment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Assign to all employees'),
                  value: _isForAllEmployees,
                  onChanged: (value) {
                    setState(() {
                      _isForAllEmployees = value;
                      if (value) {
                        _assignedTo = null;
                      }
                    });
                  },
                ),
                if (!_isForAllEmployees) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _assignedTo,
                    decoration: const InputDecoration(
                      labelText: 'Assign to Employee',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Select employee'),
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
                        _assignedTo = value;
                      });
                    },
                  ),
                ],
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}