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
          index: _initialIndex(_handler),
        )) {
    // Lock-screen / notification next & previous change station without
    // this screen knowing: follow the handler.
    _sub = _handler.mediaItem.listen((item) {
      if (_handler.mode != PlaybackMode.live || item == null) return;
      final id = item.extras?['reciterId'];
      final i = id is String ? stationIndexOf(state.stations, id) : -1;
      if (i >= 0 && i != state.index) emit(state.copyWith(index: i));
    });
  }

  final QuranAudioHandler _handler;
  late final StreamSubscription<MediaItem?> _sub;
  Timer? _tuneDebounce;

  /// Why the debounce: swiping across 4 cards fires 4 page changes; without
  /// it we'd open 4 network streams in a row. We tune once the dial settles.
  static const _settle = Duration(milliseconds: 450);

  /// Dial position of the reciter station on air, or -1. Matched by
  /// reciter id, not by the handler's queue index: Cairo Quran Radio is also
  /// "live" with index 0, and must not look like the first station.
  static int _onAirIndex(QuranAudioHandler h) {
    if (h.mode != PlaybackMode.live) return -1;
    final id = h.mediaItem.value?.extras?['reciterId'];
    return id is String ? stationIndexOf(kRadioStations, id) : -1;
  }

  static int _initialIndex(QuranAudioHandler h) {
    final i = _onAirIndex(h);
    return i < 0 ? 0 : i;
  }

  bool get _liveIsPlaying =>
      _onAirIndex(_handler) >= 0 && _handler.playbackState.value.playing;

  /// Dial swipe, knob, full list, or a card tap.
  void select(int index) {
    final n = state.stations.length;
    final i = ((index % n) + n) % n;
    if (i == state.index) return;
    emit(state.copyWith(index: i));
    _tuneDebounce?.cancel();
    // Like a real radio: turning the dial while it plays changes the
    // station; while it's off it only moves the needle.
    if (_liveIsPlaying) _tuneDebounce = Timer(_settle, _retuneIfMoved);
  }

  void next() => select(state.index + 1);
  void previous() => select(state.index - 1);

  /// Big play/pause button.
  Future<void> togglePlay() async {
    _tuneDebounce?.cancel(); // avoid a second reload right after this one
    final sameStationLoaded = _onAirIndex(_handler) == state.index;
    if (!sameStationLoaded) return _tune(); // off, on a surah, or other station
    return _handler.playbackState.value.playing
        ? _handler.pause()
        : _handler.play();
  }

  /// Debounced tune: skip it when the needle settled back on the station
  /// that is already on air (e.g. swiped away and back), so the stream
  /// doesn't cut out and rebuffer for nothing.
  Future<void> _retuneIfMoved() async {
    if (_onAirIndex(_handler) == state.index) return;
    return _tune();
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

  /// Deep link `/live?station=<reciterId>` (e.g. from the reciter page):
  /// tune to that reciter's station and play it. If it's already on air,
  /// only move the needle. Unknown or stationless ids are ignored.
  Future<void> openStation(String reciterId) async {
    final i = stationIndexOf(state.stations, reciterId);
    if (i < 0) return;
    if (_liveIsPlaying && _onAirIndex(_handler) == i) {
      _tuneDebounce?.cancel();
      if (i != state.index) emit(state.copyWith(index: i));
      return;
    }
    await playStation(i);
  }

  @override
  Future<void> close() async {
    _tuneDebounce?.cancel();
    await _sub.cancel();
    return super.close();
  }
}

/// Position of [reciterId] on the dial, or -1 if that reciter has no station.
int stationIndexOf(List<Reciter> stations, String reciterId) =>
    stations.indexWhere((r) => r.id == reciterId);
