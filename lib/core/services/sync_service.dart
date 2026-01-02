import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/task/data/task_repository.dart';
import '../../features/attendance/data/attendance_repository.dart';
import '../../features/report/data/report_repository.dart';
import '../utils/date_utils.dart';

class SyncService {
  final SupabaseClient _client;
  final TaskRepository _taskRepository;
  final AttendanceRepository _attendanceRepository;
  final ReportRepository _reportRepository;

  SyncService({
    required SupabaseClient client,
    required TaskRepository taskRepository,
    required AttendanceRepository attendanceRepository,
    required ReportRepository reportRepository,
  })  : _client = client,
        _taskRepository = taskRepository,
        _attendanceRepository = attendanceRepository,
        _reportRepository = reportRepository;

  Future<void> syncAllData() async {
    try {
      await _syncTasks();
      await _syncAttendance();
      await _syncReports();
      await _forwardOverdueTasks();
    } catch (e) {
      print('Sync error: $e');
      rethrow;
    }
  }

  Future<void> _syncTasks() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final tasks = await _taskRepository.getTasks(
      assignedTo: userId,
      limit: 100,
    );

    // Update local cache if needed
    print('Synced ${tasks.length} tasks');
  }

  Future<void> _syncAttendance() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final attendance = await _attendanceRepository.getAttendance(
      userId: userId,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
    );

    print('Synced ${attendance.length} attendance records');
  }

  Future<void> _syncReports() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final reports = await _reportRepository.getReports(
      reportedBy: userId,
      limit: 50,
    );

    print('Synced ${reports.length} reports');
  }

  Future<void> _forwardOverdueTasks() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final today = AppDateUtils.today();
    final yesterday = today.subtract(const Duration(days: 1));

    final overdueTasks = await _taskRepository.getTasks(
      assignedTo: userId,
      startDate: yesterday,
      endDate: yesterday,
      statuses: ['pending', 'in_progress', 'revision', 'mistake'],
    );

    for (final task in overdueTasks) {
      await _taskRepository.updateTask(
        task.copyWith(
          dueDate: today,
          assignedDate: today,
        ),
      );
    }

    if (overdueTasks.isNotEmpty) {
      print('Forwarded ${overdueTasks.length} overdue tasks');
    }
  }

  Future<void> checkPendingActions() async {
    // Check for pending actions that need to be synced
    // This could include offline actions that need to be uploaded
    print('Checking pending actions...');
  }

  Future<bool> isConnected() async {
    try {
      await _client.from('profiles').select('count').limit(1).single();
      return true;
    } catch (e) {
      return false;
    }
  }
}