import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quraan/l10n/l10n.dart';

/// Minimal app shell for widget tests: screenutil + localizations.
/// Arabic (RTL) by default, like the real app.
Widget testApp(Widget home, {Locale locale = const Locale('ar')}) =>
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: home),
      ),
    );
