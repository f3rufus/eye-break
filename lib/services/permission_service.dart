import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Запрашивает разрешение на уведомления (Android 13+).
  /// Возвращает true если разрешение получено или не требуется.
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) return false;
    final result = await Permission.notification.request();
    return result.isGranted;
  }

  Future<bool> hasNotificationPermission() async {
    return await Permission.notification.isGranted;
  }
}
