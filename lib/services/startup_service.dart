import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class StartupService {
  static const _channel = MethodChannel('com.example.eye_break/service');

  Future<bool> isStartupEnabled() async {
    if (!Platform.isWindows) return false;
    try {
      final result = await _channel.invokeMethod('getStartupEnabled');
      return result as bool;
    } catch (e) {
      debugPrint('getStartupEnabled error: $e');
      return false;
    }
  }

  Future<void> setStartupEnabled(bool enabled) async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod('setStartupEnabled', {'enabled': enabled});
    } catch (e) {
      debugPrint('setStartupEnabled error: $e');
    }
  }
}
