import '../domain/reciter.dart';
import '../domain/surah_track.dart';
import 'sources/reciter_audio_source.dart';

/// Picks the right [ReciterAudioSource] per reciter and caches results,
/// so going back and forth between reciter pages doesn't refetch.
class ReciterRepository {
  ReciterRepository({required Map<AudioSourceType, ReciterAudioSource> sources})
      : _sources = sources;

  final Map<AudioSourceType, ReciterAudioSource> _sources;
  final Map<String, List<SurahTrack>> _cache = {};

  Future<List<SurahTrack>> tracksFor(Reciter reciter) async {
    final cached = _cache[reciter.id];
    if (cached != null) return cached;
    final source = _sources[reciter.sourceType];
    if (source == null) return const [];
    final tracks = await source.loadTracks(reciter);
    _cache[reciter.id] = tracks;
    return tracks;
  }
}
