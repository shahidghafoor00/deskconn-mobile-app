import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  /// Starts on [initialMode], which main() reads with [loadSavedMode] before the first frame, so the
  /// app never draws in one theme and then switches to the saved one.
  ThemeProvider({ThemeMode initialMode = ThemeMode.system}) : _mode = initialMode;

  ThemeMode _mode;

  ThemeMode get mode => _mode;

  /// The theme the user chose, or System Default when they never chose one.
  static Future<ThemeMode> loadSavedMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return ThemeMode.values.firstWhere((mode) => mode.name == saved, orElse: () => ThemeMode.system);
  }

  Future<void> setTheme(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}
