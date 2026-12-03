import 'package:audio_service/audio_service.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/domain/surah_names.dart';
import '../../catalog/domain/surah_track.dart';
import '../../quran_radio/data/quran_radio_station.dart';

/// Builds the MediaItems the handler plays. `id` is the audio URL; extras
/// let the UI map a playing item back to a reciter/surah.
MediaItem stationItem(Reciter r) => MediaItem(
      id: r.radioUrl!,
      title: 'الشيخ ${r.name}',
      artist: 'بث مباشر',
      album: kAppName,
      extras: {'reciterId': r.id, 'live': true},
      // artUri needs a file/http URI, not an asset path. TODO: copy the
      // reciter image to a temp file or host it, then set artUri.
    );

MediaItem trackItem(Reciter r, SurahTrack t) => MediaItem(
      id: t.url,
      title: 'سورة ${surahName(t.surah)}',
      artist: r.name,
      album: kAppName,
      extras: {'reciterId': r.id, 'surah': t.surah, 'live': false},
    );

/// Cairo Quran Radio. `stationId` (not `reciterId`) in extras, so the reciter
/// radio never mistakes it for one of its stations.
MediaItem quranRadioItem({required String title, required String artist}) =>
    MediaItem(
      id: QuranRadioStation.streamUrl,
      title: title,
      artist: artist,
      album: kAppName,
      extras: const {'stationId': QuranRadioStation.id, 'live': true},
    );
