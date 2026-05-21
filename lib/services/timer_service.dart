import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TimerService {
  static const _channel = MethodChannel('com.example.eye_break/service');

  static const _keyEnabled = 'enabled';
  static const _keyInterval = 'interval_minutes';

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

  /// [notificationTitle] и [notificationBodies] — локализованные строки,
  /// передаются из UI чтобы сервис не зависел от локали Android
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
      // ignore: avoid_print
      print('startService error: ${e.message}');
    }
  }

  Future<void> stopService() async {
    try {
      await _channel.invokeMethod('stopService');
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print('stopService error: ${e.message}');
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
