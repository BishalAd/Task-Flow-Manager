import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  Future<void> logLogin({String? method}) async {
    await _analytics.logLogin(loginMethod: method);
  }

  Future<void> logSignUp({String? method}) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  Future<void> logTaskCreated({String? taskId, String? priority}) async {
    await logEvent(
      name: 'task_created',
      parameters: {
        'task_id': taskId,
        'priority': priority,
      },
    );
  }

  Future<void> logTaskCompleted({String? taskId, int? duration}) async {
    await logEvent(
      name: 'task_completed',
      parameters: {
        'task_id': taskId,
        'duration': duration,
      },
    );
  }

  Future<void> logAttendanceMarked({String? status}) async {
    await logEvent(
      name: 'attendance_marked',
      parameters: {'status': status},
    );
  }

  Future<void> logReportCreated({String? reportId, String? category}) async {
    await logEvent(
      name: 'report_created',
      parameters: {
        'report_id': reportId,
        'category': category,
      },
    );
  }

  Future<void> setUserProperties({
    String? userId,
    String? userRole,
    String? department,
  }) async {
    await _analytics.setUserId(id: userId);
    await _analytics.setUserProperty(name: 'user_role', value: userRole);
    await _analytics.setUserProperty(name: 'department', value: department);
  }

  Future<void> setCurrentScreen({required String screenName}) async {
    await _analytics.setCurrentScreen(screenName: screenName);
  }
}