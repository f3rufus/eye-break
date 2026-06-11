import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TimerService {
  static const _channel = MethodChannel('com.example.eye_break/service');

  static const _keyEnabled = 'enabled';
  static const _keyInterval = 'interval_minutes';

  // Windows и Android используют одинаковый channel —
  // разница только в нативной реализации на каждой платформе

  Future<void> saveSettings({
    required bool enabled,
    required int intervalMinutes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, enabled);
    await prefs.setInt(_keyInterval, intervalMinutes);
  }

  Future<({bool enabled, int intervalMinutes})> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      enabled: prefs.getBool(_keyEnabled) ?? false,
      intervalMinutes: prefs.getInt(_keyInterval) ?? 20,
    );
  }

  Future<void> startService(
    int intervalMinutes, {
    required String notificationTitle,
    required List<String> notificationBodies,
  }) async {
    try {
      await _channel.invokeMethod('startService', {
        'intervalMinutes': intervalMinutes,
        'notificationTitle': notificationTitle,
        'notificationBodies': notificationBodies,
      });
    } on PlatformException catch (e) {
      debugPrint('startService error: ${e.message}');
    }
  }

  Future<void> stopService() async {
    try {
      await _channel.invokeMethod('stopService');
    } on PlatformException catch (e) {
      debugPrint('stopService error: ${e.message}');
    }
  }

  Future<bool> isServiceRunning() async {
    try {
      return await _channel.invokeMethod('isServiceRunning') as bool;
    } on PlatformException {
      return false;
    }
  }
}
