import '../../../l10n/app_localizations.dart';
import '../audio/quran_audio_handler.dart';

/// PlayerState.error holds a code or a raw exception message. Users get
/// one of two localized sentences, never the raw text.
String playerErrorText(AppLocalizations l10n, String error) =>
    error == WifiOnlyBlocked.code ? l10n.wifiOnlyBlocked : l10n.playbackError;
