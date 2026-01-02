import 'package:flutter/material.dart';
import '../../domain/models/report.dart';

class ReportTile extends StatelessWidget {
  final Report report;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showReporter;
  final bool showAssignee;
  final bool showSeverity;

  const ReportTile({
    super.key,
    required this.report,
    this.onTap,
    this.onLongPress,
    this.showReporter = true,
    this.showAssignee = true,
    this.showSeverity = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      report.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: report.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: report.statusColor),
                    ),
                    child: Text(
                      report.status.toUpperCase(),
                      style: TextStyle(
                        color: report.statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (report.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  report.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Chip(
                    label: Text(report.category),
                    backgroundColor: Colors.grey.shade100,
                    labelStyle: const TextStyle(fontSize: 12),
                  ),
                  if (showSeverity && report.severity != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: report.severityColor?.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: report.severityColor ?? Colors.grey,
                        ),
                      ),
                      child: Text(
                        report.severity!.toUpperCase(),
                        style: TextStyle(
                          color: report.severityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (showReporter && report.reporterProfile != null)
                    Row(
                      children: [
                        const Icon(Icons.person_outline,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          report.reporterProfile!.fullName,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  if (showAssignee && report.assigneeProfile != null) ...[
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        const Icon(Icons.assignment_ind,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          report.assigneeProfile!.fullName,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${report.createdAt.day}/${report.createdAt.month}/${report.createdAt.year}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}