import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

/// Persists the user's theme preference in a small Hive box.
///
/// Kept intentionally simple (no generated adapter): the value is just the
/// enum [ThemeMode] stored as a string, so no code generation is required.
class ThemePreferences {
  ThemePreferences._();

  static const String _boxName = 'app_settings';
  static const String _themeModeKey = 'theme_mode';

  static Future<ThemeMode> load() async {
    final box = await Hive.openBox<String>(_boxName);
    return _decode(box.get(_themeModeKey));
  }

  static Future<void> save(ThemeMode mode) async {
    final box = await Hive.openBox<String>(_boxName);
    await box.put(_themeModeKey, _encode(mode));
  }

  static String _encode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _decode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
