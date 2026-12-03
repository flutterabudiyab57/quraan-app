import 'package:audio_service/audio_service.dart';
import 'package:quraan/features/player/audio/quran_audio_handler.dart';

/// QuranAudioHandler that never touches the audio plugin: it records calls
/// and publishes the same mediaItem / playbackState a real load would.
class FakeAudioHandler extends QuranAudioHandler {
  PlaybackMode _fakeMode = PlaybackMode.idle;
  int _fakeLiveIndex = 0;
  double _fakeVolume = 1;
  final calls = <String>[];

  @override
  PlaybackMode get mode => _fakeMode;
  @override
  int get liveIndex => _fakeLiveIndex;
  @override
  double get volume => _fakeVolume;

  void _set({required bool playing, AudioProcessingState? ps}) =>
      playbackState.add(playbackState.value.copyWith(
        playing: playing,
        processingState: ps ?? AudioProcessingState.ready,
      ));

  @override
  Future<void> playStations(List<MediaItem> stations, int index) async {
    calls.add('playStations:${stations[index].id}');
    _fakeMode = PlaybackMode.live;
    _fakeLiveIndex = index;
    queue.add(stations);
    mediaItem.add(stations[index]);
    _set(playing: true);
  }

  @override
  Future<void> playTracks(List<MediaItem> tracks, int index) async {
    calls.add('playTracks:$index');
    _fakeMode = PlaybackMode.onDemand;
    queue.add(tracks);
    mediaItem.add(tracks[index]);
    _set(playing: true);
  }

  @override
  Future<void> play() async {
    calls.add('play');
    _set(playing: true);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    _set(playing: false);
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _fakeMode = PlaybackMode.idle;
    _set(playing: false, ps: AudioProcessingState.idle);
  }

  @override
  Future<void> setVolume(double v) async {
    calls.add('volume:$v');
    _fakeVolume = v;
  }

  /// Simulates a dropped stream.
  void failStream() => playbackState.add(playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.error,
        errorMessage: 'network',
      ));
}
