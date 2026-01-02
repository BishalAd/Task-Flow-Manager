import '../../../auth/domain/models/profile.dart';

class ReportComment {
  final String id;
  final String reportId;
  final String userId;
  final String content;
  final bool isSolutionSuggestion;
  final bool isAcceptedSolution;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Profile? userProfile;
  
  const ReportComment({
    required this.id,
    required this.reportId,
    required this.userId,
    required this.content,
    required this.isSolutionSuggestion,
    required this.isAcceptedSolution,
    required this.createdAt,
    required this.updatedAt,
    this.userProfile,
  });
  
  factory ReportComment.fromJson(Map<String, dynamic> json) {
    return ReportComment(
      id: json['id'] as String,
      reportId: json['report_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      isSolutionSuggestion: json['is_solution_suggestion'] as bool,
      isAcceptedSolution: json['is_accepted_solution'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'report_id': reportId,
      'user_id': userId,
      'content': content,
      'is_solution_suggestion': isSolutionSuggestion,
      'is_accepted_solution': isAcceptedSolution,
    };
  }
}