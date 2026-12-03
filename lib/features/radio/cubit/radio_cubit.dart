import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../catalog/data/reciters_catalog.dart';
import '../../catalog/domain/reciter.dart';
import '../../player/audio/media_items.dart';
import '../../player/audio/quran_audio_handler.dart';

part 'radio_state.dart';

/// Screen-scoped: owns only "which station is under the needle".
/// Playback state itself lives in the global PlayerCubit/handler, so leaving
/// this screen doesn't stop the radio, and coming back restores the dial
/// from the handler's current station.
class RadioCubit extends Cubit<RadioState> {
  RadioCubit(this._handler)
      : super(RadioState(
          stations: kRadioStations,
          index: _handler.mode == PlaybackMode.live ? _handler.liveIndex : 0,
        )) {
    // Lock-screen / notification next & previous change station without
    // this screen knowing: follow the handler.
    _sub = _handler.mediaItem.listen((item) {
      if (_handler.mode != PlaybackMode.live || item == null) return;
      final i = state.stations
          .indexWhere((r) => r.id == item.extras?['reciterId']);
      if (i >= 0 && i != state.index) emit(state.copyWith(index: i));
    });
  }

  final QuranAudioHandler _handler;
  late final StreamSubscription<MediaItem?> _sub;
  Timer? _tuneDebounce;

  /// Why the debounce: swiping across 4 cards fires 4 page changes; without
  /// it we'd open 4 network streams in a row. We tune once the dial settles.
  static const _settle = Duration(milliseconds: 450);

  bool get _liveIsPlaying =>
      _handler.mode == PlaybackMode.live && _handler.playbackState.value.playing;

  /// Dial swipe, knob, full list, or a card tap.
  void select(int index) {
    final n = state.stations.length;
    final i = ((index % n) + n) % n;
    if (i == state.index) return;
    emit(state.copyWith(index: i));
    _tuneDebounce?.cancel();
    // Like a real radio: turning the dial while it plays changes the
    // station; while it's off it only moves the needle.
    if (_liveIsPlaying) _tuneDebounce = Timer(_settle, _tune);
  }

  void next() => select(state.index + 1);
  void previous() => select(state.index - 1);

  /// Big play/pause button.
  Future<void> togglePlay() async {
    _tuneDebounce?.cancel(); // avoid a second reload right after this one
    final sameStationLoaded = _handler.mode == PlaybackMode.live &&
        _handler.liveIndex == state.index;
    if (!sameStationLoaded) return _tune(); // off, on a surah, or other station
    return _handler.playbackState.value.playing
        ? _handler.pause()
        : _handler.play();
  }

  Future<void> _tune() => _handler.playStations(
        [for (final r in state.stations) stationItem(r)],
        state.index,
      );

  Future<void> setVolume(double v) => _handler.setVolume(v);

  /// "Play" on a card in the full reciter list: tune now, no debounce.
  Future<void> playStation(int index) async {
    final n = state.stations.length;
    _tuneDebounce?.cancel();
    emit(state.copyWith(index: ((index % n) + n) % n));
    await _tune();
  }

  @override
  Future<void> close() async {
    _tuneDebounce?.cancel();
    await _sub.cancel();
    return super.close();
  }
}
