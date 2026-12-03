import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/catalog/data/reciter_repository.dart';
import 'features/catalog/data/sources/manifest_audio_source.dart';
import 'features/catalog/data/sources/mp3quran_audio_source.dart';
import 'features/catalog/domain/reciter.dart';
import 'features/player/audio/quran_audio_handler.dart';
import 'features/player/cubit/player_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Speech/music session: pauses on calls, ducks for navigation prompts.
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // Must run once, before runApp, for background + lock-screen controls.
  final handler = await AudioService.init(
    builder: QuranAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.qorraa.quraan.audio',
      androidNotificationChannelName: 'التلاوة',
      androidNotificationOngoing: true,
    ),
  );

  final repository = ReciterRepository(sources: {
    AudioSourceType.mp3quran: Mp3QuranAudioSource(buildMp3QuranDio()),
    AudioSourceType.manifest: ManifestAudioSource(),
  });

  runApp(QuraanApp(handler: handler, repository: repository));
}

class QuraanApp extends StatefulWidget {
  const QuraanApp({super.key, required this.handler, required this.repository});

  final QuranAudioHandler handler;
  final ReciterRepository repository;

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
      child: BlocProvider(
        create: (_) => PlayerCubit(widget.handler),
        child: ScreenUtilInit(
          designSize: const Size(390, 844), // TODO: confirm mobile frame size in Figma
          minTextAdapt: true,
          builder: (_, __) => MaterialApp.router(
            title: kAppName,
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            routerConfig: _router,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      ),
    );
  }
}
