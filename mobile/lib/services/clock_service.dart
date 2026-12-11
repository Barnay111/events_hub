import 'dart:async';

import 'package:flutter/widgets.dart';

/// Источник «текущего времени» для интерфейса.
///
/// Оповещает слушателей в начале каждой минуты и при возврате приложения
/// из фона, чтобы подписи вида «Через 3 дня» / «Сегодня в 19:00» и календарь
/// сдвигались вместе с реальным временем, без перезапуска приложения.
class ClockService extends ChangeNotifier with WidgetsBindingObserver {
  static final ClockService instance = ClockService._internal();
  factory ClockService() => instance;
  ClockService._internal();

  Timer? _timer;
  DateTime _now = DateTime.now();

  DateTime get now => _now;

  /// Начало текущих суток (локальное время).
  DateTime get today => DateTime(_now.year, _now.month, _now.day);

  void start() {
    if (_timer != null) return;
    WidgetsBinding.instance.addObserver(this);
    _scheduleNextTick();
  }

  void _scheduleNextTick() {
    _timer?.cancel();
    final now = DateTime.now();
    // выравниваем на начало следующей минуты
    final untilNextMinute = Duration(seconds: 60 - now.second, milliseconds: -now.millisecond);
    _timer = Timer(untilNextMinute, () {
      _tick();
      _scheduleNextTick();
    });
  }

  void _tick() {
    _now = DateTime.now();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // таймеры не идут, пока приложение в фоне
      _tick();
      _scheduleNextTick();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
      _timer = null;
    }
  }
}
