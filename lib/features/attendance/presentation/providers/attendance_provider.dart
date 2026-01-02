import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/attendance_repository.dart';
import '../../../../features/attendance/domain/models/attendance.dart';
import '../../../../core/network/supabase_client.dart';
import '../../../../core/providers/auth_provider.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AttendanceRepository(client);
});

final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AsyncValue<List<Attendance>>>(
  (ref) => AttendanceNotifier(ref),
);

class AttendanceNotifier extends StateNotifier<AsyncValue<List<Attendance>>> {
  final Ref ref;
  
  AttendanceNotifier(this.ref) : super(const AsyncValue.data([]));
  
  Future<void> loadAttendance({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(attendanceRepositoryProvider);
      final attendance = await repository.getAttendance(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        statuses: statuses,
      );
      state = AsyncValue.data(attendance);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
  
  Future<Attendance?> getTodayAttendance() async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) return null;
    
    final repository = ref.read(attendanceRepositoryProvider);
    return repository.getTodayAttendance(currentUser.id);
  }
  
  Future<void> markAttendance(String status) async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) throw Exception('Not authenticated');
    
    final repository = ref.read(attendanceRepositoryProvider);
    await repository.markAttendance(currentUser.id, status);
    
    await loadAttendance(userId: currentUser.id);
  }
  
  Future<void> checkIn() async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) throw Exception('Not authenticated');
    
    final repository = ref.read(attendanceRepositoryProvider);
    await repository.checkIn(currentUser.id);
    
    await loadAttendance(userId: currentUser.id);
  }
  
  Future<void> checkOut() async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) throw Exception('Not authenticated');
    
    final repository = ref.read(attendanceRepositoryProvider);
    await repository.checkOut(currentUser.id);
    
    await loadAttendance(userId: currentUser.id);
  }
  
  void clear() {
    state = const AsyncValue.data([]);
  }
}