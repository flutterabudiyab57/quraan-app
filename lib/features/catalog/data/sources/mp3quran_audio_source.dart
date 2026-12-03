import 'package:dio/dio.dart';

import '../../domain/reciter.dart';
import '../../domain/surah_track.dart';
import 'reciter_audio_source.dart';

/// Reads recordings from mp3quran v3 `/reciters`.
///
/// Why fetch the full list once: two reciters (Refaat, Abdel Basit) have no
/// confirmed id, so we match by name. One request (~50 KB) is cached for the
/// app session and serves every reciter.
class Mp3QuranAudioSource implements ReciterAudioSource {
  Mp3QuranAudioSource(this._dio);

  final Dio _dio;
  Future<List<Map<String, dynamic>>>? _all;

  Future<List<Map<String, dynamic>>> _fetchAll() {
    return _all ??= _dio.get<Map<String, dynamic>>('reciters').then((res) {
      final list = (res.data?['reciters'] as List?) ?? const [];
      return list.cast<Map<String, dynamic>>();
    }).catchError((Object e) {
      _all = null; // allow retry after a failure
      throw e;
    });
  }

  @override
  Future<List<SurahTrack>> loadTracks(Reciter reciter) async {
    final all = await _fetchAll();
    final json = _find(all, reciter);
    if (json == null) return const [];

    final moshaf = _pickMoshaf((json['moshaf'] as List?) ?? const []);
    if (moshaf == null) return const [];

    final server = moshaf['server'] as String;
    final surahs = (moshaf['surah_list'] as String? ?? '')
        .split(',')
        .map((s) => int.tryParse(s.trim()))
        .whereType<int>()
        .where((n) => n >= 1 && n <= 114)
        .toList()
      ..sort();

    return [
      for (final n in surahs)
        SurahTrack(
          reciterId: reciter.id,
          surah: n,
          // Pattern not in the docs; verified for minshawi/r1 only.
          url: '$server${n.toString().padLeft(3, '0')}.mp3',
        ),
    ];
  }

  Map<String, dynamic>? _find(List<Map<String, dynamic>> all, Reciter r) {
    if (r.mp3quranId != null) {
      for (final j in all) {
        if (j['id'] == r.mp3quranId) return j;
      }
    }
    final match = r.mp3quranNameMatch;
    if (match != null) {
      String norm(String s) => s.replaceAll(' ', '');
      for (final j in all) {
        if (norm(j['name'] as String? ?? '').contains(norm(match))) return j;
      }
    }
    return null;
  }

  /// Prefer Hafs murattal (rewaya_id 1, name has "مرتل"), else Hafs, else
  /// the moshaf with the most surahs.
  Map<String, dynamic>? _pickMoshaf(List<dynamic> raw) {
    final list = raw.cast<Map<String, dynamic>>();
    if (list.isEmpty) return null;
    final hafs = list.where((m) => m['rewaya_id'] == 1).toList();
    final murattal =
        hafs.where((m) => (m['name'] as String? ?? '').contains('مرتل'));
    if (murattal.isNotEmpty) return murattal.first;
    final pool = hafs.isNotEmpty ? hafs : list;
    pool.sort((a, b) =>
        ((b['surah_total'] as int?) ?? 0).compareTo((a['surah_total'] as int?) ?? 0));
    return pool.first;
  }
}
