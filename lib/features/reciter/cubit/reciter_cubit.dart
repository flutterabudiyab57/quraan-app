import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../catalog/data/reciter_repository.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/domain/surah_track.dart';
import '../../player/audio/media_items.dart';
import '../../player/audio/quran_audio_handler.dart';

part 'reciter_state.dart';

/// Screen-scoped: loads one reciter's surah list and starts playback.
/// "What's playing" is read from the global PlayerCubit, not stored here.
class ReciterCubit extends Cubit<ReciterState> {
  ReciterCubit({
    required Reciter reciter,
    required ReciterRepository repository,
    required QuranAudioHandler handler,
  })  : _repository = repository,
        _handler = handler,
        super(ReciterState(reciter: reciter));

  final ReciterRepository _repository;
  final QuranAudioHandler _handler;

  Future<void> load() async {
    emit(state.copyWith(status: ReciterStatus.loading));
    try {
      final tracks = await _repository.tracksFor(state.reciter);
      emit(state.copyWith(
        tracks: tracks,
        status: tracks.isEmpty ? ReciterStatus.comingSoon : ReciterStatus.ready,
      ));
    } catch (_) {
      emit(state.copyWith(status: ReciterStatus.error));
    }
  }

  /// Plays the whole surah list starting at [index], so next/previous and
  /// auto-advance work. If this reciter's list is already loaded in the
  /// player, just jump instead of reloading it.
  Future<void> playAt(int index) async {
    final reciterId = state.reciter.id;
    final loaded = _handler.mode == PlaybackMode.onDemand &&
        _handler.queue.value.length == state.tracks.length &&
        _handler.queue.value.isNotEmpty &&
        _handler.queue.value.first.extras?['reciterId'] == reciterId;
    if (loaded) {
      await _handler.skipToQueueItem(index);
      await _handler.play();
      return;
    }
    await _handler.playTracks(
      [for (final t in state.tracks) trackItem(state.reciter, t)],
      index,
    );
  }

  /// Big play button: resume this reciter if loaded, else start at surah 1
  /// of the list.
  Future<void> togglePlay({required bool isThisReciterPlaying}) async {
    if (isThisReciterPlaying) return _handler.pause();
    final q = _handler.queue.value;
    final loaded = _handler.mode == PlaybackMode.onDemand &&
        q.isNotEmpty &&
        q.first.extras?['reciterId'] == state.reciter.id;
    if (loaded) return _handler.play();
    if (state.tracks.isNotEmpty) return playAt(0);
  }
}
