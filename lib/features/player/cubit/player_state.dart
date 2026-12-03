part of 'player_cubit.dart';

class PlayerState extends Equatable {
  const PlayerState({
    this.item,
    this.mode = PlaybackMode.idle,
    this.playing = false,
    this.buffering = false,
    this.error,
    this.volume = 1.0,
  });

  final MediaItem? item;
  final PlaybackMode mode;
  final bool playing;
  final bool buffering;
  final String? error;
  final double volume;

  bool get isLive => mode == PlaybackMode.live;
  bool get hasItem => item != null;

  /// Extras set when building MediaItems (see media_items.dart).
  String? get reciterId => item?.extras?['reciterId'] as String?;
  int? get surah => item?.extras?['surah'] as int?;

  /// Set for live items that are not a reciter's station (Cairo Quran Radio).
  String? get stationId => item?.extras?['stationId'] as String?;

  PlayerState copyWith({
    MediaItem? item,
    PlaybackMode? mode,
    bool? playing,
    bool? buffering,
    String? error,
    bool clearError = false,
    double? volume,
  }) {
    return PlayerState(
      item: item ?? this.item,
      mode: mode ?? this.mode,
      playing: playing ?? this.playing,
      buffering: buffering ?? this.buffering,
      error: clearError ? null : (error ?? this.error),
      volume: volume ?? this.volume,
    );
  }

  @override
  List<Object?> get props => [item, mode, playing, buffering, error, volume];
}
