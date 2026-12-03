part of 'reciter_cubit.dart';

enum ReciterStatus { loading, ready, comingSoon, error }

class ReciterState extends Equatable {
  const ReciterState({
    required this.reciter,
    this.status = ReciterStatus.loading,
    this.tracks = const [],
  });

  final Reciter reciter;
  final ReciterStatus status;
  final List<SurahTrack> tracks;

  ReciterState copyWith({ReciterStatus? status, List<SurahTrack>? tracks}) =>
      ReciterState(
        reciter: reciter,
        status: status ?? this.status,
        tracks: tracks ?? this.tracks,
      );

  @override
  List<Object?> get props => [reciter, status, tracks];
}
