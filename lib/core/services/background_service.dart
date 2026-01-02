import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/date_utils.dart';

class BackgroundService {
  static final BackgroundService _instance = BackgroundService._internal();
  factory BackgroundService() => _instance;
  BackgroundService._internal();
  
  Future<void> checkAndForwardTasks() async {
    try {
      final client = Supabase.instance.client;
      final yesterday = AppDateUtils.today().subtract(const Duration(days: 1));
      
      // Get incomplete tasks from yesterday
      final response = await client
          .from('tasks')
          .select()
          .eq('due_date', AppDateUtils.formatDate(yesterday))
          .neq('status', 'completed')
          .eq('is_deleted', false);
      
      final tasks = response as List;
      
      if (tasks.isNotEmpty) {
        // Forward each task to today
        for (final task in tasks) {
          await client
              .from('tasks')
              .update({
                'due_date': AppDateUtils.formatDate(AppDateUtils.today()),
                'assigned_date': AppDateUtils.formatDate(AppDateUtils.today()),
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', task['id']);
        }
      }
    } catch (e) {
      // Log error but don't crash
      print('Error in background task forwarding: $e');
    }
  }
  
  Future<void> checkAttendanceReminders() async {
    try {
      final client = Supabase.instance.client;
      final today = AppDateUtils.today();
      
      // Get employees who haven't marked attendance today
      final response = await client
          .from('profiles')
          .select('id, full_name, email')
          .eq('role', 'employee')
          .eq('is_active', true)
          .eq('is_deleted', false);
      
      final employees = response as List;
      
      for (final employee in employees) {
        final attendance = await client
            .from('attendance')
            .select()
            .eq('user_id', employee['id'])
            .eq('date', AppDateUtils.formatDate(today))
            .eq('is_deleted', false)
            .maybeSingle();
        
        if (attendance == null) {
          // Employee hasn't marked attendance today
          // Could send notification here
          print('Reminder: ${employee['full_name']} hasn\'t marked attendance today');
        }
      }
    } catch (e) {
      print('Error in attendance reminders: $e');
    }
  }
}