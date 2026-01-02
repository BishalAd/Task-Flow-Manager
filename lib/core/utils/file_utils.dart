import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';

class FileUtils {
  static Future<String> getExternalStoragePath() async {
    final directory = await getExternalStorageDirectory();
    return directory?.path ?? (await getApplicationDocumentsDirectory()).path;
  }
  
  static Future<File> writeCsvFile(List<List<dynamic>> rows, String fileName) async {
    final csv = const ListToCsvConverter().convert(rows);
    final path = await getExternalStoragePath();
    final file = File('$path/$fileName.csv');
    await file.writeAsString(csv);
    return file;
  }
  
  static Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}