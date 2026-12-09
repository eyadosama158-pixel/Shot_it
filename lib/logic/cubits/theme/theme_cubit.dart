import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/theme_preferences.dart';

/// Owns the app's [ThemeMode] and persists every change to Hive.
///
/// The state is the [ThemeMode] itself, so widgets can observe it directly via
/// `BlocBuilder<ThemeCubit, ThemeMode>`.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.system}) : super(initialMode);

  /// Loads the persisted mode; call before showing the main UI.
  static Future<ThemeMode> loadInitialMode() => ThemePreferences.load();

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) {
      return;
    }
    emit(mode);
    await ThemePreferences.save(mode);
  }

  /// Toggles directly between light and dark (used by the Home header button).
  ///
  /// When the current mode is [ThemeMode.system], toggles to dark so the user
  /// always gets an explicit, predictable result.
  Future<void> toggleLightDark() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
