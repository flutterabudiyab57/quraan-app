// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dawlet El-Qorraa';

  @override
  String get tabReciters => 'Reciters';

  @override
  String get tabLive => 'Live';

  @override
  String get tabQuranRadio => 'Quran Radio';

  @override
  String get tabSettings => 'Settings';

  @override
  String get tagline => 'Recitations of Egypt\'s great reciters';

  @override
  String get radioSlogan => 'Timeless voices, from God\'s house to every home';

  @override
  String get onAir => 'On air';

  @override
  String reciterCount(int count) {
    return '$count reciters';
  }

  @override
  String get tapToListen => 'Tap any tape to listen.';

  @override
  String get viewShelf => 'Shelf view';

  @override
  String get viewList => 'List view';

  @override
  String get searchReciter => 'Search reciters';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noReciterFound => 'No reciter matches that name';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get hasLiveStation => 'Has a live station';

  @override
  String tapeOf(String name) {
    return '$name tape';
  }

  @override
  String get back => 'Back';

  @override
  String reciterNumber(String order) {
    return 'Reciter · $order';
  }

  @override
  String get onTape => 'On tape';

  @override
  String get reciterLive => 'Reciter\'s live station';

  @override
  String surahName(String name) {
    return 'Surah $name';
  }

  @override
  String get surah => 'Surah';

  @override
  String get loadError => 'Couldn\'t load recordings. Check your connection.';

  @override
  String get retry => 'Try again';

  @override
  String get comingSoonRecordings =>
      'This reciter\'s recordings are coming soon.';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String playReciter(String name) {
    return 'Play $name';
  }

  @override
  String get playPause => 'Play / pause';

  @override
  String get volume => 'Volume';

  @override
  String get volumeDown => 'Volume down';

  @override
  String get volumeUp => 'Volume up';

  @override
  String volumePercent(int percent) {
    return 'Volume $percent%';
  }

  @override
  String get nextReciter => 'Next reciter';

  @override
  String get previousReciter => 'Previous reciter';

  @override
  String get chooseReciter => 'Choose reciter';

  @override
  String get fullList => 'Full list';

  @override
  String get reciterList => 'Reciters';

  @override
  String get close => 'Close';

  @override
  String get stationError => 'Couldn\'t reach the station, try again';

  @override
  String get live => 'Live';

  @override
  String get nowOnAir => 'Now playing';

  @override
  String reciterTitle(String name) {
    return '$name';
  }

  @override
  String sheikhTitle(String name) {
    return 'Sheikh $name';
  }

  @override
  String get playbackError => 'Playback failed';

  @override
  String get wifiOnlyBlocked => 'Wi-Fi only is on and you\'re not on Wi-Fi.';

  @override
  String get quranRadioTitle => 'Holy Quran Radio, Cairo';

  @override
  String get quranRadioSubtitle => 'Live around the clock';

  @override
  String get quranRadioError =>
      'Couldn\'t connect to the stream. Check your connection.';

  @override
  String get quranRadioDisclaimer =>
      'This app is not affiliated with the Holy Quran Radio.';

  @override
  String get notificationChannel => 'Recitation';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsAudio => 'Audio';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepOff => 'Off';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String sleepRemaining(int minutes) {
    return 'Stops in $minutes min';
  }

  @override
  String get sleepCancel => 'Cancel timer';

  @override
  String get wifiOnly => 'Stream on Wi-Fi only';

  @override
  String get wifiOnlyHint => 'Saves mobile data';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Dawlet El-Qorraa brings the recitations of Egypt\'s great reciters together: a tape shelf for each sheikh, a radio of reciters live around the clock, and the Holy Quran Radio from Cairo.';

  @override
  String get aboutIllustrations =>
      'The portraits are artistic illustrations, not real photos.';

  @override
  String get aboutAudioSources =>
      'Recordings from mp3quran.net; live streams from their sources. The app is not affiliated with any station.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get expandedMinimize => 'Minimize';

  @override
  String get openReciterPage => 'Reciter page';

  @override
  String get openStation => 'Open station';
}
