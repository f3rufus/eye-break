import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app.dart';
import '../services/timer_service.dart';
import '../services/permission_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _timerService = TimerService();
  final _permissionService = PermissionService();

  bool _isEnabled = false;
  int _intervalMinutes = 20;
  bool _loading = true;

  static const _intervals = [5, 10, 15, 20, 25, 30, 45, 60];

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final settings = await _timerService.loadSettings();
    final running = await _timerService.isServiceRunning();
    setState(() {
      _isEnabled = settings.enabled && running;
      _intervalMinutes = settings.intervalMinutes;
      _loading = false;
    });
  }

  /// Собирает список всех вариантов текста уведомления из локализации
  List<String> _notificationBodies(AppLocalizations l) => [
        l.notificationBody0,
        l.notificationBody1,
        l.notificationBody2,
        l.notificationBody3,
        l.notificationBody4,
        l.notificationBody5,
      ];

  Future<void> _toggle(bool value) async {
    final l = AppLocalizations.of(context)!;
    if (value) {
      final hasPermission =
          await _permissionService.requestNotificationPermission();
      if (!hasPermission) {
        _showPermissionDialog();
        return;
      }
      await _timerService.startService(
        _intervalMinutes,
        notificationTitle: l.notificationTitle,
        notificationBodies: _notificationBodies(l),
      );
    } else {
      await _timerService.stopService();
    }
    await _timerService.saveSettings(
        enabled: value, intervalMinutes: _intervalMinutes);
    setState(() => _isEnabled = value);
  }

  Future<void> _onIntervalChanged(int? newInterval) async {
    if (newInterval == null) return;
    final l = AppLocalizations.of(context)!;
    setState(() => _intervalMinutes = newInterval);
    await _timerService.saveSettings(
        enabled: _isEnabled, intervalMinutes: newInterval);
    if (_isEnabled) {
      await _timerService.startService(
        newInterval,
        notificationTitle: l.notificationTitle,
        notificationBodies: _notificationBodies(l),
      );
    }
  }

  Future<void> _setTheme(ThemeMode mode) async {
    themeNotifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    final key = switch (mode) {
      ThemeMode.light  => 'light',
      ThemeMode.dark   => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString('theme_mode', key);
  }

  void _showPermissionDialog() {
    final l = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.permissionDialogTitle),
        content: Text(l.permissionDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.permissionDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.permissionDialogSettings),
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

    return Scaffold(
      backgroundColor: colors.surface,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.appTitle,
                                style: textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l.appSubtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _ThemeToggle(
                          current: themeNotifier.value,
                          onChanged: _setTheme,
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    _StatusCard(
                      isEnabled: _isEnabled,
                      intervalMinutes: _intervalMinutes,
                      onToggle: _toggle,
                      colors: colors,
                      textTheme: textTheme,
                      l: l,
                    ),

                    const SizedBox(height: 24),

                    _IntervalSelector(
                      selected: _intervalMinutes,
                      intervals: _intervals,
                      onChanged: _onIntervalChanged,
                      colors: colors,
                      textTheme: textTheme,
                      l: l,
                    ),

                    const Spacer(),

                    _RuleHint(colors: colors, textTheme: textTheme, l: l),
                  ],
                ),
              ),
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// Переключатель темы
// -----------------------------------------------------------------------------

class _ThemeToggle extends StatelessWidget {
  final ThemeMode current;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeToggle({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ThemeBtn(
                icon: Icons.brightness_auto,
                selected: mode == ThemeMode.system,
                onTap: () => onChanged(ThemeMode.system),
                colors: colors,
                tooltip: 'System / Системная',
              ),
              _ThemeBtn(
                icon: Icons.light_mode,
                selected: mode == ThemeMode.light,
                onTap: () => onChanged(ThemeMode.light),
                colors: colors,
                tooltip: 'Light / Светлая',
              ),
              _ThemeBtn(
                icon: Icons.dark_mode,
                selected: mode == ThemeMode.dark,
                onTap: () => onChanged(ThemeMode.dark),
                colors: colors,
                tooltip: 'Dark / Тёмная',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeBtn extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme colors;
  final String tooltip;

  const _ThemeBtn({
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.colors,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Карточка статуса
// -----------------------------------------------------------------------------

class _StatusCard extends StatelessWidget {
  final bool isEnabled;
  final int intervalMinutes;
  final ValueChanged<bool> onToggle;
  final ColorScheme colors;
  final TextTheme textTheme;
  final AppLocalizations l;

  const _StatusCard({
    required this.isEnabled,
    required this.intervalMinutes,
    required this.onToggle,
    required this.colors,
    required this.textTheme,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isEnabled ? colors.primaryContainer : colors.surfaceContainerHighest;
    final fgColor =
        isEnabled ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isEnabled ? colors.primary : colors.outlineVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEnabled ? Icons.visibility : Icons.visibility_off,
              color: isEnabled ? colors.onPrimary : colors.onSurfaceVariant,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnabled ? l.statusActive : l.statusInactive,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: fgColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEnabled
                      ? l.statusDescActive(intervalMinutes)
                      : l.statusDescInactive,
                  style: textTheme.bodySmall?.copyWith(color: fgColor),
                ),
              ],
            ),
          ),
          Switch(value: isEnabled, onChanged: onToggle),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Выбор интервала
// -----------------------------------------------------------------------------

class _IntervalSelector extends StatelessWidget {
  final int selected;
  final List<int> intervals;
  final ValueChanged<int?> onChanged;
  final ColorScheme colors;
  final TextTheme textTheme;
  final AppLocalizations l;

  const _IntervalSelector({
    required this.selected,
    required this.intervals,
    required this.onChanged,
    required this.colors,
    required this.textTheme,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.intervalLabel,
          style: textTheme.titleSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: intervals.map((minutes) {
            final isSelected = minutes == selected;
            final label = minutes >= 60
                ? l.intervalHour
                : l.intervalMinutes(minutes);
            return ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) => onChanged(minutes),
              selectedColor: colors.primary,
              labelStyle: TextStyle(
                color: isSelected ? colors.onPrimary : colors.onSurface,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Подсказка про правило 20-20-20
// -----------------------------------------------------------------------------

class _RuleHint extends StatelessWidget {
  final ColorScheme colors;
  final TextTheme textTheme;
  final AppLocalizations l;

  const _RuleHint(
      {required this.colors, required this.textTheme, required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l.hintText,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
