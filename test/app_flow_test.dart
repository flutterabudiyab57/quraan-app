// End-to-end flows through the real app widget (router, tabs, cubits, l10n)
// with a fake audio handler and a fake recordings source. Covers what the
// user does on every tab; real audio and network are checked on a device.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciter_repository.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/catalog/data/sources/reciter_audio_source.dart';
import 'package:quraan/features/catalog/domain/reciter.dart';
import 'package:quraan/features/catalog/domain/surah_track.dart';
import 'package:quraan/features/player/widgets/expanded_player.dart';
import 'package:quraan/features/player/widgets/mini_player.dart';
import 'package:quraan/features/quran_radio/data/quran_radio_station.dart';
import 'package:quraan/features/radio/view/radio_screen.dart';
import 'package:quraan/features/radio/widgets/radio_controls.dart';
import 'package:quraan/features/reciter/view/reciter_screen.dart';
import 'package:quraan/features/reciter/widgets/surah_tile.dart';
import 'package:quraan/features/settings/cubit/settings_cubit.dart';
import 'package:quraan/features/settings/data/settings_repository.dart';
import 'package:quraan/features/shelf/widgets/reciter_tile.dart';
import 'package:quraan/features/shelf/widgets/tape_card.dart';
import 'package:quraan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_audio_handler.dart';

/// Three surahs for anyone on mp3quran; nothing ("coming soon") otherwise.
class _FakeSource implements ReciterAudioSource {
  @override
  Future<List<SurahTrack>> loadTracks(Reciter r) async => [
        for (final s in [1, 18, 36])
          SurahTrack(reciterId: r.id, surah: s, url: 'https://x/${r.id}/$s.mp3'),
      ];
}

class _EmptySource implements ReciterAudioSource {
  @override
  Future<List<SurahTrack>> loadTracks(Reciter r) async => const [];
}

late FakeAudioHandler handler;
late SettingsCubit settings;

Future<void> _launch(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  settings = SettingsCubit(SettingsRepository(await SharedPreferences.getInstance()));
  handler = FakeAudioHandler();
  await tester.pumpWidget(QuraanApp(
    handler: handler,
    repository: ReciterRepository(sources: {
      AudioSourceType.mp3quran: _FakeSource(),
      AudioSourceType.manifest: _EmptySource(),
    }),
    settingsCubit: settings,
  ));
  await tester.pumpAndSettle();
}

/// The mini player's wave animates while playing, so pumpAndSettle would
/// never return: pump a fixed time instead.
Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Opens a reciter page the way a user finds one off-screen: list + search.
Future<void> _openReciter(WidgetTester tester, Reciter r) async {
  final listToggle = find.byIcon(Icons.view_list);
  if (listToggle.evaluate().isNotEmpty) {
    await tester.tap(listToggle);
    await _pump(tester);
  }
  await tester.enterText(find.byType(TextField), r.name);
  await _pump(tester);
  await tester.tap(find.byType(ReciterTile));
  await _pump(tester);
  expect(find.byType(ReciterScreen), findsOneWidget);
}

/// Surahs sit below the portrait: scroll to the first one, then tap it.
Future<void> _playFirstSurah(WidgetTester tester) async {
  final tile = find.byType(SurahTile).first;
  await tester.ensureVisible(tile);
  await _pump(tester);
  await tester.tap(tile);
  await _pump(tester);
}

Future<void> _tab(WidgetTester tester, IconData icon) async {
  await tester.tap(find.byIcon(icon));
  await _pump(tester);
}

