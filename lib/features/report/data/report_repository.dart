import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/domain/models/profile.dart';
import '../domain/models/report.dart';
import '../domain/models/report_comment.dart';
import '../../../core/error/failures.dart';

class ReportRepository {
  final SupabaseClient _client;
  
  ReportRepository(this._client);
  
  Future<Report> createReport(Report report) async {
    try {
      final response = await _client
          .from('reports')
          .insert({
            'title': report.title,
            'description': report.description,
            'category': report.category,
            'status': report.status,
            'severity': report.severity,
            'reported_by': report.reportedBy,
            'assigned_to': report.assignedTo,
          })
          .select()
          .single();
      
      return Report.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<Report> updateReport(Report report) async {
    try {
      final response = await _client
          .from('reports')
          .update({
            'title': report.title,
            'description': report.description,
            'category': report.category,
            'status': report.status,
            'severity': report.severity,
            'assigned_to': report.assignedTo,
            'resolution_notes': report.resolutionNotes,
            'resolved_at': report.resolvedAt?.toIso8601String(),
          })
          .eq('id', report.id)
          .select()
          .single();
      
      return Report.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<void> deleteReport(String reportId) async {
    try {
      await _client
          .from('reports')
          .update({
            'is_deleted': true,
            'deleted_at': DateTime.now().toIso8601String()
          })
          .eq('id', reportId);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<Report> getReport(String reportId) async {
    try {
      final response = await _client
          .from('reports')
          .select('*, reporter:profiles!reports_reported_by_fkey(*), assignee:profiles!reports_assigned_to_fkey(*)')
          .eq('id', reportId)
          .eq('is_deleted', false)
          .single();
      
      final reportData = response as Map<String, dynamic>;
      final report = Report.fromJson(reportData);
      
      final reporterData = reportData['reporter'] as Map<String, dynamic>;
      final reporter = Profile.fromJson(reporterData);
      
      Profile? assignee;
      if (reportData['assignee'] != null) {
        final assigneeData = reportData['assignee'] as Map<String, dynamic>;
        assignee = Profile.fromJson(assigneeData);
      }
      
      return Report(
        id: report.id,
        title: report.title,
        description: report.description,
        category: report.category,
        status: report.status,
        severity: report.severity,
        reportedBy: report.reportedBy,
        assignedTo: report.assignedTo,
        resolvedAt: report.resolvedAt,
        resolutionNotes: report.resolutionNotes,
        createdAt: report.createdAt,
        updatedAt: report.updatedAt,
        assigneeProfile: assignee,
      );
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<List<Report>> getReports({
  String? reportedBy,
  String? assignedTo,
  List<String>? statuses,
  String? category,
  int limit = 100,
  int offset = 0,
}) async {
  try {
    // 1️⃣ Start with FILTER BUILDER
    final filterQuery = _client
        .from('reports')
        .select(
          '*, reporter:profiles!reports_reported_by_fkey(*), assignee:profiles!reports_assigned_to_fkey(*)',
        )
        .eq('is_deleted', false);

    // 2️⃣ Apply filters FIRST
    if (reportedBy != null) {
      filterQuery.eq('reported_by', reportedBy);
    }

    if (assignedTo != null) {
      filterQuery.eq('assigned_to', assignedTo);
    }

    if (statuses != null && statuses.isNotEmpty) {
      filterQuery.in_('status', statuses);
    }

    if (category != null) {
      filterQuery.eq('category', category);
    }

    // 3️⃣ Apply transform LAST
    final response = await filterQuery
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    final reportsData = response as List<dynamic>;

    return reportsData.map((data) {
      final reportData = data as Map<String, dynamic>;
      final report = Report.fromJson(reportData);

      final reporter =
          Profile.fromJson(reportData['reporter'] as Map<String, dynamic>);

      Profile? assignee;
      if (reportData['assignee'] != null) {
        assignee =
            Profile.fromJson(reportData['assignee'] as Map<String, dynamic>);
      }

      return report.copyWith(assigneeProfile: assignee);
    }).toList();
  } catch (e) {
    throw DatabaseFailure(e.toString());
  }
}

  
  Future<ReportComment> addComment(ReportComment comment) async {
    try {
      final response = await _client
          .from('report_comments')
          .insert({
            'report_id': comment.reportId,
            'user_id': comment.userId,
            'content': comment.content,
            'is_solution_suggestion': comment.isSolutionSuggestion,
            'is_accepted_solution': comment.isAcceptedSolution,
          })
          .select()
          .single();
      
      return ReportComment.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<List<ReportComment>> getComments(String reportId) async {
    try {
      final response = await _client
          .from('report_comments')
          .select('*, user:profiles!report_comments_user_id_fkey(*)')
          .eq('report_id', reportId)
          .eq('is_deleted', false)
          .order('created_at', ascending: true);
      
      final commentsData = response as List<dynamic>;
      
      return commentsData.map((data) {
        final commentData = data as Map<String, dynamic>;
        final comment = ReportComment.fromJson(commentData);
        
        final userData = commentData['user'] as Map<String, dynamic>;
        final user = Profile.fromJson(userData);
        
        return ReportComment(
          id: comment.id,
          reportId: comment.reportId,
          userId: comment.userId,
          content: comment.content,
          isSolutionSuggestion: comment.isSolutionSuggestion,
          isAcceptedSolution: comment.isAcceptedSolution,
          createdAt: comment.createdAt,
          updatedAt: comment.updatedAt,
          userProfile: user,
        );
      }).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<void> markCommentAsSolution(String commentId) async {
    try {
      await _client
          .from('report_comments')
          .update({'is_accepted_solution': true})
          .eq('id', commentId);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
}