import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'core/network/wifi_policy.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/catalog/data/reciter_repository.dart';
import 'features/catalog/data/sources/manifest_audio_source.dart';
import 'features/catalog/data/sources/mp3quran_audio_source.dart';
import 'features/catalog/domain/reciter.dart';
import 'features/player/audio/media_items.dart';
import 'features/player/audio/quran_audio_handler.dart';
import 'features/player/cubit/player_cubit.dart';
import 'features/player/cubit/sleep_timer_cubit.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/data/settings_repository.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read before runApp so the first frame has the saved language/theme.
  final settings = SettingsRepository(await SharedPreferences.getInstance());

  // Speech/music session: pauses on calls, ducks for navigation prompts.
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // Must run once, before runApp, for background + lock-screen controls.
  final handler = await AudioService.init(
    builder: QuranAudioHandler.new,
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.qorraa.quraan.audio',
      androidNotificationChannelName:
          lookupAppLocalizations(settings.locale).notificationChannel,
      androidNotificationOngoing: true,
    ),
  );

  final repository = ReciterRepository(sources: {
    AudioSourceType.mp3quran: Mp3QuranAudioSource(buildMp3QuranDio()),
    AudioSourceType.manifest: ManifestAudioSource(),
  });

  final settingsCubit = SettingsCubit(settings);
  // Lock-screen text follows the app language (see media_items.dart).
  mediaLanguage = settingsCubit.state.locale.languageCode;
  settingsCubit.stream
      .listen((s) => mediaLanguage = s.locale.languageCode);
  WifiPolicy(
    handler: handler,
    wifiOnly: () => settingsCubit.state.wifiOnly,
  ).attach();

  runApp(QuraanApp(
    handler: handler,
    repository: repository,
    settingsCubit: settingsCubit,
  ));
}

class QuraanApp extends StatefulWidget {
  const QuraanApp({
    super.key,
    required this.handler,
    required this.repository,
    required this.settingsCubit,
  });

  final QuranAudioHandler handler;
  final ReciterRepository repository;
  final SettingsCubit settingsCubit;

  @override
  State<QuraanApp> createState() => _QuraanAppState();
}

class _QuraanAppState extends State<QuraanApp> {
  // Created once; rebuilding QuraanApp must not reset navigation.
  late final _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: widget.repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => PlayerCubit(widget.handler)),
          BlocProvider(create: (_) => SleepTimerCubit(widget.handler)),
          BlocProvider.value(value: widget.settingsCubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844), // TODO: confirm mobile frame size in Figma
          minTextAdapt: true,
          builder: (_, __) => BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) => MaterialApp.router(
              onGenerateTitle: (context) => context.l10n.appName,
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(),
              darkTheme: buildDarkTheme(),
              themeMode: settings.themeMode,
              routerConfig: _router,
              // Directionality (RTL/LTR) follows the locale automatically.
              locale: settings.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
            ),
          ),
        ),
      ),
    );
  }
}
