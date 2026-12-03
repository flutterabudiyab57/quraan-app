import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../player/audio/media_items.dart';
import '../../player/audio/quran_audio_handler.dart';
import '../data/quran_radio_station.dart';

part 'quran_radio_state.dart';

/// Tab 3. Why its own Cubit (not just PlayerCubit): this screen needs a
/// "connecting / error + retry" status for ONE station, derived from the
/// shared player, which plays anything (surahs, reciter stations, this).
class QuranRadioCubit extends Cubit<QuranRadioStatus> {
  QuranRadioCubit(this._handler, {required this.title, required this.artist})
      : super(quranRadioStatusOf(
            _handler.mediaItem.value, _handler.playbackState.value)) {
    _sub = Rx.combineLatest2(
      _handler.mediaItem,
      _handler.playbackState,
      quranRadioStatusOf,
    ).distinct().listen(emit);
  }

  final QuranAudioHandler _handler;

  /// Localized labels for the lock screen / notification.
  final String title;
  final String artist;
  late final StreamSubscription<QuranRadioStatus> _sub;

  bool get _loaded =>
      _handler.mode == PlaybackMode.live &&
      _handler.mediaItem.value?.extras?['stationId'] == QuranRadioStation.id;

  Future<void> togglePlay() async {
    if (_loaded && state != QuranRadioStatus.error) {
      return _handler.playbackState.value.playing
          ? _handler.pause()
          : _handler.play();
    }
    return retry();
  }

  /// (Re)connects from scratch: also the fix after a dropped connection.
  Future<void> retry() => _handler
      .playStations([quranRadioItem(title: title, artist: artist)], 0);

  Future<void> setVolume(double v) => _handler.setVolume(v);

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
