import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide theme mode, independent of the OS setting. The app used to
/// always follow `ThemeMode.system`; this lets the theme toggle in
/// [CommonAppBar] override that explicitly, persisted via SharedPreferences
/// (same mechanism SessionManager already uses) so the choice survives a
/// restart instead of reverting to the system theme every launch.
class ThemeController {
  ThemeController._();

  static const _prefsKey = "app_theme_mode";

  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);

  /// Call once at startup, before runApp, so the saved choice applies to
  /// the very first frame instead of flashing the system theme first.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);

    mode.value = switch (saved) {
      "light" => ThemeMode.light,
      "dark" => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static bool isEffectivelyDark(BuildContext context) {
    return mode.value == ThemeMode.dark ||
        (mode.value == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
  }

  /// Flips the CURRENTLY EFFECTIVE brightness (not just the stored mode) -
  /// so the toggle always does what it visually looks like it will do,
  /// whether the current state came from an explicit choice or from
  /// ThemeMode.system.
  static Future<void> toggle(BuildContext context) async {
    final next = isEffectivelyDark(context) ? ThemeMode.light : ThemeMode.dark;

    mode.value = next;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, next == ThemeMode.dark ? "dark" : "light");
  }
}
