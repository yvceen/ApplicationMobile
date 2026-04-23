import 'package:mobile/services/notification_service.dart';
import 'package:permission_handler/permission_handler.dart';

class AppPermissionService {
  const AppPermissionService._();

  static Future<bool> requestNotifications() async {
    return NotificationService.instance.requestPermission();
  }

  static Future<PermissionStatus> notificationStatus() async {
    return Permission.notification.status;
  }

  static Future<PermissionStatus> cameraStatus() async {
    return Permission.camera.status;
  }

  static Future<PermissionStatus> requestCamera() async {
    return Permission.camera.request();
  }

  static bool isGranted(PermissionStatus? status) {
    if (status == null) {
      return false;
    }

    return status == PermissionStatus.granted ||
        status == PermissionStatus.limited ||
        status == PermissionStatus.provisional;
  }

  static bool isPermanentlyDenied(PermissionStatus? status) {
    if (status == null) {
      return false;
    }

    return status == PermissionStatus.permanentlyDenied;
  }

  static Future<bool> openSettings() async {
    return openAppSettings();
  }
}
