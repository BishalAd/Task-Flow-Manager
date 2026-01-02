import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/report_repository.dart';
import '../../../../features/report/domain/models/report.dart';
import '../../../../core/network/supabase_client.dart';
// import '../../../../core/providers/auth_provider.dart';
import '../../../report/domain/models/report_comment.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ReportRepository(client);
});

final reportsProvider = StateNotifierProvider<ReportNotifier, AsyncValue<List<Report>>>(
  (ref) => ReportNotifier(ref),
);

class ReportNotifier extends StateNotifier<AsyncValue<List<Report>>> {
  final Ref ref;
  
  ReportNotifier(this.ref) : super(const AsyncValue.data([]));
  
  Future<void> loadReports({
    String? reportedBy,
    String? assignedTo,
    List<String>? statuses,
    String? category,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(reportRepositoryProvider);
      final reports = await repository.getReports(
        reportedBy: reportedBy,
        assignedTo: assignedTo,
        statuses: statuses,
        category: category,
      );
      state = AsyncValue.data(reports);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
  
  Future<Report> createReport(Report report) async {
    final repository = ref.read(reportRepositoryProvider);
    final createdReport = await repository.createReport(report);
    
    state.whenData((reports) {
      state = AsyncValue.data([createdReport, ...reports]);
    });
    
    return createdReport;
  }
  
  Future<Report> updateReport(Report report) async {
    final repository = ref.read(reportRepositoryProvider);
    final updatedReport = await repository.updateReport(report);
    
    state.whenData((reports) {
      final index = reports.indexWhere((r) => r.id == report.id);
      if (index != -1) {
        final newReports = List<Report>.from(reports);
        newReports[index] = updatedReport;
        state = AsyncValue.data(newReports);
      }
    });
    
    return updatedReport;
  }
  
  Future<void> deleteReport(String reportId) async {
    final repository = ref.read(reportRepositoryProvider);
    await repository.deleteReport(reportId);
    
    state.whenData((reports) {
      state = AsyncValue.data(reports.where((r) => r.id != reportId).toList());
    });
  }
  
  Future<List<ReportComment>> getComments(String reportId) async {
    final repository = ref.read(reportRepositoryProvider);
    return repository.getComments(reportId);
  }
  
  Future<ReportComment> addComment(ReportComment comment) async {
    final repository = ref.read(reportRepositoryProvider);
    return repository.addComment(comment);
  }
  
  Future<void> markCommentAsSolution(String commentId) async {
    final repository = ref.read(reportRepositoryProvider);
    await repository.markCommentAsSolution(commentId);
  }
  
  void clear() {
    state = const AsyncValue.data([]);
  }
}