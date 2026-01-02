import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../task/presentation/providers/task_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/providers/profile_provider.dart';

class TodaySummaryCard extends ConsumerWidget {
  const TodaySummaryCard({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = AppDateUtils.today();
    final profile = ref.watch(profileProvider).value;
    
    return FutureBuilder(
      future: Future.wait([
        ref.read(tasksProvider.notifier).getTodayTasks(),
        ref.read(attendanceProvider.notifier).getTodayAttendance(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        
        final todayTasks = snapshot.data?[0] as List? ?? [];
        final todayAttendance = snapshot.data?[1];
        
        final pendingTasks = todayTasks.where((task) => task.status != 'completed').length;
        final completedTasks = todayTasks.where((task) => task.status == 'completed').length;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Summary",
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
                      icon: Icons.task,
                      value: pendingTasks.toString(),
                      label: 'Pending Tasks',
                      color: Colors.orange,
                    ),
                    _buildStatItem(
                      icon: Icons.check_circle,
                      value: completedTasks.toString(),
                      label: 'Completed',
                      color: Colors.green,
                    ),
                    _buildStatItem(
                      icon: Icons.calendar_view_day,
                      value: todayAttendance != null ? 'Marked' : 'Not Marked',
                      label: 'Attendance',
                      color: todayAttendance != null ? Colors.blue : Colors.grey,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (todayAttendance == null && profile?.isAdmin != true)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to attendance page
                      },
                      child: const Text('Mark Attendance'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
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