import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_repository.dart';

part 'settings_state.dart';

/// Global (above MaterialApp): language and theme change the whole app.
/// The initial state is read synchronously from prefs loaded in main(), so
/// the first frame already has the right language and theme (no flash).
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo)
      : super(SettingsState(
          locale: _repo.locale,
          themeMode: _repo.themeMode,
          wifiOnly: _repo.wifiOnly,
        ));

  final SettingsRepository _repo;

  Future<void> setLocale(Locale l) async {
    emit(state.copyWith(locale: l));
    await _repo.saveLocale(l);
  }

  Future<void> setThemeMode(ThemeMode m) async {
    emit(state.copyWith(themeMode: m));
    await _repo.saveThemeMode(m);
  }

  Future<void> setWifiOnly(bool v) async {
    emit(state.copyWith(wifiOnly: v));
    await _repo.saveWifiOnly(v);
  }
}
