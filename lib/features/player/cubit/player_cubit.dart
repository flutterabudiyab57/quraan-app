import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../audio/quran_audio_handler.dart';

part 'player_state.dart';

/// Global (above the router) view of the single audio handler.
/// Screens read this for "what is playing"; they call the handler (through
/// this cubit) to act. RadioCubit / ReciterCubit build on top of it.
///
/// Position is NOT in this state on purpose: it ticks many times a second
/// and would rebuild every listener. Use [positionStream] in a StreamBuilder.
class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit(this._handler) : super(const PlayerState()) {
    _subs = [
      _handler.mediaItem.listen((item) => emit(state.copyWith(
            item: item,
            mode: _handler.mode,
          ))),
      _handler.playbackState.listen((s) {
        final isError = s.processingState == AudioProcessingState.error;
        emit(state.copyWith(
          mode: _handler.mode,
          playing: s.playing,
          buffering: s.processingState == AudioProcessingState.loading ||
              s.processingState == AudioProcessingState.buffering,
          // A code/message; widgets show playerErrorText() instead.
          error: isError ? (s.errorMessage ?? 'error') : null,
          clearError: !isError,
        ));
      }),
      _handler.volumeStream.listen((v) => emit(state.copyWith(volume: v))),
    ];
  }

  final QuranAudioHandler _handler;
  late final List<StreamSubscription<dynamic>> _subs;

  QuranAudioHandler get handler => _handler;
  Stream<Duration> get positionStream => _handler.positionStream;
  Stream<Duration?> get durationStream => _handler.durationStream;

  Future<void> togglePlay() =>
      state.playing ? _handler.pause() : _handler.play();
  Future<void> next() => _handler.skipToNext();
  Future<void> previous() => _handler.skipToPrevious();
  Future<void> volumeUp() => _handler.volumeUp();
  Future<void> volumeDown() => _handler.volumeDown();
  Future<void> seek(Duration d) => _handler.seek(d);

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
