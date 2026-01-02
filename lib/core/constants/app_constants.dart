class AppConstants {
  static const String appName = 'Task Flow Manager';
  static const String appVersion = '1.0.0';
  
  static const List<String> taskStatuses = [
    'pending',
    'in_progress',
    'completed',
    'revision',
    'mistake'
  ];
  
  static const List<String> taskPriorities = [
    'low',
    'medium',
    'high'
  ];
  
  static const List<String> attendanceStatuses = [
    'present',
    'leave',
    'half_day'
  ];
  
  static const List<String> reportStatuses = [
    'open',
    'in_progress',
    'resolved'
  ];
  
  static const List<String> reportSeverities = [
    'low',
    'medium',
    'high',
    'critical'
  ];
}