import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Управляет настройкой автозапуска.
/// На Android сохраняет флаг в SharedPreferences — его читает BootReceiver.
/// На Windows использует реестр через StartupService.
class AutostartService {
  static const _key = 'autostart';

  Future<bool> isAutostartEnabled() async {
    if (Platform.isAndroid) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    }
    return false;
  }

  Future<void> setAutostartEnabled(bool enabled) async {
    if (Platform.isAndroid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, enabled);
      debugPrint('[AutostartService] autostart=$enabled');
    }
  }
}
