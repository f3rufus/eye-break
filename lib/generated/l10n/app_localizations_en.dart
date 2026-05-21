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
  String get statusActive => 'Protection active';

  @override
  String get statusInactive => 'Protection off';

  @override
  String statusDescActive(int minutes) {
    return 'Reminder every $minutes min';
  }

  @override
  String get statusDescInactive => 'Tap to enable';

  @override
  String get intervalLabel => 'Reminder interval';

  @override
  String intervalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get intervalHour => '1 hr';

  @override
  String get hintText =>
      'Every 20 minutes, look at something ~20 feet away for 20 seconds. This relieves eye strain.';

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
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLabel => 'Theme';
}
