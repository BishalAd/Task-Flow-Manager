import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/domain/models/profile.dart';
import '../domain/models/attendance.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/date_utils.dart';

class AttendanceRepository {
  final SupabaseClient _client;

  AttendanceRepository(this._client);

  Future<Attendance> createAttendance(Attendance attendance) async {
    try {
      final response = await _client
          .from('attendance')
          .insert(attendance.toJson())
          .select()
          .single();

      return Attendance.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<Attendance> updateAttendance(Attendance attendance) async {
    try {
      final response = await _client
          .from('attendance')
          .update(attendance.toJson())
          .filter('id', 'eq', attendance.id)
          .select()
          .single();

      return Attendance.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<Attendance?> getTodayAttendance(String userId) async {
    try {
      final today = AppDateUtils.today();

      final response = await _client
          .from('attendance')
          .select()
          .filter('user_id', 'eq', userId)
          .filter('date', 'eq', AppDateUtils.formatDate(today))
          .filter('is_deleted', 'eq', false)
          .maybeSingle();

      if (response == null) return null;
      return Attendance.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<List<Attendance>> getAttendance({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final start = offset;
      final end = offset + limit - 1;

      var query = _client
          .from('attendance')
          .select('''
            *,
            user:profiles!attendance_user_id_fkey(*)
          ''')
          .filter('is_deleted', 'eq', false);

      if (userId != null) {
        query = query.filter('user_id', 'eq', userId);
      }

      if (startDate != null) {
        query = query.filter(
          'date',
          'gte',
          AppDateUtils.formatDate(startDate),
        );
      }

      if (endDate != null) {
        query = query.filter(
          'date',
          'lte',
          AppDateUtils.formatDate(endDate),
        );
      }

      if (statuses != null && statuses.isNotEmpty) {
        query = query.filter('status', 'in', '(${statuses.join(",")})');
      }

      final response = await query
          .order('date', ascending: false)
          .range(start, end);

      return (response as List)
          .map<Attendance>((e) {
            final attendance = Attendance.fromJson(e);
            final user = Profile.fromJson(e['user']);
            return attendance.copyWith(userProfile: user);
          })
          .toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<void> markAttendance(String userId, String status) async {
    try {
      final today = AppDateUtils.today();
      final existing = await getTodayAttendance(userId);

      if (existing != null) {
        await _client
            .from('attendance')
            .update({
              'status': status,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .filter('id', 'eq', existing.id);
      } else {
        await _client.from('attendance').insert({
          'user_id': userId,
          'date': AppDateUtils.formatDate(today),
          'status': status,
          'created_by': userId,
        });
      }
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<void> checkIn(String userId) async {
    try {
      final today = AppDateUtils.today();
      final existing = await getTodayAttendance(userId);
      final now = DateTime.now();

      if (existing != null) {
        await _client
            .from('attendance')
            .update({
              'check_in_time': now.toIso8601String(),
              'updated_at': now.toIso8601String(),
            })
            .filter('id', 'eq', existing.id);
      } else {
        await _client.from('attendance').insert({
          'user_id': userId,
          'date': AppDateUtils.formatDate(today),
          'status': 'present',
          'check_in_time': now.toIso8601String(),
          'created_by': userId,
        });
      }
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<void> checkOut(String userId) async {
    try {
      final existing = await getTodayAttendance(userId);

      if (existing != null) {
        final now = DateTime.now();
        await _client
            .from('attendance')
            .update({
              'check_out_time': now.toIso8601String(),
              'updated_at': now.toIso8601String(),
            })
            .filter('id', 'eq', existing.id);
      }
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
}
