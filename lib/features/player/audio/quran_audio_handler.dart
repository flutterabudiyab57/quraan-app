import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

enum PlaybackMode { idle, live, onDemand }

/// Playback refused by the "Wi-Fi only" setting. Its message is a code the
/// UI turns into localized text (see playerErrorText).
class WifiOnlyBlocked implements Exception {
  const WifiOnlyBlocked();
  static const code = 'wifi_only';
  @override
  String toString() => code;
}

/// The ONLY audio player in the app. Radio and surah playback both go
/// through it, so:
/// - the mini player and lock screen always show what is actually playing;
/// - two sounds can never play at once.
///
/// Live mode: the queue holds the radio stations, only the current one is
/// loaded. next/previous switch station (also from the lock screen).
/// On-demand mode: the queue is a reciter's surah list loaded as a playlist.
class QuranAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  QuranAudioHandler() {
    _player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: (Object e, StackTrace _) => _broadcastError(e),
    );
    _player.currentIndexStream.listen((i) {
      if (_mode != PlaybackMode.onDemand || i == null) return;
      final q = queue.value;
      if (i < q.length) mediaItem.add(q[i]);
    });
  }

  final AudioPlayer _player = AudioPlayer();
  PlaybackMode _mode = PlaybackMode.idle;
  int _liveIndex = 0;
  static const _volumeStep = 0.1;

  /// Set from main(): returns false when streaming is not allowed now
  /// (Wi-Fi only is on and the phone is not on Wi-Fi). Null = always allowed.
  Future<bool> Function()? streamAllowed;

  /// Every network load and resume goes through here.
  Future<bool> _gate() async {
    final check = streamAllowed;
    if (check == null || await check()) return true;
    _broadcastError(const WifiOnlyBlocked());
    return false;
  }

  /// Called when the phone leaves Wi-Fi while "Wi-Fi only" is on.
  Future<void> blockForWifiOnly() async {
    if (!_player.playing) return;
    await _player.pause();
    _broadcastError(const WifiOnlyBlocked());
  }

  PlaybackMode get mode => _mode;
  int get liveIndex => _liveIndex;
  double get volume => _player.volume;
  Stream<double> get volumeStream => _player.volumeStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  // ---------- Live radio ----------

  /// [stations]: one MediaItem per station, `id` = stream URL.
  Future<void> playStations(List<MediaItem> stations, int index) async {
    _mode = PlaybackMode.live;
    queue.add(stations);
    await _loadStation(index);
  }

  Future<void> _loadStation(int index) async {
    final q = queue.value;
    if (q.isEmpty) return;
    _liveIndex = index % q.length;
    if (_liveIndex < 0) _liveIndex += q.length;
    final item = q[_liveIndex];
    mediaItem.add(item);
    // After mediaItem: the mini player / dial still show what was refused.
    if (!await _gate()) return;
    try {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(item.id)));
      unawaited(_player.play()); // play() completes only when paused
    } catch (e) {
      _broadcastError(e);
    }
  }

  // ---------- Surah playlist ----------

  Future<void> playTracks(List<MediaItem> tracks, int index) async {
    _mode = PlaybackMode.onDemand;
    queue.add(tracks);
    mediaItem.add(tracks[index]);
    if (!await _gate()) return;
    try {
      await _player.setAudioSources(
        [for (final t in tracks) AudioSource.uri(Uri.parse(t.id))],
        initialIndex: index,
      );
      unawaited(_player.play());
    } catch (e) {
      _broadcastError(e);
    }
  }

  // ---------- Volume (radio's تقديم / ترجيع buttons) ----------

  /// App volume 0..1, not the phone's system volume.
  Future<void> setVolume(double v) => _player.setVolume(v.clamp(0.0, 1.0));
  Future<void> volumeUp() => setVolume(_player.volume + _volumeStep);
  Future<void> volumeDown() => setVolume(_player.volume - _volumeStep);

  // ---------- Standard controls (also used by lock screen) ----------

  @override
  Future<void> play() async {
    if (!await _gate()) return;
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) async {
    if (_mode == PlaybackMode.live) return; // live streams can't seek
    await _player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    if (_mode == PlaybackMode.live) return _loadStation(_liveIndex + 1);
    await _player.seekToNext();
  }

  @override
  Future<void> skipToPrevious() async {
    if (_mode == PlaybackMode.live) return _loadStation(_liveIndex - 1);
    await _player.seekToPrevious();
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (_mode == PlaybackMode.live) return _loadStation(index);
    await _player.seek(Duration.zero, index: index);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _mode = PlaybackMode.idle;
    await super.stop();
  }

  // ---------- State broadcast ----------

  void _broadcastState() {
    final playing = _player.playing;
    final live = _mode == PlaybackMode.live;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: live
          ? const {}
          : const {MediaAction.seek, MediaAction.seekForward, MediaAction.seekBackward},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: live ? _liveIndex : _player.currentIndex,
    ));
  }

  void _broadcastError(Object e) {
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.error,
      playing: false,
      errorMessage: e.toString(),
    ));
  }
}
