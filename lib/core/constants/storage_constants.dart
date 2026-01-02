class StorageConstants {
  static const String profileImages = 'profile-images';
  static const String taskAttachments = 'task-attachments';
  static const String reportAttachments = 'report-attachments';
  
  static String getProfileImagePath(String userId) {
    return '$profileImages/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
  }
  
  static String getTaskAttachmentPath(String taskId) {
    return '$taskAttachments/$taskId/${DateTime.now().millisecondsSinceEpoch}';
  }
  
  static String getReportAttachmentPath(String reportId) {
    return '$reportAttachments/$reportId/${DateTime.now().millisecondsSinceEpoch}';
  }
}