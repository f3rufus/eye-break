import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Показывает уведомление через нативный channel
/// (Android — NotificationManager, Windows — Toast)
class NotificationService {
  static const _channel = MethodChannel('com.example.eye_break/service');

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _channel.invokeMethod('showNotification', {
        'title': title,
        'body': body,
      });
    } on PlatformException catch (e) {
      debugPrint('showNotification error: ${e.message}');
    }
  }
}
