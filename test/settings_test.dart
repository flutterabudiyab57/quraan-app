import 'package:audio_service/audio_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/core/network/wifi_policy.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/player/audio/media_items.dart';
import 'package:quraan/features/player/audio/quran_audio_handler.dart';
import 'package:quraan/features/player/cubit/sleep_timer_cubit.dart';
import 'package:quraan/features/settings/cubit/settings_cubit.dart';
import 'package:quraan/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_audio_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsCubit', () {
    test('defaults: Arabic, system theme, Wi-Fi only off', () async {
      SharedPreferences.setMockInitialValues({});
      final c = SettingsCubit(SettingsRepository(await SharedPreferences.getInstance()));
      expect(c.state.locale, const Locale('ar'));
      expect(c.state.themeMode, ThemeMode.system);
      expect(c.state.wifiOnly, isFalse);
    });

    test('changes are saved and restored on the next launch', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = SettingsCubit(SettingsRepository(prefs));
      await c.setLocale(const Locale('en'));
      await c.setThemeMode(ThemeMode.dark);
      await c.setWifiOnly(true);

      final again = SettingsCubit(SettingsRepository(prefs));
      expect(again.state.locale, const Locale('en'));
      expect(again.state.themeMode, ThemeMode.dark);
      expect(again.state.wifiOnly, isTrue);
    });

    test('a corrupt theme value falls back to system', () async {
      SharedPreferences.setMockInitialValues({'settings.themeMode': 'neon'});
      final c = SettingsCubit(SettingsRepository(await SharedPreferences.getInstance()));
      expect(c.state.themeMode, ThemeMode.system);
    });
  });

  group('SleepTimerCubit', () {
    test('pauses playback when the time is up, then turns off', () {
      fakeAsync((async) {
        final h = FakeAudioHandler();
        var now = DateTime(2026);
        final t = SleepTimerCubit(h, now: () => now);
        t.start(15);
        expect(t.minutesLeft(), 15);
        now = now.add(const Duration(minutes: 14, seconds: 1));
        async.elapse(const Duration(minutes: 14, seconds: 1));
        expect(t.minutesLeft(), 1);
        expect(h.calls, isNot(contains('pause')));
        async.elapse(const Duration(minutes: 1));
        expect(h.calls, contains('pause'));
        expect(t.state, isNull);
      });
    });

    test('cancel and restart replace the old timer', () {
      fakeAsync((async) {
        final h = FakeAudioHandler();
        final t = SleepTimerCubit(h);
        t.start(15);
        t.start(60);
        async.elapse(const Duration(minutes: 30));
        expect(h.calls, isNot(contains('pause')));
        t.cancel();
        async.elapse(const Duration(hours: 2));
        expect(h.calls, isNot(contains('pause')));
        expect(t.state, isNull);
      });
    });
  });

  group('Wi-Fi only', () {
    test('Wi-Fi and Ethernet are unmetered; mobile and none are not', () {
      expect(WifiPolicy.isUnmetered([ConnectivityResult.wifi]), isTrue);
      expect(WifiPolicy.isUnmetered([ConnectivityResult.ethernet]), isTrue);
      expect(WifiPolicy.isUnmetered([ConnectivityResult.mobile]), isFalse);
      expect(WifiPolicy.isUnmetered([ConnectivityResult.none]), isFalse);
      expect(
          WifiPolicy.isUnmetered(
              [ConnectivityResult.mobile, ConnectivityResult.wifi]),
          isTrue);
    });

    test('the real handler refuses to stream when not allowed', () async {
      final h = QuranAudioHandler()..streamAllowed = () async => false;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await h.playStations([stationItem(kRadioStations.first)], 0);
      // The refused station still shows, with the Wi-Fi only error code.
      expect(h.mediaItem.value?.extras?['reciterId'], kRadioStations.first.id);
      expect(h.playbackState.value.processingState, AudioProcessingState.error);
      expect(h.playbackState.value.errorMessage, WifiOnlyBlocked.code);
      expect(h.playbackState.value.playing, isFalse);
    });
  });
}
