part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.locale = const Locale('ar'),
    this.themeMode = ThemeMode.system,
    this.wifiOnly = false,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool wifiOnly;

  SettingsState copyWith({Locale? locale, ThemeMode? themeMode, bool? wifiOnly}) =>
      SettingsState(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
        wifiOnly: wifiOnly ?? this.wifiOnly,
      );

  @override
  List<Object?> get props => [locale, themeMode, wifiOnly];
}
