// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Eye Break';

  @override
  String get appSubtitle => '20-20-20 rule for eye health';

  @override
  String get navHome => 'Home';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAbout => 'About';

  @override
  String get statusActive => 'Reminders active';

  @override
  String get statusInactive => 'Reminders off';

  @override
  String statusDescActive(int minutes) {
    return 'Reminder every $minutes min';
  }

  @override
  String get statusDescInactive => 'Tap to enable';

  @override
  String get intervalLabel => 'Reminder interval';

  @override
  String intervalValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Interface language';

  @override
  String get langSystem => 'System';

  @override
  String get langEnglish => 'English';

  @override
  String get langRussian => 'Русский';

  @override
  String get settingsAboutAutostart => 'How does this work?';

  @override
  String get settingsScreenOffReset => 'Reset timer after screen off';

  @override
  String get settingsScreenOffResetDesc =>
      'If the screen is off longer than this, the timer resets';

  @override
  String settingsScreenOffResetValue(int seconds) {
    return '$seconds sec';
  }

  @override
  String get settingsFreezeTimer => 'Freeze timer after idle';

  @override
  String get settingsFreezeTimerDesc =>
      'Stop counting if no activity for this long';

  @override
  String settingsFreezeValue(int seconds) {
    return '$seconds sec';
  }

  @override
  String get settingsResetTimer => 'Reset timer after idle';

  @override
  String get settingsResetTimerDesc => 'Reset the timer if idle for this long';

  @override
  String settingsResetValue(int seconds) {
    return '$seconds sec';
  }

  @override
  String get settingsStartup => 'Launch at Windows startup';

  @override
  String get settingsStartupDesc =>
      'Eye Break will start automatically when you log in';

  @override
  String get settingsScreenshot => 'Screen change detection (coming soon)';

  @override
  String get settingsScreenshotDesc =>
      'Detect activity by comparing screenshots — catches video players not registered in system media';

  @override
  String get popupAndroidTitle => 'How the timer works';

  @override
  String get popupAndroidBody =>
      'The timer runs while your screen is on and unlocked.\n\nIf your screen turns off briefly (less than the time you set here), the timer continues where it left off — a short interruption won\'t reset your progress.\n\nIf the screen stays off longer, the timer resets. You\'ve taken a real break!';

  @override
  String get popupWindowsTitle => 'How the timers work';

  @override
  String get popupWindowsBody =>
      'Eye Break uses three internal timers:\n\n⏱ Main timer — counts your active screen time and fires a reminder when the interval is reached.\n\n❄️ Freeze timer — if you stop moving the mouse or typing, the main timer pauses after this threshold. This prevents false reminders when you\'ve stepped away or are reading a long static page.\nIncrease this value if you often read long texts without touching the mouse. Decrease it if you frequently glance away from the screen — the timer will then be more accurate.\n\n🔄 Reset timer — if the pause lasts even longer, the main timer resets to zero. You\'ve taken a real break, so the count starts fresh when you return.\nIncrease this value if you want only long breaks to reset the timer. Decrease it if reminders feel too frequent despite you regularly stepping away.\n\nThese settings let you tune Eye Break to your habits. Regular breaks matter — but so does not getting annoyed by reminders that feel unfair.';

  @override
  String get popupClose => 'Got it';

  @override
  String get aboutTitle => 'About Eye Break';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'Staring at a screen for extended periods forces your eye muscles to hold a fixed focus — like holding your arm in one position for hours. Over time, this causes eye strain, headaches, blurred vision, and in the long term may contribute to myopia progression.\n\nThe American Academy of Ophthalmology recommends the 20-20-20 rule: every 20 minutes, look at something about 20 feet (6 metres) away for at least 20 seconds. This gives your eye muscles a chance to relax.\n\nEye Break reminds you to do exactly that — and only counts time while you\'re actually in front of the screen.';

  @override
  String get aboutSourceCode => 'Source code on GitHub';

  @override
  String get aboutCopyright => '© 2026 f3rufus — MIT License';

  @override
  String get notificationTitle => 'Rest your eyes 👁️';

  @override
  String get notificationBody0 =>
      'Look at something 20 feet away for 20 seconds. Your eyes will thank you.';

  @override
  String get notificationBody1 =>
      'Time for a 20-second eye break! Find a distant object (~20 ft) and focus on it.';

  @override
  String get notificationBody2 =>
      '20-20-20 reminder: look 20 feet away for 20 seconds to relax your eye muscles.';

  @override
  String get notificationBody3 =>
      'Give your eyes a rest — pick any object 20 feet away and stare at it for 20 seconds.';

  @override
  String get notificationBody4 =>
      'Eye break time! Gaze into the distance (~20 ft) for just 20 seconds.';

  @override
  String get notificationBody5 =>
      'Your eyes have been working hard. Look at something far away (~20 ft) for 20 seconds.';

  @override
  String get serviceNotificationTitle => 'Eye Break is active';

  @override
  String serviceNotificationDesc(int minutes) {
    return 'Reminder in $minutes min';
  }

  @override
  String get permissionDialogTitle => 'Permission required';

  @override
  String get permissionDialogBody =>
      'Eye Break needs permission to show notifications. Please open settings and enable notifications for Eye Break.';

  @override
  String get permissionDialogCancel => 'Cancel';

  @override
  String get permissionDialogSettings => 'Open settings';

  @override
  String get settingsAutostart => 'Launch on device startup';

  @override
  String get settingsAutostartDesc =>
      'Eye Break will start automatically after reboot';

  @override
  String get settingsAutostartHint =>
      'Note: some manufacturers (Samsung, Xiaomi, etc.) may prevent background apps from auto-starting. If reminders stop after reboot, check your battery optimization settings.';
}
