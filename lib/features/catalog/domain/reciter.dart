import 'package:equatable/equatable.dart';

/// Where a reciter's surah recordings come from.
/// - [mp3quran]: resolved live from mp3quran /reciters.
/// - [manifest]: a JSON file we own (assets now, Firebase later) mapping
///   surah -> url. Used for reciters with no API (Shuaisha, Behairy, ...).
enum AudioSourceType { mp3quran, manifest }

class Reciter extends Equatable {
  const Reciter({
    required this.id,
    required this.order,
    required this.name,
    required this.nameEn,
    required this.tagline,
    this.taglineEn = '',
    required this.born,
    required this.died,
    required this.sourceType,
    this.mp3quranId,
    this.mp3quranNameMatch,
    this.radioUrl,
  });

  /// Stable slug used in routes and asset names, e.g. `minshawi`.
  final String id;

  /// Position on the shelf (1..10), ordered by birth year like the design.
  final int order;
  final String name;
  final String tagline;

  /// English UI (phase 5). Arabic stays the primary/search name.
  final String nameEn;
  final String taglineEn;

  /// Name/tagline for the current UI language.
  String displayName(String languageCode) =>
      languageCode == 'ar' ? name : nameEn;
  String displayTagline(String languageCode) =>
      languageCode == 'ar' ? tagline : taglineEn;
  final int born;
  final int died;
  final AudioSourceType sourceType;

  /// mp3quran reciter id when confirmed. If null, the source falls back to
  /// matching [mp3quranNameMatch] against the reciter name.
  final int? mp3quranId;
  final String? mp3quranNameMatch;

  /// 24h live stream. Null => not shown on the radio dial (shelf only).
  final String? radioUrl;

  bool get hasRadio => radioUrl != null;
  String get imageAsset => 'assets/images/reciters/$id.png';
  String get orderLabel => order.toString().padLeft(2, '0');

  @override
  List<Object?> get props => [id];
}
