import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'دولة القراء'**
  String get appName;

  /// No description provided for @tabReciters.
  ///
  /// In ar, this message translates to:
  /// **'المشايخ'**
  String get tabReciters;

  /// No description provided for @tabLive.
  ///
  /// In ar, this message translates to:
  /// **'البث المباشر'**
  String get tabLive;

  /// No description provided for @tabQuranRadio.
  ///
  /// In ar, this message translates to:
  /// **'إذاعة القرآن'**
  String get tabQuranRadio;

  /// No description provided for @tabSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get tabSettings;

  /// No description provided for @tagline.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات كبار القرّاء المصريين'**
  String get tagline;

  /// No description provided for @radioSlogan.
  ///
  /// In ar, this message translates to:
  /// **'أصوات خالدة .. من بيت الله إلى كل بيت'**
  String get radioSlogan;

  /// No description provided for @onAir.
  ///
  /// In ar, this message translates to:
  /// **'على الهواء'**
  String get onAir;

  /// No description provided for @reciterCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} قرّاء'**
  String reciterCount(int count);

  /// No description provided for @tapToListen.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي شريط لتسمعه.'**
  String get tapToListen;

  /// No description provided for @viewShelf.
  ///
  /// In ar, this message translates to:
  /// **'عرض الرف'**
  String get viewShelf;

  /// No description provided for @viewList.
  ///
  /// In ar, this message translates to:
  /// **'عرض القائمة'**
  String get viewList;

  /// No description provided for @searchReciter.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن قارئ'**
  String get searchReciter;

  /// No description provided for @clearSearch.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get clearSearch;

  /// No description provided for @noReciterFound.
  ///
  /// In ar, this message translates to:
  /// **'مفيش قارئ بالاسم ده'**
  String get noReciterFound;

  /// No description provided for @nowPlaying.
  ///
  /// In ar, this message translates to:
  /// **'يعمل الآن'**
  String get nowPlaying;

  /// No description provided for @hasLiveStation.
  ///
  /// In ar, this message translates to:
  /// **'له بث مباشر'**
  String get hasLiveStation;

  /// No description provided for @tapeOf.
  ///
  /// In ar, this message translates to:
  /// **'شريط {name}'**
  String tapeOf(String name);

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @reciterNumber.
  ///
  /// In ar, this message translates to:
  /// **'القارئ · {order}'**
  String reciterNumber(String order);

  /// No description provided for @onTape.
  ///
  /// In ar, this message translates to:
  /// **'على الشريط'**
  String get onTape;

  /// No description provided for @reciterLive.
  ///
  /// In ar, this message translates to:
  /// **'البث المباشر للشيخ'**
  String get reciterLive;

  /// No description provided for @surahName.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahName(String name);

  /// No description provided for @surah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get surah;

  /// No description provided for @loadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التسجيلات. اتأكد من الإنترنت.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get retry;

  /// No description provided for @comingSoonRecordings.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلات الشيخ قريباً على الرف إن شاء الله.'**
  String get comingSoonRecordings;

  /// No description provided for @previous.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @play.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get pause;

  /// No description provided for @playReciter.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل {name}'**
  String playReciter(String name);

  /// No description provided for @playPause.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل / إيقاف'**
  String get playPause;

  /// No description provided for @volume.
  ///
  /// In ar, this message translates to:
  /// **'الصوت'**
  String get volume;

  /// No description provided for @keyRewind.
  ///
  /// In ar, this message translates to:
  /// **'ترجيع'**
  String get keyRewind;

  /// No description provided for @keyForward.
  ///
  /// In ar, this message translates to:
  /// **'تقديم'**
  String get keyForward;

  /// No description provided for @volumePercent.
  ///
  /// In ar, this message translates to:
  /// **'الصوت {percent}٪'**
  String volumePercent(int percent);

  /// No description provided for @nextReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ التالي'**
  String get nextReciter;

  /// No description provided for @previousReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ السابق'**
  String get previousReciter;

  /// No description provided for @chooseReciter.
  ///
  /// In ar, this message translates to:
  /// **'اختيار القارئ'**
  String get chooseReciter;

  /// No description provided for @fullList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة كاملة'**
  String get fullList;

  /// No description provided for @reciterList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة القراء'**
  String get reciterList;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @stationError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالمحطة، حاول تاني'**
  String get stationError;

  /// No description provided for @live.
  ///
  /// In ar, this message translates to:
  /// **'بث مباشر'**
  String get live;

  /// No description provided for @nowOnAir.
  ///
  /// In ar, this message translates to:
  /// **'الآن يبث'**
  String get nowOnAir;

  /// No description provided for @reciterTitle.
  ///
  /// In ar, this message translates to:
  /// **'القارئ {name}'**
  String reciterTitle(String name);

  /// No description provided for @sheikhTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشيخ {name}'**
  String sheikhTitle(String name);

  /// No description provided for @playbackError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التشغيل'**
  String get playbackError;

  /// No description provided for @wifiOnlyBlocked.
  ///
  /// In ar, this message translates to:
  /// **'التشغيل على الواي فاي بس مفعّل، وانت مش على واي فاي.'**
  String get wifiOnlyBlocked;

  /// No description provided for @quranRadioTitle.
  ///
  /// In ar, this message translates to:
  /// **'إذاعة القرآن الكريم من القاهرة'**
  String get quranRadioTitle;

  /// No description provided for @quranRadioSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بث مباشر على مدار الساعة'**
  String get quranRadioSubtitle;

  /// No description provided for @quranRadioError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالبث. اتأكد من الإنترنت.'**
  String get quranRadioError;

  /// No description provided for @quranRadioDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق غير تابع لإذاعة القرآن الكريم.'**
  String get quranRadioDisclaimer;

  /// No description provided for @notificationChannel.
  ///
  /// In ar, this message translates to:
  /// **'التلاوة'**
  String get notificationChannel;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsTheme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'زي النظام'**
  String get themeSystem;

  /// No description provided for @settingsAudio.
  ///
  /// In ar, this message translates to:
  /// **'الصوت'**
  String get settingsAudio;

  /// No description provided for @sleepTimer.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت النوم'**
  String get sleepTimer;

  /// No description provided for @sleepOff.
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String sleepMinutes(int minutes);

  /// No description provided for @sleepRemaining.
  ///
  /// In ar, this message translates to:
  /// **'هيقف بعد {minutes} دقيقة'**
  String sleepRemaining(int minutes);

  /// No description provided for @sleepCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المؤقت'**
  String get sleepCancel;

  /// No description provided for @wifiOnly.
  ///
  /// In ar, this message translates to:
  /// **'شغّل على الواي فاي بس'**
  String get wifiOnly;

  /// No description provided for @wifiOnlyHint.
  ///
  /// In ar, this message translates to:
  /// **'عشان توفّر باقة الموبايل'**
  String get wifiOnlyHint;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In ar, this message translates to:
  /// **'دولة القراء بيجمع تلاوات كبار القرّاء المصريين في مكان واحد: رف شرايط لكل شيخ، وراديو لبث المشايخ على مدار الساعة، وإذاعة القرآن الكريم من القاهرة.'**
  String get aboutBody;

  /// No description provided for @aboutIllustrations.
  ///
  /// In ar, this message translates to:
  /// **'الرسوم تخيّل فنّي للمشايخ، وليست صوراً حقيقية.'**
  String get aboutIllustrations;

  /// No description provided for @aboutAudioSources.
  ///
  /// In ar, this message translates to:
  /// **'التسجيلات من mp3quran.net، والبث المباشر من مصادره. التطبيق غير تابع لأي إذاعة.'**
  String get aboutAudioSources;

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String version(String version);

  /// No description provided for @expandedMinimize.
  ///
  /// In ar, this message translates to:
  /// **'تصغير'**
  String get expandedMinimize;

  /// No description provided for @openReciterPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة القارئ'**
  String get openReciterPage;

  /// No description provided for @openStation.
  ///
  /// In ar, this message translates to:
  /// **'افتح المحطة'**
  String get openStation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
