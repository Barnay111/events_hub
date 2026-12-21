import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Выбранная тема (системная / светлая / тёмная), хранится на устройстве.
///
/// [AppColors] читает [isDark] напрямую, поэтому при смене темы всё дерево
/// перестраивается целиком (см. EventHubApp).
class ThemeService extends ChangeNotifier with WidgetsBindingObserver {
  ThemeService._();
  static final ThemeService instance = ThemeService._();

  static const _prefsKey = 'theme_mode';

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  bool get isDark => switch (_mode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
      };

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = ThemeMode.values.asNameMap()[prefs.getString(_prefsKey)] ?? ThemeMode.system;
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, mode.name);
  }

  @override
  void didChangePlatformBrightness() {
    if (_mode == ThemeMode.system) notifyListeners();
  }
}
