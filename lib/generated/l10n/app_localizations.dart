import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Eye Break'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'20-20-20 rule for eye health'**
  String get appSubtitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Reminders active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get statusInactive;

  /// No description provided for @statusDescActive.
  ///
  /// In en, this message translates to:
  /// **'Reminder every {minutes} min'**
  String statusDescActive(int minutes);

  /// No description provided for @statusDescInactive.
  ///
  /// In en, this message translates to:
  /// **'Tap to enable'**
  String get statusDescInactive;

  /// No description provided for @intervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder interval'**
  String get intervalLabel;

  /// No description provided for @intervalValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String intervalValue(int minutes);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get settingsLanguage;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get langSystem;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get langRussian;

  /// No description provided for @settingsAboutAutostart.
  ///
  /// In en, this message translates to:
  /// **'How does this work?'**
  String get settingsAboutAutostart;

  /// No description provided for @settingsScreenOffReset.
  ///
  /// In en, this message translates to:
  /// **'Reset timer after screen off'**
  String get settingsScreenOffReset;

  /// No description provided for @settingsScreenOffResetDesc.
  ///
  /// In en, this message translates to:
  /// **'If the screen is off longer than this, the timer resets'**
  String get settingsScreenOffResetDesc;

  /// No description provided for @settingsScreenOffResetValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String settingsScreenOffResetValue(int seconds);

  /// No description provided for @settingsFreezeTimer.
  ///
  /// In en, this message translates to:
  /// **'Freeze timer after idle'**
  String get settingsFreezeTimer;

  /// No description provided for @settingsFreezeTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Stop counting if no activity for this long'**
  String get settingsFreezeTimerDesc;

  /// No description provided for @settingsFreezeValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String settingsFreezeValue(int seconds);

  /// No description provided for @settingsResetTimer.
  ///
  /// In en, this message translates to:
  /// **'Reset timer after idle'**
  String get settingsResetTimer;

  /// No description provided for @settingsResetTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Reset the timer if idle for this long'**
  String get settingsResetTimerDesc;

  /// No description provided for @settingsResetValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String settingsResetValue(int seconds);

  /// No description provided for @settingsStartup.
  ///
  /// In en, this message translates to:
  /// **'Launch at Windows startup'**
  String get settingsStartup;

  /// No description provided for @settingsStartupDesc.
  ///
  /// In en, this message translates to:
  /// **'Eye Break will start automatically when you log in'**
  String get settingsStartupDesc;

  /// No description provided for @settingsScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screen change detection (coming soon)'**
  String get settingsScreenshot;

  /// No description provided for @settingsScreenshotDesc.
  ///
  /// In en, this message translates to:
  /// **'Detect activity by comparing screenshots — catches video players not registered in system media'**
  String get settingsScreenshotDesc;

  /// No description provided for @popupAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'How the timer works'**
  String get popupAndroidTitle;

  /// No description provided for @popupAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'The timer runs while your screen is on and unlocked.\n\nIf your screen turns off briefly (less than the time you set here), the timer continues where it left off — a short interruption won\'t reset your progress.\n\nIf the screen stays off longer, the timer resets. You\'ve taken a real break!'**
  String get popupAndroidBody;

  /// No description provided for @popupWindowsTitle.
  ///
  /// In en, this message translates to:
  /// **'How the timers work'**
  String get popupWindowsTitle;

  /// No description provided for @popupWindowsBody.
  ///
  /// In en, this message translates to:
  /// **'Eye Break uses three internal timers:\n\n⏱ Main timer — counts your active screen time and fires a reminder when the interval is reached.\n\n❄️ Freeze timer — if you stop moving the mouse or typing, the main timer pauses after this threshold. This prevents false reminders when you\'ve stepped away or are reading a long static page.\nIncrease this value if you often read long texts without touching the mouse. Decrease it if you frequently glance away from the screen — the timer will then be more accurate.\n\n🔄 Reset timer — if the pause lasts even longer, the main timer resets to zero. You\'ve taken a real break, so the count starts fresh when you return.\nIncrease this value if you want only long breaks to reset the timer. Decrease it if reminders feel too frequent despite you regularly stepping away.\n\nThese settings let you tune Eye Break to your habits. Regular breaks matter — but so does not getting annoyed by reminders that feel unfair.'**
  String get popupWindowsBody;

  /// No description provided for @popupClose.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get popupClose;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Eye Break'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Staring at a screen for extended periods forces your eye muscles to hold a fixed focus — like holding your arm in one position for hours. Over time, this causes eye strain, headaches, blurred vision, and in the long term may contribute to myopia progression.\n\nThe American Academy of Ophthalmology recommends the 20-20-20 rule: every 20 minutes, look at something about 20 feet (6 metres) away for at least 20 seconds. This gives your eye muscles a chance to relax.\n\nEye Break reminds you to do exactly that — and only counts time while you\'re actually in front of the screen.'**
  String get aboutBody;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code on GitHub'**
  String get aboutSourceCode;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 f3rufus — MIT License'**
  String get aboutCopyright;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest your eyes 👁️'**
  String get notificationTitle;

  /// No description provided for @notificationBody0.
  ///
  /// In en, this message translates to:
  /// **'Look at something 20 feet away for 20 seconds. Your eyes will thank you.'**
  String get notificationBody0;

  /// No description provided for @notificationBody1.
  ///
  /// In en, this message translates to:
  /// **'Time for a 20-second eye break! Find a distant object (~20 ft) and focus on it.'**
  String get notificationBody1;

  /// No description provided for @notificationBody2.
  ///
  /// In en, this message translates to:
  /// **'20-20-20 reminder: look 20 feet away for 20 seconds to relax your eye muscles.'**
  String get notificationBody2;

  /// No description provided for @notificationBody3.
  ///
  /// In en, this message translates to:
  /// **'Give your eyes a rest — pick any object 20 feet away and stare at it for 20 seconds.'**
  String get notificationBody3;

  /// No description provided for @notificationBody4.
  ///
  /// In en, this message translates to:
  /// **'Eye break time! Gaze into the distance (~20 ft) for just 20 seconds.'**
  String get notificationBody4;

  /// No description provided for @notificationBody5.
  ///
  /// In en, this message translates to:
  /// **'Your eyes have been working hard. Look at something far away (~20 ft) for 20 seconds.'**
  String get notificationBody5;

  /// No description provided for @serviceNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Eye Break is active'**
  String get serviceNotificationTitle;

  /// No description provided for @serviceNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminder in {minutes} min'**
  String serviceNotificationDesc(int minutes);

  /// No description provided for @permissionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get permissionDialogTitle;

  /// No description provided for @permissionDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Eye Break needs permission to show notifications. Please open settings and enable notifications for Eye Break.'**
  String get permissionDialogBody;

  /// No description provided for @permissionDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get permissionDialogCancel;

  /// No description provided for @permissionDialogSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionDialogSettings;

  /// No description provided for @settingsAutostart.
  ///
  /// In en, this message translates to:
  /// **'Launch on device startup'**
  String get settingsAutostart;

  /// No description provided for @settingsAutostartDesc.
  ///
  /// In en, this message translates to:
  /// **'Eye Break will start automatically after reboot'**
  String get settingsAutostartDesc;

  /// No description provided for @settingsAutostartHint.
  ///
  /// In en, this message translates to:
  /// **'Note: some manufacturers (Samsung, Xiaomi, etc.) may prevent background apps from auto-starting. If reminders stop after reboot, check your battery optimization settings.'**
  String get settingsAutostartHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
