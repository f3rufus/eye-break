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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Protection active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Protection off'**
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

  /// No description provided for @intervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String intervalMinutes(int minutes);

  /// No description provided for @intervalHour.
  ///
  /// In en, this message translates to:
  /// **'1 hr'**
  String get intervalHour;

  /// No description provided for @hintText.
  ///
  /// In en, this message translates to:
  /// **'Every 20 minutes, look at something ~20 feet away for 20 seconds. This relieves eye strain.'**
  String get hintText;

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

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;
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
