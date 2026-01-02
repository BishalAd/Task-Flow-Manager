import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/report.dart';
import '../../domain/models/report_comment.dart';
import '../providers/report_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
// import '../../domain/models/report.dart';
// import '../../domain/models/report_comment.dart';
// import '../providers/report_provider.dart';
// import '../../../../core/constants/app_constants.dart';

class ReportDetailPage extends ConsumerStatefulWidget {
  final String reportId;
  
  const ReportDetailPage({super.key, required this.reportId});
  
  @override
  ConsumerState<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends ConsumerState<ReportDetailPage> {
  late Future<Report> _reportFuture;
  late Future<List<ReportComment>> _commentsFuture;
  final _commentController = TextEditingController();
  bool _isSolutionSuggestion = false;
  
  @override
  void initState() {
    super.initState();
    _reportFuture = _loadReport();
    _commentsFuture = _loadComments();
  }
  
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
  
  Future<Report> _loadReport() async {
    final repository = ref.read(reportRepositoryProvider);
    return repository.getReport(widget.reportId);
  }
  
  Future<List<ReportComment>> _loadComments() async {
    final repository = ref.read(reportRepositoryProvider);
    return repository.getComments(widget.reportId);
  }
  
  Future<void> _updateReportStatus(Report report, String newStatus) async {
    try {
      final updatedReport = report.copyWith(status: newStatus);
      if (newStatus == 'resolved') {
        updatedReport.resolvedAt = DateTime.now();
      }
      
      await ref.read(reportsProvider.notifier).updateReport(updatedReport);
      setState(() {
        _reportFuture = _loadReport();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report status updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  Future<void> _addComment() async {
    final profile = ref.read(profileProvider).value;
    if (profile == null || _commentController.text.trim().isEmpty) return;
    
    try {
      final comment = ReportComment(
        id: '',
        reportId: widget.reportId,
        userId: profile.id,
        content: _commentController.text.trim(),
        isSolutionSuggestion: _isSolutionSuggestion,
        isAcceptedSolution: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await ref.read(reportsProvider.notifier).addComment(comment);
      _commentController.clear();
      setState(() {
        _commentsFuture = _loadComments();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  Future<void> _markCommentAsSolution(String commentId) async {
    try {
      await ref.read(reportsProvider.notifier).markCommentAsSolution(commentId);
      setState(() {
        _commentsFuture = _loadComments();
        _reportFuture = _loadReport();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked as solution')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  Future<void> _deleteReport() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Report'),
        content: const Text('Are you sure you want to delete this report?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await ref.read(reportsProvider.notifier).deleteReport(widget.reportId);
        Navigator.of(context).pop();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report deleted')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final profile = ref.read(profileProvider).value;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        actions: [
          if (profile?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteReport,
            ),
        ],
      ),
      body: FutureBuilder<Report>(
        future: _reportFuture,
        builder: (context, reportSnapshot) {
          if (reportSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (reportSnapshot.hasError) {
            return Center(
              child: Text('Error: ${reportSnapshot.error}'),
            );
          }
          
          final report = reportSnapshot.data!;
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                report.title,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (report.description != null)
                                Text(
                                  report.description!,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  _buildInfoChip(
                                    icon: Icons.circle,
                                    label: report.status.toUpperCase(),
                                    color: report.statusColor,
                                  ),
                                  const SizedBox(width: 8),
                                  if (report.severity != null)
                                    _buildInfoChip(
                                      icon: Icons.warning,
                                      label: report.severity!.toUpperCase(),
                                      color: report.severityColor ?? Colors.grey,
                                    ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text(report.category),
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildInfoRow(
                                icon: Icons.person,
                                label: 'Reported by',
                                value: report.reporterProfile?.fullName ?? 'Unknown',
                              ),
                              if (report.assigneeProfile != null)
                                _buildInfoRow(
                                  icon: Icons.assignment_ind,
                                  label: 'Assigned to',
                                  value: report.assigneeProfile!.fullName,
                                ),
                              if (report.createdAt != null)
                                _buildInfoRow(
                                  icon: Icons.calendar_today,
                                  label: 'Created',
                                  value: '${report.createdAt.day}/${report.createdAt.month}/${report.createdAt.year}',
                                ),
                              if (report.resolvedAt != null)
                                _buildInfoRow(
                                  icon: Icons.check_circle,
                                  label: 'Resolved',
                                  value: '${report.resolvedAt!.day}/${report.resolvedAt!.month}/${report.resolvedAt!.year}',
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (profile?.isAdmin == true)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Update Status',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: AppConstants.reportStatuses.map((status) {
                                    return FilterChip(
                                      label: Text(status.toUpperCase()),
                                      selected: report.status == status,
                                      onSelected: (selected) {
                                        if (selected) {
                                          _updateReportStatus(report, status);
                                        }
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      Text(
                        'Comments',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FutureBuilder<List<ReportComment>>(
                        future: _commentsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          
                          if (snapshot.hasError) {
                            return Text('Error: ${snapshot.error}');
                          }
                          
                          final comments = snapshot.data!;
                          if (comments.isEmpty) {
                            return const Center(
                              child: Text('No comments yet'),
                            );
                          }
                          
                          return Column(
                            children: comments.map((comment) {
                              return _buildCommentCard(comment, report);
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Column(
                  children: [
                    if (profile?.isAdmin != true)
                      CheckboxListTile(
                        title: const Text('This is a solution suggestion'),
                        value: _isSolutionSuggestion,
                        onChanged: (value) {
                          setState(() {
                            _isSolutionSuggestion = value ?? false;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            decoration: const InputDecoration(
                              hintText: 'Add a comment...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            maxLines: 3,
                            minLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _addComment,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      backgroundColor: color.withOpacity(0.1),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCommentCard(ReportComment comment, Report report) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: comment.isAcceptedSolution ? Colors.green.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    comment.userProfile?.fullName.substring(0, 1).toUpperCase() ?? '?',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.userProfile?.fullName ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${comment.createdAt.day}/${comment.createdAt.month}/${comment.createdAt.year} ${comment.createdAt.hour}:${comment.createdAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (comment.isSolutionSuggestion)
                  Chip(
                    label: const Text('Solution'),
                    backgroundColor: Colors.blue.shade50,
                    labelStyle: const TextStyle(
                      color: Colors.blue,
                      fontSize: 10,
                    ),
                  ),
                if (comment.isAcceptedSolution)
                  Chip(
                    label: const Text('Accepted'),
                    backgroundColor: Colors.green.shade50,
                    labelStyle: const TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(comment.content),
            if (comment.isSolutionSuggestion && !comment.isAcceptedSolution)
              const SizedBox(height: 8),
            if (comment.isSolutionSuggestion && !comment.isAcceptedSolution)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => _markCommentAsSolution(comment.id),
                  child: const Text('Mark as Solution'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}