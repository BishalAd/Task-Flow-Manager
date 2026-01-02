import 'package:permission_handler/permission_handler.dart';

class PermissionChecker {
  static Future<bool> checkStoragePermission() async {
    final status = await Permission.storage.status;
    if (status.isDenied) {
      final result = await Permission.storage.request();
      return result.isGranted;
    }
    return status.isGranted;
  }

  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }
    return status.isGranted;
  }

  static Future<bool> checkPhotosPermission() async {
    final status = await Permission.photos.status;
    if (status.isDenied) {
      final result = await Permission.photos.request();
      return result.isGranted;
    }
    return status.isGranted;
  }

  static Future<bool> checkNotificationsPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      final result = await Permission.notification.request();
      return result.isGranted;
    }
    return status.isGranted;
  }

  static Future<Map<Permission, PermissionStatus>> requestAllPermissions() async {
    final permissions = await [
      Permission.storage,
      Permission.camera,
      Permission.photos,
      Permission.notification,
    ].request();
    
    return permissions;
  }

  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
}