import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class ReportFilterDialog extends StatefulWidget {
  final String? initialStatus;
  final String? initialCategory;
  final String? initialSeverity;
  final List<String> categories;
  
  const ReportFilterDialog({
    super.key,
    this.initialStatus,
    this.initialCategory,
    this.initialSeverity,
    required this.categories,
  });
  
  @override
  State<ReportFilterDialog> createState() => _ReportFilterDialogState();
}

class _ReportFilterDialogState extends State<ReportFilterDialog> {
  late String? _selectedStatus;
  late String? _selectedCategory;
  late String? _selectedSeverity;
  
  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _selectedCategory = widget.initialCategory;
    _selectedSeverity = widget.initialSeverity;
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Reports'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Statuses'),
                ),
                ...AppConstants.reportStatuses.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toTitleCase()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Categories'),
                ),
                ...widget.categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.toTitleCase()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedSeverity,
              decoration: const InputDecoration(
                labelText: 'Severity',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Severities'),
                ),
                ...AppConstants.reportSeverities.map((severity) {
                  return DropdownMenuItem(
                    value: severity,
                    child: Text(severity.toTitleCase()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSeverity = value;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({
              'status': null,
              'category': null,
              'severity': null,
            });
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop({
              'status': _selectedStatus,
              'category': _selectedCategory,
              'severity': _selectedSeverity,
            });
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}