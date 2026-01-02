import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class SupabaseStorageUtil {
  static final SupabaseClient _client = Supabase.instance.client;

  static Future<String> uploadFile({
    required String bucket,
    required String path,
    required File file,
  }) async {
    try {
      await _client.storage.from(bucket).upload(path, file);
      final url = _client.storage.from(bucket).getPublicUrl(path);
      return url;
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  static Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await _client.storage.from(bucket).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  static Future<List<String>> listFiles({
    required String bucket,
    required String folder,
  }) async {
    try {
      final response = await _client.storage.from(bucket).list(path: folder);
      return response.map((item) => item.name).toList();
    } catch (e) {
      throw Exception('Failed to list files: $e');
    }
  }
}