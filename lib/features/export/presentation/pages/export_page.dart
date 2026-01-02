import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../attendance/domain/models/attendance.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../task/domain/models/task.dart';
import '../../../task/presentation/providers/task_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../../../core/utils/file_utils.dart';
import '../../../../core/utils/date_utils.dart';

class ExportPage extends ConsumerStatefulWidget {
  final String? employeeId;
  
  const ExportPage({super.key, this.employeeId});
  
  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _includeAttendance = true;
  bool _includeTasks = true;
  bool _isExporting = false;
  
  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _endDate = DateTime.now();
  }
  
  Future<void> _exportData() async {
    setState(() {
      _isExporting = true;
    });
    
    try {
      final profile = ref.read(profileProvider).value;
      if (profile == null) return;
      
      final rows = <List<dynamic>>[];
      
      if (_includeAttendance) {
        final attendanceList = await _getAttendanceData();
        rows.add(['ATTENDANCE DATA']);
        rows.add([]);
        rows.add([
          'Date',
          'Employee',
          'Status',
          'Check-in',
          'Check-out',
          'Late Mark',
          'Overtime',
          'Notes'
        ]);
        
        for (final attendance in attendanceList) {
          rows.add([
            AppDateUtils.formatDisplayDate(attendance.date),
            attendance.userProfile?.fullName ?? 'Unknown',
            attendance.statusDisplay,
            attendance.checkInTime != null
                ? '${attendance.checkInTime!.hour.toString().padLeft(2, '0')}:${attendance.checkInTime!.minute.toString().padLeft(2, '0')}'
                : '',
            attendance.checkOutTime != null
                ? '${attendance.checkOutTime!.hour.toString().padLeft(2, '0')}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}'
                : '',
            attendance.lateMark ? 'Yes' : 'No',
            attendance.isOvertime ? 'Yes' : 'No',
            attendance.notes ?? ''
          ]);
        }
        rows.add([]);
      }
      
      if (_includeTasks) {
        final taskList = await _getTaskData();
        rows.add(['TASK DATA']);
        rows.add([]);
        rows.add([
          'Title',
          'Description',
          'Priority',
          'Status',
          'Assigned Date',
          'Due Date',
          'Assigned To',
          'Created By',
          'Estimated Hours',
          'Actual Hours',
          'Completed At'
        ]);
        
        for (final task in taskList) {
          rows.add([
            task.title,
            task.description ?? '',
            task.priority,
            task.status,
            AppDateUtils.formatDisplayDate(task.assignedDate),
            AppDateUtils.formatDisplayDate(task.dueDate),
            task.assigneeProfile?.fullName ?? (task.isForAllEmployees ? 'All Employees' : ''),
            task.creatorProfile?.fullName ?? 'Unknown',
            task.estimatedHours?.toString() ?? '',
            task.actualHours?.toString() ?? '',
            task.completedAt != null
                ? AppDateUtils.dateTimeFormatter.format(task.completedAt!)
                : ''
          ]);
        }
      }
      
      final fileName = 'export_${DateTime.now().millisecondsSinceEpoch}';
      final file = await FileUtils.writeCsvFile(rows, fileName);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data exported to ${file.path}'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => OpenFile.open(file.path),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }
  
  Future<List<Attendance>> _getAttendanceData() async {
    final profile = ref.read(profileProvider).value;
    String? userId;
    
    if (widget.employeeId != null) {
      userId = widget.employeeId;
    } else if (profile?.isAdmin != true) {
      userId = profile?.id;
    }
    
    final repository = ref.read(attendanceRepositoryProvider);
    return repository.getAttendance(
      userId: userId,
      startDate: _startDate,
      endDate: _endDate,
    );
  }
  
  Future<List<Task>> _getTaskData() async {
    final profile = ref.read(profileProvider).value;
    String? assignedTo;
    
    if (widget.employeeId != null) {
      assignedTo = widget.employeeId;
    } else if (profile?.isAdmin != true) {
      assignedTo = profile?.id;
    }
    
    final repository = ref.read(taskRepositoryProvider);
    return repository.getTasks(
      assignedTo: assignedTo,
      startDate: _startDate,
      endDate: _endDate,
    );
  }
  
  Future<void> _selectStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }
  
  Future<void> _selectEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final profile = ref.read(profileProvider).value;
    final isEmployeePage = widget.employeeId != null || profile?.isAdmin != true;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEmployeePage ? 'Export My Data' : 'Export Data'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Date Range',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectStartDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _startDate != null
                            ? AppDateUtils.formatDisplayDate(_startDate!)
                            : 'Select date',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectEndDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _endDate != null
                            ? AppDateUtils.formatDisplayDate(_endDate!)
                            : 'Select date',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Data to Include',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Attendance Records'),
              value: _includeAttendance,
              onChanged: (value) {
                setState(() {
                  _includeAttendance = value ?? false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Task Records'),
              value: _includeTasks,
              onChanged: (value) {
                setState(() {
                  _includeTasks = value ?? false;
                });
              },
            ),
            const SizedBox(height: 32),
            if (_isExporting)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _exportData,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Export to CSV'),
              ),
            const SizedBox(height: 16),
            const Text(
              'Note: The exported CSV file will be saved in your device\'s downloads folder.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}