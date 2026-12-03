import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/reciter.dart';
import '../../domain/surah_track.dart';
import 'reciter_audio_source.dart';

/// Recordings listed in a JSON manifest we control:
/// `assets/audio_manifests/<reciterId>.json`
/// ```json
/// { "tracks": [ { "surah": 94, "url": "https://...", "label": "..." } ] }
/// ```
/// Missing file => empty list => "قريباً".
///
/// Later: swap [_load] to read from Firebase (Remote Config / Storage) so
/// recordings can be added without an app release, once we have permission
/// to host them.
class ManifestAudioSource implements ReciterAudioSource {
  ManifestAudioSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<SurahTrack>> loadTracks(Reciter reciter) async {
    final raw = await _load(reciter.id);
    if (raw == null) return const [];
    final tracks = (jsonDecode(raw)['tracks'] as List?) ?? const [];
    return [
      for (final t in tracks.cast<Map<String, dynamic>>())
        SurahTrack(
          reciterId: reciter.id,
          surah: t['surah'] as int,
          url: t['url'] as String,
          label: t['label'] as String?,
        ),
    ]..sort((a, b) => a.surah.compareTo(b.surah));
  }

  Future<String?> _load(String reciterId) async {
    try {
      return await _bundle.loadString('assets/audio_manifests/$reciterId.json');
    } catch (_) {
      return null; // no manifest yet (asset missing)
    }
  }
}
