import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/player/audio/media_items.dart';
import 'package:quraan/features/quran_radio/cubit/quran_radio_cubit.dart';
import 'package:quraan/features/quran_radio/data/quran_radio_station.dart';
import 'package:quraan/features/radio/cubit/radio_cubit.dart';

import 'helpers/fake_audio_handler.dart';

// A timer runs after all pending microtasks (stream hops).
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeAudioHandler h;
  setUp(() async {
    h = FakeAudioHandler();
    // The real AudioPlayer inside still publishes its initial (stopped)
    // state once; let that pass before the test drives the fake.
    await _settle();
  });

  group('quranRadioStatusOf', () {
    final item = quranRadioItem(title: 't', artist: 'a');
    PlaybackState ps(AudioProcessingState s, {bool playing = false}) =>
        PlaybackState(processingState: s, playing: playing);

    test('idle when another item is loaded', () {
      expect(
        quranRadioStatusOf(stationItem(kRadioStations.first),
            ps(AudioProcessingState.ready, playing: true)),
        QuranRadioStatus.idle,
      );
    });
    test('connecting, playing, error, paused', () {
      expect(quranRadioStatusOf(item, ps(AudioProcessingState.buffering, playing: true)),
          QuranRadioStatus.connecting);
      expect(quranRadioStatusOf(item, ps(AudioProcessingState.ready, playing: true)),
          QuranRadioStatus.playing);
      expect(quranRadioStatusOf(item, ps(AudioProcessingState.error)),
          QuranRadioStatus.error);
      expect(quranRadioStatusOf(item, ps(AudioProcessingState.ready)),
          QuranRadioStatus.idle);
    });
  });

  group('QuranRadioCubit', () {
    test('play, pause, resume, then retry after a drop', () async {
      final c = QuranRadioCubit(h, title: 't', artist: 'a');
      await c.togglePlay();
      await _settle();
      expect(h.calls.last, 'playStations:${QuranRadioStation.streamUrl}');
      expect(c.state, QuranRadioStatus.playing);

      await c.togglePlay();
      await _settle();
      expect(h.calls.last, 'pause');
      expect(c.state, QuranRadioStatus.idle);

      await c.togglePlay();
      expect(h.calls.last, 'play');

      h.failStream();
      await _settle();
      expect(c.state, QuranRadioStatus.error);
      await c.togglePlay(); // error => reconnect, not a bare play()
      expect(h.calls.last, startsWith('playStations:'));
      await c.close();
    });
  });

  group('RadioCubit vs Cairo radio', () {
    test('Cairo radio on air is not mistaken for the first station', () async {
      await h.playStations([quranRadioItem(title: 't', artist: 'a')], 0);
      final r = RadioCubit(h);
      expect(r.state.index, 0);
      h.calls.clear();
      await r.togglePlay(); // must tune station 0, not pause Cairo radio
      expect(h.calls.single, 'playStations:${kRadioStations.first.radioUrl}');
      await r.close();
    });

    test('dial follows the station on air when the cubit is created', () async {
      await h.playStations([for (final s in kRadioStations) stationItem(s)], 3);
      final r = RadioCubit(h);
      expect(r.state.index, 3);
      await r.close();
    });

    test('openStation tunes once and ignores a repeat while on air', () async {
      final r = RadioCubit(h);
      await r.openStation(kRadioStations[2].id);
      expect(r.state.index, 2);
      expect(h.calls, ['playStations:${kRadioStations[2].radioUrl}']);
      await r.openStation(kRadioStations[2].id);
      expect(h.calls, hasLength(1));
      await r.openStation('refaat_unknown');
      expect(h.calls, hasLength(1));
      await r.close();
    });
  });
}
