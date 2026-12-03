import 'package:audio_service/audio_service.dart';
import 'package:flutter/widgets.dart';

import '../../catalog/domain/reciter.dart';
import '../../catalog/domain/surah_names.dart';
import '../../catalog/domain/surah_track.dart';
import '../../quran_radio/data/quran_radio_station.dart';
import '../../../l10n/app_localizations.dart';

/// Language for lock-screen / notification text. Cubits build MediaItems
/// without a BuildContext, so main() keeps this in sync with SettingsCubit.
String mediaLanguage = 'ar';

AppLocalizations get _l10n => lookupAppLocalizations(Locale(mediaLanguage));

/// Builds the MediaItems the handler plays. `id` is the audio URL; extras
/// let the UI map a playing item back to a reciter/surah.
MediaItem stationItem(Reciter r) => MediaItem(
      id: r.radioUrl!,
      title: _l10n.sheikhTitle(r.displayName(mediaLanguage)),
      artist: _l10n.live,
      album: _l10n.appName,
      extras: {'reciterId': r.id, 'live': true},
      // artUri needs a file/http URI, not an asset path. TODO: copy the
      // reciter image to a temp file or host it, then set artUri.
    );

MediaItem trackItem(Reciter r, SurahTrack t) => MediaItem(
      id: t.url,
      title: _l10n.surahName(surahName(t.surah, mediaLanguage)),
      artist: r.displayName(mediaLanguage),
      album: _l10n.appName,
      extras: {'reciterId': r.id, 'surah': t.surah, 'live': false},
    );

/// Cairo Quran Radio. `stationId` (not `reciterId`) in extras, so the reciter
/// radio never mistakes it for one of its stations.
MediaItem quranRadioItem() => MediaItem(
      id: QuranRadioStation.streamUrl,
      title: _l10n.quranRadioTitle,
      artist: _l10n.live,
      album: _l10n.appName,
      extras: const {'stationId': QuranRadioStation.id, 'live': true},
    );
