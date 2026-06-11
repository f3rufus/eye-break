import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'break_timer.dart';

class TimerService {
  // Один channel для команд — используется на обеих платформах
  static const _channel = MethodChannel('com.example.eye_break/service');

  // Event channel — только для Windows (Android сервис автономен)
  static const _eventChannel = MethodChannel('com.example.eye_break/events');

  static const _keyEnabled  = 'enabled';
  static const _keyInterval = 'interval_minutes';

  // Dart-таймер используется только на Windows
  // На Android вся логика в Kotlin-сервисе
  BreakTimer? _breakTimer;
  bool _running = false;
  int _sessionId = 0;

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
    required Future<void> Function(String title, String body) showNotification,
  }) async {
    await stopService();
    _running = true;

    final prefs = await SharedPreferences.getInstance();
    final screenOffResetSec = prefs.getInt('screen_off_reset_sec') ?? 60;
    final freezeSec = prefs.getInt('freeze_sec') ?? 30;
    final resetSec  = prefs.getInt('reset_sec')  ?? 180;

    // Запускаем нативный сервис на обеих платформах
    try {
      await _channel.invokeMethod('startService', {
        'intervalMinutes':   intervalMinutes,
        'notificationTitle': notificationTitle,
        'notificationBodies': notificationBodies,
        'screenOffResetSec': screenOffResetSec,
      });
    } on PlatformException catch (e) {
      debugPrint('startService error: ${e.message}');
    }

    if (Platform.isWindows) {
      // На Windows запускаем Dart-таймер — он получает события от C++ плагина
      _eventChannel.setMethodCallHandler((call) async {
        switch (call.method) {
          case 'reportActivity': _breakTimer?.reportActivity();
          case 'reportIdle':     _breakTimer?.reportIdle();
          case 'forceReset':     _breakTimer?.forceReset();
        }
      });

      _sessionId++;
      final currentSession = _sessionId;

      _breakTimer = BreakTimer(
        intervalMs: intervalMinutes * 60 * 1000,
        freezeThresholdMs: freezeSec * 1000,
        resetThresholdMs: resetSec * 1000,
        onBreakNeeded: () {
          if (currentSession != _sessionId) return;
          final bodies = List<String>.from(notificationBodies)..shuffle();
          final body = bodies.isNotEmpty ? bodies.first : '';
          showNotification(notificationTitle, body);
        },
      );
      _breakTimer!.start();
    }
    // На Android — всё делает Kotlin-сервис, Dart ничего не делает
  }

  Future<void> stopService() async {
    // Останавливаем Dart-таймер (только Windows)
    _breakTimer?.stop();
    _breakTimer = null;

    if (Platform.isWindows) {
      _eventChannel.setMethodCallHandler(null);
    }

    _running = false;

    try {
      await _channel.invokeMethod('stopService');
    } on PlatformException catch (e) {
      debugPrint('stopService error: ${e.message}');
    }

    await Future.delayed(const Duration(milliseconds: 100));
  }

  bool get isRunning => _running;

  Future<bool> isServiceRunning() async {
    try {
      // Спрашиваем нативную часть — она знает точно
      return await _channel.invokeMethod('isServiceRunning') as bool;
    } on PlatformException {
      return _running;
    }
  }
}
