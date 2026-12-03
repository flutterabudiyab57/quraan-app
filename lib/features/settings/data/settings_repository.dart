import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's settings. Only preferences live here; the running
/// sleep timer is playback state, not a preference, so it is not saved.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kLocale = 'settings.locale';
  static const _kTheme = 'settings.themeMode';
  static const _kWifiOnly = 'settings.wifiOnly';

  /// Arabic-first: Arabic unless the user picked English.
  Locale get locale => Locale(_prefs.getString(_kLocale) ?? 'ar');
  ThemeMode get themeMode => ThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_kTheme),
        orElse: () => ThemeMode.system,
      );
  bool get wifiOnly => _prefs.getBool(_kWifiOnly) ?? false;

  Future<void> saveLocale(Locale l) => _prefs.setString(_kLocale, l.languageCode);
  Future<void> saveThemeMode(ThemeMode m) => _prefs.setString(_kTheme, m.name);
  Future<void> saveWifiOnly(bool v) => _prefs.setBool(_kWifiOnly, v);
}
