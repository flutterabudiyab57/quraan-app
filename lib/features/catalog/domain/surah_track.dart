import 'package:equatable/equatable.dart';

/// One playable surah recording of a reciter.
class SurahTrack extends Equatable {
  const SurahTrack({
    required this.reciterId,
    required this.surah,
    required this.url,
    this.label,
  });

  final String reciterId;

  /// 1..114
  final int surah;
  final String url;

  /// Optional extra label, e.g. "مقطع قصير" or "تسجيل 1967".
  final String? label;

  @override
  List<Object?> get props => [reciterId, surah, url];
}
