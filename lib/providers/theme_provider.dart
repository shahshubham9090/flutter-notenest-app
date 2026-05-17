import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference {
  system,
  light,
  dark,
}

class ThemeProvider extends ChangeNotifier {
  static const String _key = 'themePreference';
  AppThemePreference _themePreference = AppThemePreference.system;

  AppThemePreference get themePreference => _themePreference;
  ThemeMode get themeMode {
    switch (_themePreference) {
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
      case AppThemePreference.system:
        return ThemeMode.system;
    }
  }

  bool get isDark => _themePreference == AppThemePreference.dark;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedValue = prefs.getString(_key);
    _themePreference = AppThemePreference.values.firstWhere(
      (preference) => preference.name == savedValue,
      orElse: () => AppThemePreference.system,
    );
    notifyListeners();
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    _themePreference = preference;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, preference.name);
  }

  Future<void> toggleTheme() async {
    await setThemePreference(
      _themePreference == AppThemePreference.dark
          ? AppThemePreference.light
          : AppThemePreference.dark,
    );
  }
}
