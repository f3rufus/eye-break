import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';

// Глобальный notifier темы
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

// Глобальный notifier языка (null = системный)
final localeNotifier = ValueNotifier<Locale?>(null);

Future<void> loadSavedTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('theme_mode') ?? 'system';
  themeNotifier.value = switch (saved) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

Future<void> loadSavedLocale() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('app_locale') ?? 'system';
  localeNotifier.value = switch (saved) {
    'en' => const Locale('en'),
    'ru' => const Locale('ru'),
    _ => null, // системный
  };
}

class EyeBreakApp extends StatelessWidget {
  const EyeBreakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, _) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: localeNotifier,
          builder: (context, locale, _) {
            return MaterialApp(
              title: 'Eye Break',
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              // null = использовать системный язык
              locale: locale,
              theme: _buildTheme(Brightness.light),
              darkTheme: _buildTheme(Brightness.dark),
              themeMode: themeMode,
              home: const HomeScreen(),
            );
          },
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2D6A4F),
        brightness: brightness,
      ),
      useMaterial3: true,
    );
  }
}
