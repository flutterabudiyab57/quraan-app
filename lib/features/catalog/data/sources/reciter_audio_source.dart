import '../../domain/reciter.dart';
import '../../domain/surah_track.dart';

/// Pluggable origin of surah recordings. An empty list means "no recordings
/// yet" and the reciter page shows "قريباً". Throw only on real failures
/// (network etc.) so the UI can offer a retry.
abstract interface class ReciterAudioSource {
  Future<List<SurahTrack>> loadTracks(Reciter reciter);
}
