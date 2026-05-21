// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Eye Break';

  @override
  String get appSubtitle => 'Правило 20-20-20 для здоровья глаз';

  @override
  String get statusActive => 'Защита активна';

  @override
  String get statusInactive => 'Защита выключена';

  @override
  String statusDescActive(int minutes) {
    return 'Напоминание каждые $minutes мин';
  }

  @override
  String get statusDescInactive => 'Нажмите, чтобы включить';

  @override
  String get intervalLabel => 'Интервал напоминания';

  @override
  String intervalMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get intervalHour => '1 ч';

  @override
  String get hintText =>
      'Каждые 20 минут смотри на предмет в 6 метрах от тебя в течение 20 секунд. Это снимает усталость глаз.';

  @override
  String get notificationTitle => 'Дай глазам отдохнуть 👁️';

  @override
  String get notificationBody0 =>
      'Посмотри на предмет в 6 метрах от тебя и удерживай взгляд 20 секунд. Глаза скажут спасибо.';

  @override
  String get notificationBody1 =>
      'Время для паузы! Найди любой предмет примерно в 6 метрах и смотри на него 20 секунд.';

  @override
  String get notificationBody2 =>
      'Правило 20-20-20: посмотри вдаль (~6 м) на 20 секунд — это расслабляет мышцы глаз.';

  @override
  String get notificationBody3 =>
      'Дай глазам передышку — выбери предмет в 6 метрах и задержи на нём взгляд на 20 секунд.';

  @override
  String get notificationBody4 =>
      'Пора сделать перерыв для глаз! Посмотри вдаль (~6 м) всего на 20 секунд.';

  @override
  String get notificationBody5 =>
      'Глаза устали от экрана. Посмотри на что-нибудь вдали (~6 м) в течение 20 секунд.';

  @override
  String get serviceNotificationTitle => 'Eye Break активен';

  @override
  String serviceNotificationDesc(int minutes) {
    return 'Напомню через $minutes мин';
  }

  @override
  String get permissionDialogTitle => 'Нужно разрешение';

  @override
  String get permissionDialogBody =>
      'Для показа напоминаний приложению нужно разрешение на уведомления. Пожалуйста, откройте настройки и включите уведомления для Eye Break.';

  @override
  String get permissionDialogCancel => 'Отмена';

  @override
  String get permissionDialogSettings => 'Открыть настройки';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLabel => 'Тема';
}
