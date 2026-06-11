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
  String get navHome => 'Главная';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navAbout => 'О приложении';

  @override
  String get statusActive => 'Режим напоминаний активен';

  @override
  String get statusInactive => 'Напоминания выключены';

  @override
  String statusDescActive(int minutes) {
    return 'Напоминание каждые $minutes мин';
  }

  @override
  String get statusDescInactive => 'Нажмите, чтобы включить';

  @override
  String get intervalLabel => 'Интервал напоминания';

  @override
  String intervalValue(int minutes) {
    return '$minutes мин';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsTheme => 'Тема оформления';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsLanguage => 'Язык интерфейса';

  @override
  String get langSystem => 'Системный';

  @override
  String get langEnglish => 'English';

  @override
  String get langRussian => 'Русский';

  @override
  String get settingsAboutAutostart => 'Как это работает?';

  @override
  String get settingsScreenOffReset => 'Сброс таймера при выключении экрана';

  @override
  String get settingsScreenOffResetDesc =>
      'Если экран не работал дольше этого времени — таймер сбрасывается';

  @override
  String settingsScreenOffResetValue(int seconds) {
    return '$seconds сек';
  }

  @override
  String get settingsFreezeTimer => 'Заморозка таймера при паузе';

  @override
  String get settingsFreezeTimerDesc =>
      'Остановить счёт, если нет активности дольше этого времени';

  @override
  String settingsFreezeValue(int seconds) {
    return '$seconds сек';
  }

  @override
  String get settingsResetTimer => 'Сброс таймера при паузе';

  @override
  String get settingsResetTimerDesc =>
      'Сбросить таймер, если нет активности дольше этого времени';

  @override
  String settingsResetValue(int seconds) {
    return '$seconds сек';
  }

  @override
  String get settingsStartup => 'Запускать при старте Windows';

  @override
  String get settingsStartupDesc =>
      'Eye Break будет запускаться автоматически при входе в систему';

  @override
  String get settingsScreenshot =>
      'Определение активности по скриншотам (скоро)';

  @override
  String get settingsScreenshotDesc =>
      'Отслеживать активность, сравнивая снимки экрана — позволяет определять видео в плеерах, не зарегистрированных в системе';

  @override
  String get popupAndroidTitle => 'Как работает таймер';

  @override
  String get popupAndroidBody =>
      'Таймер работает пока экран включён и разблокирован.\n\nЕсли экран выключился ненадолго (меньше времени, указанного здесь) — таймер продолжается с того места, где остановился. Короткое прерывание не сбросит ваш прогресс.\n\nЕсли экран не работал дольше — таймер сбрасывается. Значит, вы сделали настоящий перерыв!';

  @override
  String get popupWindowsTitle => 'Как работают таймеры';

  @override
  String get popupWindowsBody =>
      'Eye Break использует три внутренних таймера:\n\n⏱ Основной таймер — считает время активной работы и отправляет напоминание когда достигает заданного интервала.\n\n❄️ Таймер заморозки — если вы перестали двигать мышью и нажимать клавиши, основной таймер останавливается через заданное время. Это защищает от ложных напоминаний, когда вы отошли или просто читаете длинный текст.\nУвеличьте значение, если часто читаете статичные страницы без движений мыши. Уменьшите, если часто отвлекаетесь — таймер будет точнее.\n\n🔄 Таймер сброса — если пауза затянулась ещё дольше, основной таймер сбрасывается в ноль. Значит, вы сделали настоящий перерыв — отсчёт начнётся заново.\nУвеличьте значение, если хотите чтобы только долгие паузы сбрасывали таймер. Уменьшите, если получаете напоминания слишком часто несмотря на то что регулярно отвлекаетесь от монитора.\n\nЭти настройки позволяют подстроить приложение под себя. Регулярные перерывы важны — но важно и то, чтобы приложение не раздражало «несправедливыми» напоминаниями.';

  @override
  String get popupClose => 'Понятно';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutBody =>
      'Длительная работа за экраном заставляет глазные мышцы удерживать фокус на одном расстоянии — как если бы вы часами держали руку в одном положении. Со временем это приводит к усталости глаз, головным болям, размытости зрения, а в долгосрочной перспективе может способствовать развитию близорукости.\n\nАмериканская академия офтальмологии рекомендует правило 20-20-20: каждые 20 минут смотрите на предмет на расстоянии около 6 метров не менее 20 секунд. Это даёт глазным мышцам возможность расслабиться.\n\nEye Break напоминает вам делать именно это — и считает время только пока вы реально находитесь перед экраном.';

  @override
  String get aboutSourceCode => 'Исходный код на GitHub';

  @override
  String get aboutCopyright => '© 2026 f3rufus — лицензия MIT';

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
  String get settingsAutostart => 'Запускать при загрузке устройства';

  @override
  String get settingsAutostartDesc =>
      'Eye Break будет запускаться автоматически после перезагрузки';

  @override
  String get settingsAutostartHint =>
      'Примечание: некоторые производители (Samsung, Xiaomi и др.) могут блокировать автозапуск. Если напоминания перестали приходить после перезагрузки — проверьте настройки оптимизации батареи.';
}
