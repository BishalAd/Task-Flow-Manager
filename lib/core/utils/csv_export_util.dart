import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';

class CsvExportUtil {
  static Future<File> generateCsvFile({
    required List<List<dynamic>> data,
    required String fileName,
  }) async {
    final csv = const ListToCsvConverter().convert(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName.csv');
    await file.writeAsString(csv);
    return file;
  }

  static Future<void> exportAndOpenCsv({
    required List<List<dynamic>> data,
    required String fileName,
    required BuildContext context,
  }) async {
    try {
      final file = await generateCsvFile(data: data, fileName: fileName);
      await OpenFile.open(file.path);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File exported: ${file.path}'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => OpenFile.open(file.path),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  static List<List<dynamic>> prepareTaskData(List<Map<String, dynamic>> tasks) {
    final data = <List<dynamic>>[
      ['Task ID', 'Title', 'Description', 'Priority', 'Status', 'Assigned Date', 
       'Due Date', 'Assigned To', 'Created By', 'Estimated Hours', 'Actual Hours', 
       'Completed At', 'Created At', 'Updated At'],
    ];

    for (final task in tasks) {
      data.add([
        task['id'],
        task['title'],
        task['description'] ?? '',
        task['priority'],
        task['status'],
        task['assigned_date'],
        task['due_date'],
        task['assigned_to_name'] ?? '',
        task['created_by_name'] ?? '',
        task['estimated_hours'] ?? '',
        task['actual_hours'] ?? '',
        task['completed_at'] ?? '',
        task['created_at'],
        task['updated_at'],
      ]);
    }

    return data;
  }

  static List<List<dynamic>> prepareAttendanceData(List<Map<String, dynamic>> attendance) {
    final data = <List<dynamic>>[
      ['Attendance ID', 'Employee', 'Date', 'Status', 'Check-in Time', 
       'Check-out Time', 'Late Mark', 'Overtime', 'Notes', 'Created At', 'Updated At'],
    ];

    for (final record in attendance) {
      data.add([
        record['id'],
        record['employee_name'] ?? '',
        record['date'],
        record['status'],
        record['check_in_time'] ?? '',
        record['check_out_time'] ?? '',
        record['late_mark'] ? 'Yes' : 'No',
        record['is_overtime'] ? 'Yes' : 'No',
        record['notes'] ?? '',
        record['created_at'],
        record['updated_at'],
      ]);
    }

    return data;
  }

  static List<List<dynamic>> prepareEmployeeData(List<Map<String, dynamic>> employees) {
    final data = <List<dynamic>>[
      ['Employee ID', 'Full Name', 'Email', 'Role', 'Department', 'Position', 
       'Phone', 'Status', 'Created At', 'Updated At'],
    ];

    for (final employee in employees) {
      data.add([
        employee['id'],
        employee['full_name'],
        employee['email'],
        employee['role'],
        employee['department'] ?? '',
        employee['position'] ?? '',
        employee['phone'] ?? '',
        employee['is_active'] ? 'Active' : 'Inactive',
        employee['created_at'],
        employee['updated_at'],
      ]);
    }

    return data;
  }
}