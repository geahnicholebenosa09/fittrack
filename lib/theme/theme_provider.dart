import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _prefKey = 'fittrack_theme_mode';
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  ThemeProvider() {
    _loadFromPrefs();
  }

  void setMode(ThemeMode newMode) {
    _mode = newMode;
    notifyListeners();
    _saveToPrefs();
  }

  void toggleDarkLight() {
    if (_mode == ThemeMode.dark) {
      setMode(ThemeMode.light);
    } else {
      setMode(ThemeMode.dark);
    }
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_prefKey);
    if (str == 'light') _mode = ThemeMode.light;
    else if (str == 'dark') _mode = ThemeMode.dark;
    else _mode = ThemeMode.system;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final str = (_mode == ThemeMode.light) ? 'light' : (_mode == ThemeMode.dark) ? 'dark' : 'system';
    await prefs.setString(_prefKey, str);
  }
}