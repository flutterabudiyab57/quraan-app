part of 'quran_radio_cubit.dart';

/// idle: off, paused, or something else is playing.
enum QuranRadioStatus { idle, connecting, playing, error }

/// Pure mapping from the shared player to this station's status, so it can
/// be unit-tested without audio.
QuranRadioStatus quranRadioStatusOf(MediaItem? item, PlaybackState s) {
  if (item?.extras?['stationId'] != QuranRadioStation.id) {
    return QuranRadioStatus.idle;
  }
  switch (s.processingState) {
    case AudioProcessingState.error:
      return QuranRadioStatus.error;
    case AudioProcessingState.loading:
    case AudioProcessingState.buffering:
      return s.playing ? QuranRadioStatus.connecting : QuranRadioStatus.idle;
    default:
      return s.playing ? QuranRadioStatus.playing : QuranRadioStatus.idle;
  }
}
