import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import '../../features/task/presentation/providers/task_provider.dart';
import '../../features/report/presentation/providers/report_provider.dart';
import '../../features/attendance/presentation/providers/attendance_provider.dart';

class RealtimeService {
  final SupabaseClient _client;
  RealtimeChannel? _taskChannel;
  RealtimeChannel? _reportChannel;
  RealtimeChannel? _attendanceChannel;
  
  RealtimeService(this._client);
  
  void initializeRealtimeSubscriptions(String userId) {
    _initializeTaskSubscription(userId);
    _initializeReportSubscription(userId);
    _initializeAttendanceSubscription(userId);
  }
  
  void _initializeTaskSubscription(String userId) {
    _taskChannel = _client.channel('tasks-$userId')
      ..on(
        RealtimeListenTypes.postgresChanges,
        ChannelFilter(
          event: '*',
          schema: 'public',
          table: 'tasks',
        ),
        (payload, [ref]) {
          print('Task update received: $payload');
          // Handle task updates
        },
      )
      ..subscribe();
  }
  
  void _initializeReportSubscription(String userId) {
    _reportChannel = _client.channel('reports-$userId')
      ..on(
        RealtimeListenTypes.postgresChanges,
        ChannelFilter(
          event: '*',
          schema: 'public',
          table: 'reports',
          filter: 'reported_by=eq.$userId',
        ),
        (payload, [ref]) {
          print('Report update received: $payload');
          // Handle report updates
        },
      )
      ..subscribe();
  }
  
  void _initializeAttendanceSubscription(String userId) {
    _attendanceChannel = _client.channel('attendance-$userId')
      ..on(
        RealtimeListenTypes.postgresChanges,
        ChannelFilter(
          event: '*',
          schema: 'public',
          table: 'attendance',
          filter: 'user_id=eq.$userId',
        ),
        (payload, [ref]) {
          print('Attendance update received: $payload');
          // Handle attendance updates
        },
      )
      ..subscribe();
  }
  
  void cleanup() {
    _taskChannel?.unsubscribe();
    _reportChannel?.unsubscribe();
    _attendanceChannel?.unsubscribe();
  }
}