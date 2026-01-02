import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/attendance_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../domain/models/attendance.dart';
import '../../../../core/constants/app_constants.dart';
// import '../../../../core/widgets/app_button.dart';

class AttendancePage extends ConsumerStatefulWidget {
  final String? employeeId;
  
  const AttendancePage({super.key, this.employeeId});
  
  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedStatus;
  
  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _endDate = DateTime.now();
    _loadAttendance();
  }
  
  void _loadAttendance() {
    final profile = ref.read(profileProvider).value;
    String? userId;
    
    if (widget.employeeId != null) {
      userId = widget.employeeId;
    } else if (profile?.isAdmin != true) {
      userId = profile?.id;
    }
    
    ref.read(attendanceProvider.notifier).loadAttendance(
      userId: userId,
      startDate: _startDate,
      endDate: _endDate,
      statuses: _selectedStatus != null ? [_selectedStatus!] : null,
    );
  }
  
  Future<void> _markAttendance(String status) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark Attendance'),
        content: Text('Are you sure you want to mark yourself as ${status.replaceAll('_', ' ')}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await ref.read(attendanceProvider.notifier).markAttendance(status);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attendance marked')),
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
    final profile = ref.read(profileProvider).value;
    final attendanceState = ref.watch(attendanceProvider);
    final todayAttendanceFuture = ref.watch(attendanceProvider.notifier).getTodayAttendance();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.employeeId == null && profile?.isAdmin != true)
            FutureBuilder<Attendance?>(
              future: todayAttendanceFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                
                final todayAttendance = snapshot.data;
                return Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Today\'s Attendance',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (todayAttendance != null)
                          _buildAttendanceStatus(todayAttendance)
                        else
                          _buildAttendanceButtons(),
                      ],
                    ),
                  ),
                );
              },
            ),
          Expanded(
            child: attendanceState.when(
              data: (attendanceList) {
                if (attendanceList.isEmpty) {
                  return const Center(
                    child: Text('No attendance records found'),
                  );
                }
                
                return RefreshIndicator(
                  onRefresh: () async => _loadAttendance(),
                  child: ListView.builder(
                    itemCount: attendanceList.length,
                    itemBuilder: (context, index) {
                      final attendance = attendanceList[index];
                      return _buildAttendanceCard(attendance);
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
                      onPressed: _loadAttendance,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAttendanceStatus(Attendance attendance) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Status:'),
            Chip(
              label: Text(
                attendance.statusDisplay,
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: attendance.statusColor,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (attendance.checkInTime != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Check-in:'),
              Text(
                '${attendance.checkInTime!.hour.toString().padLeft(2, '0')}:${attendance.checkInTime!.minute.toString().padLeft(2, '0')}',
              ),
            ],
          ),
        if (attendance.checkOutTime != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Check-out:'),
              Text(
                '${attendance.checkOutTime!.hour.toString().padLeft(2, '0')}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}',
              ),
            ],
          ),
      ],
    );
  }
  
  Widget _buildAttendanceButtons() {
    return Column(
      children: [
        const Text(
          'Mark your attendance for today',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _markAttendance('present'),
              icon: const Icon(Icons.check_circle),
              label: const Text('Present'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _markAttendance('half_day'),
              icon: const Icon(Icons.hourglass_half),
              label: const Text('Half Day'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade50,
                foregroundColor: Colors.orange,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _markAttendance('leave'),
              icon: const Icon(Icons.beach_access),
              label: const Text('Leave'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildAttendanceCard(Attendance attendance) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${attendance.date.day}/${attendance.date.month}/${attendance.date.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(
                    attendance.statusDisplay,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: attendance.statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (attendance.userProfile != null && widget.employeeId == null)
              Text(
                attendance.userProfile!.fullName,
                style: const TextStyle(color: Colors.grey),
              ),
            if (attendance.checkInTime != null || attendance.checkOutTime != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (attendance.checkInTime != null)
                    Row(
                      children: [
                        const Icon(Icons.login, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${attendance.checkInTime!.hour.toString().padLeft(2, '0')}:${attendance.checkInTime!.minute.toString().padLeft(2, '0')}',
                        ),
                      ],
                    ),
                  if (attendance.checkOutTime != null)
                    Row(
                      children: [
                        if (attendance.checkInTime != null)
                          const SizedBox(width: 16),
                        const Icon(Icons.logout, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${attendance.checkOutTime!.hour.toString().padLeft(2, '0')}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}',
                        ),
                      ],
                    ),
                ],
              ),
            ],
            if (attendance.notes != null) ...[
              const SizedBox(height: 8),
              Text(
                attendance.notes!,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Future<void> _showFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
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
                            child: Text(status.replaceAll('_', ' ').toUpperCase()),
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
                    setState(() {
                      _selectedStatus = null;
                    });
                    _loadAttendance();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _loadAttendance();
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