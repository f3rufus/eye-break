import 'dart:async';

enum TimerState { active, shortPause, longPause, reset }

typedef OnBreakNeeded = void Function();
typedef OnStateChanged = void Function(TimerState state);

/// Трёхтаймерная логика:
/// Т1 — считает активное время, шлёт уведомление по достижении [intervalMs]
/// Т2 — считает паузу, при [resetThresholdMs] сбрасывает Т1
/// Т3 — считает паузу, при [freezeThresholdMs] замораживает Т1
class BreakTimer {
  final int intervalMs;
  final int freezeThresholdMs;
  final int resetThresholdMs;
  final OnBreakNeeded onBreakNeeded;
  final OnStateChanged? onStateChanged;

  BreakTimer({
    required this.intervalMs,
    required this.onBreakNeeded,
    this.freezeThresholdMs = 30 * 1000,
    this.resetThresholdMs = 180 * 1000,
    this.onStateChanged,
  });

  int _t1Ms = 0;
  int _t2Ms = 0;
  int _t3Ms = 0;
  TimerState _state = TimerState.active;
  Timer? _ticker;
  bool _isUserActive = true;

  static const _tickMs = 1000;

  void start() {
    _ticker?.cancel();
    _t1Ms = 0;
    _t2Ms = 0;
    _t3Ms = 0;
    _state = TimerState.active;
    _isUserActive = true;
    _ticker = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (_) => _tick(),
    );
  }

  void stop() {
    _ticker?.cancel();
    _ticker = null;
    _t1Ms = 0;
    _t2Ms = 0;
    _t3Ms = 0;
    _isUserActive = true;
  }

  void reportActivity() => _isUserActive = true;
  void reportIdle() => _isUserActive = false;

  /// Принудительный сброс — используется на Android когда экран
  /// был выключён дольше порога из настроек
  void forceReset() {
    _t1Ms = 0;
    _t2Ms = 0;
    _t3Ms = 0;
    _setState(TimerState.reset);
  }

  TimerState get state => _state;
  int get elapsedMs => _t1Ms;

  void _tick() {
    if (_isUserActive) {
      _t2Ms = 0;
      _t3Ms = 0;
      _setState(TimerState.active);
      _t1Ms += _tickMs;
    } else {
      _t2Ms += _tickMs;
      _t3Ms += _tickMs;

      if (_t2Ms >= resetThresholdMs) {
        _t1Ms = 0;
        _setState(TimerState.reset);
      } else if (_t3Ms >= freezeThresholdMs) {
        _setState(TimerState.longPause);
      } else {
        _setState(TimerState.shortPause);
        _t1Ms += _tickMs;
      }
    }

    if (_t1Ms >= intervalMs) {
      _t1Ms = 0;
      onBreakNeeded();
    }
  }

  void _setState(TimerState newState) {
    if (_state != newState) {
      _state = newState;
      onStateChanged?.call(newState);
    }
  }
}