void main() {
  testWidgets('reciters: shelf → list → search → reciter page → play surah',
      (tester) async {
    await _launch(tester);
    expect(find.byType(TapeCard), findsWidgets);
    expect(Directionality.of(tester.element(find.byType(TapeCard).first)),
        TextDirection.rtl);
    expect(find.byType(MiniPlayer), findsOneWidget);
    expect(find.text('الآن يبث'), findsNothing); // hidden until playback

    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    expect(find.byType(ReciterTile), findsWidgets);
    await tester.enterText(find.byType(TextField), 'الحصري');
    await tester.pumpAndSettle();
    expect(find.byType(ReciterTile), findsOneWidget);

    await tester.tap(find.byType(ReciterTile));
    await tester.pumpAndSettle();
    expect(find.byType(ReciterScreen), findsOneWidget);
    expect(find.byType(SurahTile), findsWidgets);

    await _playFirstSurah(tester);
    expect(handler.calls.last, 'playTracks:0');
    expect(find.text('الآن يبث'), findsOneWidget);

    // Back returns to the list with the query kept.
    // Scroll back to the top, where the back button is.
    await tester.drag(find.byType(ReciterScreen), const Offset(0, 3000));
    await _pump(tester);
    await tester.tap(find.byTooltip('رجوع'));
    await _pump(tester);
    expect(find.byType(ReciterTile), findsOneWidget);
  });

  testWidgets('a reciter without recordings shows "coming soon"', (tester) async {
    await _launch(tester);
    final manifestOnly =
        kReciters.firstWhere((r) => r.sourceType == AudioSourceType.manifest);
    await _openReciter(tester, manifestOnly);
    expect(find.text('تسجيلات الشيخ قريباً على الرف إن شاء الله.'), findsOneWidget);
    expect(find.text('البث المباشر للشيخ'), findsNothing); // no station
  });

  testWidgets('mini player → expanded player → reciter page; minimize',
      (tester) async {
    await _launch(tester);
    final r = kRadioStations.first;
    await _openReciter(tester, r);
    await _playFirstSurah(tester);

    // Go to another tab, then use the mini player to come back.
    await _tab(tester, Icons.settings_outlined);
    await tester.tap(find.text('الآن يبث'));
    await _pump(tester);
    expect(find.byType(ExpandedPlayer), findsOneWidget);
    expect(find.text('صفحة القارئ'), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(ExpandedPlayer), matching: find.byIcon(Icons.pause)));
    await _pump(tester);
    expect(handler.calls.last, 'pause');

    await tester.tap(find.text('تصغير'));
    await _pump(tester);
    expect(find.byType(ExpandedPlayer), findsNothing);

    await tester.tap(find.text('الآن يبث'));
    await _pump(tester);
    await tester.tap(find.text('صفحة القارئ'));
    await _pump(tester);
    expect(find.byType(ExpandedPlayer), findsNothing);
    expect(find.byType(ReciterScreen), findsOneWidget);
  });

  testWidgets('live tab: play a station, keep playing across tabs',
      (tester) async {
    await _launch(tester);
    await _tab(tester, Icons.radio_outlined);
    expect(find.byType(RadioScreen), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(RadioControls), matching: find.byIcon(Icons.play_arrow)));
    await _pump(tester);
    expect(handler.calls.last, 'playStations:${kRadioStations.first.radioUrl}');

    await _tab(tester, Icons.library_music_outlined);
    expect(handler.calls.where((c) => c == 'pause'), isEmpty);
    expect(find.text('الآن يبث'), findsOneWidget);
  });

  testWidgets('reciter page → "reciter live" opens the live tab on his station',
      (tester) async {
    await _launch(tester);
    final r = kRadioStations[2];
    await _openReciter(tester, r);
    await tester.tap(find.text('البث المباشر للشيخ'));
    await _pump(tester);
    expect(find.byType(RadioScreen), findsOneWidget);
    expect(handler.calls.last, 'playStations:${r.radioUrl}');
  });

  testWidgets('Quran radio tab: play, then mini player opens the station tab',
      (tester) async {
    await _launch(tester);
    await _tab(tester, Icons.cell_tower_outlined);
    expect(find.text('إذاعة القرآن الكريم من القاهرة'), findsWidgets);
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await _pump(tester);
    expect(handler.calls.last, 'playStations:${QuranRadioStation.streamUrl}');

    // The reciter radio must not show Cairo's state as one of its stations.
    await _tab(tester, Icons.radio_outlined);
    expect(find.text('تعذّر الاتصال بالمحطة، حاول تاني'), findsNothing);

    await tester.tap(find.text('الآن يبث'));
    await _pump(tester);
    await tester.tap(find.text('افتح المحطة'));
    await _pump(tester);
    expect(find.text('التطبيق غير تابع لإذاعة القرآن الكريم.'), findsOneWidget);
  });

  testWidgets('settings: English flips to LTR, dark theme, about page',
      (tester) async {
    await _launch(tester);
    await _tab(tester, Icons.settings_outlined);

    await tester.tap(find.text('English'));
    await _pump(tester);
    expect(find.text('Reciters'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('Language'))),
        TextDirection.ltr);

    await tester.tap(find.text('Dark'));
    await _pump(tester);
    expect(Theme.of(tester.element(find.text('Language'))).brightness,
        Brightness.dark);

    await tester.tap(find.text('About'));
    await _pump(tester);
    expect(find.text('The portraits are artistic illustrations, not real photos.'),
        findsOneWidget);

    // Saved: the next launch starts in English + dark.
    expect(settings.state.locale.languageCode, 'en');
    expect(settings.state.themeMode, ThemeMode.dark);
  });

  testWidgets('starts in the saved language', (tester) async {
    await _launch(tester, prefs: {'settings.locale': 'en'});
    expect(find.text('Recitations of Egypt\'s great reciters'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(TapeCard).first)),
        TextDirection.ltr);
  });

  testWidgets('sleep timer can be set and cancelled from settings',
      (tester) async {
    await _launch(tester);
    await _tab(tester, Icons.settings_outlined);
    await tester.tap(find.text('30 دقيقة'));
    await _pump(tester);
    expect(find.text('هيقف بعد 30 دقيقة'), findsOneWidget);
    await tester.tap(find.text('مقفول'));
    await _pump(tester);
    expect(find.textContaining('هيقف بعد'), findsNothing);
  });

  for (final lang in ['ar', 'en']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('every tab renders without errors ($lang, $theme)',
          (tester) async {
        await _launch(tester,
            prefs: {'settings.locale': lang, 'settings.themeMode': theme});
        for (final icon in [
          Icons.radio_outlined,
          Icons.cell_tower_outlined,
          Icons.settings_outlined,
          Icons.library_music_outlined,
        ]) {
          await _tab(tester, icon);
          expect(tester.takeException(), isNull);
        }
        // List view + a reciter page, too.
        await tester.tap(find.byIcon(Icons.view_list));
        await _pump(tester);
        await tester.tap(find.byType(ReciterTile).first);
        await _pump(tester);
        expect(find.byType(ReciterScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
