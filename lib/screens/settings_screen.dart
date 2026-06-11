import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../app.dart'; // themeNotifier, localeNotifier
import '../services/startup_service.dart';
import '../services/autostart_service.dart';

class SettingsScreen extends StatefulWidget {
  final bool timerActive;
  const SettingsScreen({super.key, this.timerActive = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Android
  int _screenOffResetSec = 60;
  bool _autostartEnabled = false;

  // Windows
  int _freezeSec = 30;
  int _resetSec = 180;
  bool _startupEnabled = false;

  final _startupService = StartupService();
  final _autostartService = AutostartService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
    if (Platform.isWindows) _loadStartupState();
    if (Platform.isAndroid) _loadAutostartState();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    const settingsVersion = 2;
    if ((prefs.getInt('settings_version') ?? 0) < settingsVersion) {
      await prefs.remove('freeze_sec');
      await prefs.remove('reset_sec');
      await prefs.setInt('settings_version', settingsVersion);
    }

    setState(() {
      _screenOffResetSec =
          (prefs.getInt('screen_off_reset_sec') ?? 60).clamp(20, 60);
      _freezeSec = (prefs.getInt('freeze_sec') ?? 30).clamp(10, 60);
      _resetSec = (prefs.getInt('reset_sec') ?? 180).clamp(60, 300);
    });
  }

  Future<void> _loadStartupState() async {
    final enabled = await _startupService.isStartupEnabled();
    setState(() => _startupEnabled = enabled);
  }

  Future<void> _loadAutostartState() async {
    final enabled = await _autostartService.isAutostartEnabled();
    setState(() => _autostartEnabled = enabled);
  }

  Future<void> _saveAndroid() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('screen_off_reset_sec', _screenOffResetSec);
  }

