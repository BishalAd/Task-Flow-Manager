import 'package:supabase_flutter/supabase_flutter.dart';
import '../../task/domain/models/task.dart';
import '../../attendance/domain/models/attendance.dart';
import '../../auth/domain/models/profile.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/extensions/string_extensions.dart';

class ExportRepository {
  final SupabaseClient _client;
  
  ExportRepository(this._client);
  
  Future<List<Map<String, dynamic>>> getAttendanceData({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _client
          .from('attendance')
          .select('''
            *,
            user:profiles!attendance_user_id_fkey(*)
          ''')
          .eq('is_deleted', false);
      
      if (userId != null) {
        query = query.eq('user_id', userId);
      }
      
      if (startDate != null) {
        query = query.gte('date', AppDateUtils.formatDate(startDate));
      }
      
      if (endDate != null) {
        query = query.lte('date', AppDateUtils.formatDate(endDate));
      }
      
      final response = await query;
      
      return (response as List).map((item) {
        final attendance = Attendance.fromJson(item);
        final user = Profile.fromJson(item['user']);
        
        return {
          'Date': AppDateUtils.formatDisplayDate(attendance.date),
          'Employee Name': user.fullName,
          'Employee Email': user.email,
          'Status': attendance.statusDisplay,
          'Check-in Time': attendance.checkInTime != null
              ? '${attendance.checkInTime!.hour.toString().padLeft(2, '0')}:${attendance.checkInTime!.minute.toString().padLeft(2, '0')}'
              : '',
          'Check-out Time': attendance.checkOutTime != null
              ? '${attendance.checkOutTime!.hour.toString().padLeft(2, '0')}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}'
              : '',
          'Late Mark': attendance.lateMark ? 'Yes' : 'No',
          'Overtime': attendance.isOvertime ? 'Yes' : 'No',
          'Notes': attendance.notes ?? '',
        };
      }).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<List<Map<String, dynamic>>> getTaskData({
    String? assignedTo,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _client
          .from('tasks')
          .select('''
            *,
            creator:profiles!tasks_created_by_fkey(*),
            assignee:profiles!tasks_assigned_to_fkey(*)
          ''')
          .eq('is_deleted', false);
      
      if (assignedTo != null) {
        query = query.eq('assigned_to', assignedTo);
      }
      
      if (startDate != null) {
        query = query.gte('due_date', AppDateUtils.formatDate(startDate));
      }
      
      if (endDate != null) {
        query = query.lte('due_date', AppDateUtils.formatDate(endDate));
      }
      
      final response = await query;
      
      return (response as List).map((item) {
        final task = Task.fromJson(item);
        final creator = Profile.fromJson(item['creator']);
        final assignee = item['assignee'] != null
            ? Profile.fromJson(item['assignee'])
            : null;
        
        return {
          'Title': task.title,
          'Description': task.description ?? '',
          'Priority': task.priority.toTitleCase(),
          'Status': task.status.removeUnderscores().toTitleCase(),
          'Assigned Date': AppDateUtils.formatDisplayDate(task.assignedDate),
          'Due Date': AppDateUtils.formatDisplayDate(task.dueDate),
          'Assigned To': assignee?.fullName ?? (task.isForAllEmployees ? 'All Employees' : ''),
          'Assigned To Email': assignee?.email ?? '',
          'Created By': creator.fullName,
          'Created By Email': creator.email,
          'Estimated Hours': task.estimatedHours?.toString() ?? '',
          'Actual Hours': task.actualHours?.toString() ?? '',
          'Completed At': task.completedAt != null
              ? AppDateUtils.dateTimeFormatter.format(task.completedAt!)
              : '',
        };
      }).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<List<Map<String, dynamic>>> getEmployeeData() async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('role', 'employee')
          .eq('is_active', true)
          .eq('is_deleted', false)
          .order('full_name');
      
      return (response as List).map((item) {
        final profile = Profile.fromJson(item);
        
        return {
          'Employee ID': profile.id,
          'Full Name': profile.fullName,
          'Email': profile.email,
          'Department': profile.department ?? '',
          'Position': profile.position ?? '',
          'Phone': profile.phone ?? '',
          'Status': profile.isActive ? 'Active' : 'Inactive',
          'Joined Date': AppDateUtils.formatDisplayDate(profile.createdAt),
          'Last Updated': AppDateUtils.formatDisplayDate(profile.updatedAt),
        };
      }).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
}