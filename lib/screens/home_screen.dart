import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app.dart';
import '../services/timer_service.dart';
import '../services/permission_service.dart';
import '../services/notification_service.dart';
import 'settings_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _timerService = TimerService();
  final _permissionService = PermissionService();
  final _notificationService = NotificationService();

  bool _isEnabled = false;
  int _intervalMinutes = 20;
  bool _loading = true;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    print('[HomeScreen] initState');
    _loadState();
  }

  Future<void> _loadState() async {
    final settings = await _timerService.loadSettings();
    final running = await _timerService.isServiceRunning();

    // Если настройки говорят "включено" но сервис не запущен —
    // автоматически запускаем (например после перезагрузки Windows)
    if (settings.enabled && !running && mounted) {
      final l = AppLocalizations.of(context);
      if (l != null) {
        await _timerService.startService(
          settings.intervalMinutes,
          notificationTitle: l.notificationTitle,
          notificationBodies: [
            l.notificationBody0,
            l.notificationBody1,
            l.notificationBody2,
            l.notificationBody3,
            l.notificationBody4,
            l.notificationBody5,
          ],
          showNotification: (title, body) =>
              _notificationService.showNotification(title: title, body: body),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isEnabled = settings.enabled;
        _intervalMinutes = settings.intervalMinutes;
        _loading = false;
      });
    }
  }

  List<String> _notificationBodies(AppLocalizations l) => [
        l.notificationBody0,
        l.notificationBody1,
        l.notificationBody2,
        l.notificationBody3,
        l.notificationBody4,
        l.notificationBody5,
      ];

  Future<void> _toggle(bool value) async {
    print('[HomeScreen] _toggle called: $value');
    final l = AppLocalizations.of(context);
    print('[HomeScreen] l=$l');
    if (l == null) return;

    if (value) {
      final hasPermission =
          await _permissionService.requestNotificationPermission();
      print('[HomeScreen] permission=$hasPermission');
      if (!hasPermission) {
        if (mounted) _showPermissionDialog();
        return;
      }
      print('[HomeScreen] calling startService...');
      await _timerService.startService(
        _intervalMinutes,
        notificationTitle: l.notificationTitle,
        notificationBodies: _notificationBodies(l),
        showNotification: (title, body) =>
            _notificationService.showNotification(title: title, body: body),
      );
      print('[HomeScreen] startService done');
    } else {
      await _timerService.stopService();
    }
    await _timerService.saveSettings(
        enabled: value, intervalMinutes: _intervalMinutes);
    setState(() => _isEnabled = value);
  }

  Future<void> _onIntervalChanged(double value) async {
    if (_isEnabled) return;
    final minutes = value.round();
    setState(() => _intervalMinutes = minutes);
    await _timerService.saveSettings(
        enabled: _isEnabled, intervalMinutes: minutes);
  }

  void _showPermissionDialog() {
    final l = AppLocalizations.of(context);
    if (l == null) return;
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
    final l = AppLocalizations.of(context);
    if (l == null) {
      print('[HomeScreen] AppLocalizations is NULL!');
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final colors = Theme.of(context).colorScheme;

    final pages = [
      _MainPage(
        isEnabled: _isEnabled,
        intervalMinutes: _intervalMinutes,
        onToggle: _toggle,
        onIntervalChanged: _onIntervalChanged,
        l: l,
        colors: colors,
      ),
      SettingsScreen(timerActive: _isEnabled),
      const AboutScreen(),
    ];

    return Scaffold(
      backgroundColor: colors.surface,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : pages[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.timer_outlined),
            selectedIcon: const Icon(Icons.timer),
            label: l.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.navSettings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline),
            selectedIcon: const Icon(Icons.info),
            label: l.navAbout,
          ),
        ],
      ),
    );
  }
}

class _MainPage extends StatelessWidget {
  final bool isEnabled;
  final int intervalMinutes;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onIntervalChanged;
  final AppLocalizations l;
  final ColorScheme colors;

  const _MainPage({
    required this.isEnabled,
    required this.intervalMinutes,
    required this.onToggle,
    required this.onIntervalChanged,
    required this.l,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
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
            const SizedBox(height: 40),
            _StatusCard(
              isEnabled: isEnabled,
              intervalMinutes: intervalMinutes,
              onToggle: onToggle,
              colors: colors,
              textTheme: textTheme,
              l: l,
            ),
            const SizedBox(height: 32),
            Text(
              l.intervalLabel,
              style: textTheme.titleSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: intervalMinutes.toDouble(),
                    min: 1,
                    max: 60,
                    divisions: 59,
                    onChanged: isEnabled ? null : onIntervalChanged,
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    l.intervalValue(intervalMinutes),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
