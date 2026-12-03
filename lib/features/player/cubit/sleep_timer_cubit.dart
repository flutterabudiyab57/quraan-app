import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../audio/quran_audio_handler.dart';

/// Sleep timer: pauses playback after N minutes. State = when it fires, or
/// null when off. Global, so it keeps running on any tab.
///
/// Why separate from SettingsCubit: it's a running countdown that drives
/// the player, not a saved preference, and it must not survive a restart.
class SleepTimerCubit extends Cubit<DateTime?> {
  SleepTimerCubit(this._handler, {DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(null);

  final QuranAudioHandler _handler;
  final DateTime Function() _now;
  Timer? _timer;

  /// Last option picked (for the chip highlight). Not part of the state:
  /// the UI rebuilds on the end time anyway.
  int? chosenMinutes;

  static const options = [15, 30, 60];

  void start(int minutes) {
    _timer?.cancel();
    chosenMinutes = minutes;
    final d = Duration(minutes: minutes);
    _timer = Timer(d, () {
      _handler.pause();
      emit(null);
    });
    emit(_now().add(d));
  }

  void cancel() {
    _timer?.cancel();
    chosenMinutes = null;
    emit(null);
  }

  /// Whole minutes left, rounded up (so "1" until it fires).
  int? minutesLeft() {
    final end = state;
    if (end == null) return null;
    final s = end.difference(_now()).inSeconds;
    return s <= 0 ? 0 : (s / 60).ceil();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
