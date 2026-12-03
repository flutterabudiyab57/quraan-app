import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/player/audio/quran_audio_handler.dart';

/// "Wi-Fi only" (Settings): blocks new streams off Wi-Fi, and pauses the
/// current one when the phone drops from Wi-Fi to mobile data.
/// Ethernet counts as Wi-Fi (no data plan involved).
class WifiPolicy {
  WifiPolicy({
    required QuranAudioHandler handler,
    required bool Function() wifiOnly,
    Connectivity? connectivity,
  })  : _handler = handler,
        _wifiOnly = wifiOnly,
        _connectivity = connectivity ?? Connectivity();

  final QuranAudioHandler _handler;
  final bool Function() _wifiOnly;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  static bool isUnmetered(List<ConnectivityResult> r) =>
      r.contains(ConnectivityResult.wifi) ||
      r.contains(ConnectivityResult.ethernet);

  void attach() {
    _handler.streamAllowed = () async =>
        !_wifiOnly() || isUnmetered(await _connectivity.checkConnectivity());
    _sub = _connectivity.onConnectivityChanged.listen((r) {
      if (_wifiOnly() && !isUnmetered(r)) _handler.blockForWifiOnly();
    });
  }

  Future<void> dispose() async => _sub?.cancel();
}
