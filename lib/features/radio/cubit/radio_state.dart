part of 'radio_cubit.dart';

class RadioState extends Equatable {
  const RadioState({required this.stations, this.index = 0});

  final List<Reciter> stations;

  /// Station under the dial needle (selected), not necessarily playing.
  final int index;

  Reciter get current => stations[index];

  RadioState copyWith({int? index}) =>
      RadioState(stations: stations, index: index ?? this.index);

  @override
  List<Object?> get props => [stations, index];
}