  Future<void> _saveWindows() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('freeze_sec', _freezeSec);
    await prefs.setInt('reset_sec', _resetSec);
  }

  Future<void> _toggleStartup(bool value) async {
    await _startupService.setStartupEnabled(value);
    setState(() => _startupEnabled = value);
  }

  Future<void> _toggleAutostart(bool value) async {
    await _autostartService.setAutostartEnabled(value);
    setState(() => _autostartEnabled = value);
  }

  void _showHowItWorksPopup() {
    final l = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            Platform.isAndroid ? l.popupAndroidTitle : l.popupWindowsTitle),
        content: SingleChildScrollView(
          child: Text(
            Platform.isAndroid ? l.popupAndroidBody : l.popupWindowsBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.popupClose),
          ),
        ],
      ),
    );
  }

  // Новый поп-ап для подсказки об автозапуске на Android
  void _showAutostartHintPopup() {
    final l = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(l.settingsAutostart)),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            l.settingsAutostartHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.popupClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        children: [
          // Чистый заголовок без кнопки "How does this work"
          Text(
            l.settingsTitle,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          if (Platform.isAndroid)
            ..._buildAndroidSettings(l, colors, textTheme, widget.timerActive),
          if (Platform.isWindows)
            ..._buildWindowsSettings(l, colors, textTheme, widget.timerActive),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Android настройки
  // ---------------------------------------------------------------------------

  List<Widget> _buildAndroidSettings(AppLocalizations l, ColorScheme colors,
      TextTheme textTheme, bool locked) {
    return [
      _ThemeSelector(l: l),
      const SizedBox(height: 16),
      _LanguageSelector(l: l),
      const SizedBox(height: 16),
      // Блок 1: Слайдер + Иконка справки
      _SectionCard(
        children: [
          _SliderTile(
            title: l.settingsScreenOffReset,
            subtitle: l.settingsScreenOffResetDesc,
            value: _screenOffResetSec.toDouble(),
            min: 20,
            max: 60,
            divisions: 8,
            label: l.settingsScreenOffResetValue(_screenOffResetSec),
            // Передаем функцию вызова поп-апа прямо в слайдер
            onHelpPressed: _showHowItWorksPopup,
            onChanged: locked
                ? null
                : (v) {
                    setState(() => _screenOffResetSec = (v / 5).round() * 5);
                    _saveAndroid();
                  },
          ),
        ],
      ),
      const SizedBox(height: 16),
      // Блок 2: Автозапуск
      _SectionCard(
        children: [
          SwitchListTile(
            title: Text(l.settingsAutostart),
            subtitle: Text(l.settingsAutostartDesc),
            value: _autostartEnabled,
            onChanged: _toggleAutostart,
          ),
        ],
      ),
      const SizedBox(height: 12),
      // Вместо огромного текста — компактная кнопка-ссылка
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _showAutostartHintPopup,
          icon: const Icon(Icons.info_outline, size: 18),
          label: Text(
            l.settingsAboutAutostart, // Используем строку "How does this work?" или аналог
            style: textTheme.bodyMedium?.copyWith(
              color: colors.primary,
              decoration: TextDecoration.underline, // Делаем вид ссылки
            ),
          ),
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Windows настройки
  // ---------------------------------------------------------------------------

  List<Widget> _buildWindowsSettings(AppLocalizations l, ColorScheme colors,
      TextTheme textTheme, bool locked) {
    return [
      _ThemeSelector(l: l),
      const SizedBox(height: 16),
      _LanguageSelector(l: l),
      const SizedBox(height: 16),
      // Разделили Windows-настройки по логическим карточкам
      _SectionCard(
        children: [
          _SliderTile(
            title: l.settingsFreezeTimer,
            subtitle: l.settingsFreezeTimerDesc,
            value: _freezeSec.toDouble(),
            min: 10,
            max: 60,
            divisions: 10,
            label: l.settingsFreezeValue(_freezeSec),
            onHelpPressed: _showHowItWorksPopup, // Здесь тоже полезна справка
            onChanged: locked
                ? null
                : (v) {
                    setState(() => _freezeSec = (v / 5).round() * 5);
                    _saveWindows();
                  },
          ),
        ],
      ),
      const SizedBox(height: 16),
      _SectionCard(
        children: [
          _SliderTile(
            title: l.settingsResetTimer,
            subtitle: l.settingsResetTimerDesc,
            value: _resetSec.toDouble(),
            min: 60,
            max: 300,
            divisions: 24,
            label: l.settingsResetValue(_resetSec),
            onChanged: locked
                ? null
                : (v) {
                    setState(() => _resetSec = (v / 10).round() * 10);
                    _saveWindows();
                  },
          ),
        ],
      ),
      const SizedBox(height: 16),
      _SectionCard(
        children: [
          SwitchListTile(
            title: Text(l.settingsStartup),
            subtitle: Text(l.settingsStartupDesc),
            value: _startupEnabled,
            onChanged: locked ? null : _toggleStartup,
          ),
        ],
      ),
      const SizedBox(height: 16),
      _SectionCard(
        children: [
          SwitchListTile(
            title: Text(l.settingsScreenshot),
            subtitle: Text(l.settingsScreenshotDesc),
            value: false,
            onChanged: null,
          ),
        ],
      ),
    ];
  }
}

// -----------------------------------------------------------------------------
// Вспомогательные виджеты
// -----------------------------------------------------------------------------

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String label;
  final VoidCallback? onHelpPressed;
  final ValueChanged<double>? onChanged;

  const _SliderTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
    this.onHelpPressed,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Основной Row, разделяющий текстовую часть (слева) и цифры (справа)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Складываем заголовок и иконку справки вместе
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize:
                          MainAxisSize.min, // Чтобы иконка не улетала вправо
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (onHelpPressed != null) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: onHelpPressed,
                            behavior: HitTestBehavior.opaque,
                            child: Icon(
                              Icons.help_outline,
                              size: 16,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Значение таймера (например, "60 сек"), выровненное по правому краю
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Переключатель темы
// -----------------------------------------------------------------------------
class _ThemeSelector extends StatelessWidget {
  final AppLocalizations l;
  const _ThemeSelector({required this.l});

  Future<void> _setTheme(ThemeMode mode) async {
    themeNotifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'theme_mode',
        switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.settingsTheme,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, mode, _) {
              return SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto, size: 18),
                    label: Text(l.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode, size: 18),
                    label: Text(l.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode, size: 18),
                    label: Text(l.themeDark),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (s) => _setTheme(s.first),
              );
            },
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Селектор языка
// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// Селектор языка (Выпадающий список)
// -----------------------------------------------------------------------------
class _LanguageSelector extends StatelessWidget {
  final AppLocalizations l;
  const _LanguageSelector({required this.l});

  Future<void> _setLocale(String? languageCode) async {
    if (languageCode == 'system') {
      localeNotifier.value = null;
    } else {
      localeNotifier.value = Locale(languageCode!);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', languageCode ?? 'system');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(
          16, 16, 16, 16), // Чуть увеличили отступы для баланса
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.settingsLanguage,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<Locale?>(
            valueListenable: localeNotifier,
            builder: (context, locale, _) {
              // Определяем текущее выбранное значение для Dropdown
              final currentLanguageCode = locale?.languageCode ?? 'system';

              return DropdownButtonFormField<String>(
                value: currentLanguageCode,
                // Стилизуем внешний вид самого поля
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                // Кастомизируем иконку стрелочки справа
                icon: Icon(Icons.arrow_drop_down, color: colors.primary),
                dropdownColor: Theme.of(context)
                    .colorScheme
                    .surface, // Цвет выпадающего меню
                borderRadius: BorderRadius.circular(12),
                style: textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                // Список элементов. Сюда в будущем можно дописывать сколько угодно языков!
                items: [
                  DropdownMenuItem(
                    value: 'system',
                    child: Row(
                      children: [
                        const Icon(Icons.language, size: 18),
                        const SizedBox(width: 8),
                        Text(l.langSystem),
                      ],
                    ),
                  ),
                  const DropdownMenuItem(
                    value: 'en',
                    child: Text('English'),
                  ),
                  const DropdownMenuItem(
                    value: 'ru',
                    child: Text('Русский'),
                  ),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    _setLocale(newValue);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
