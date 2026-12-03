// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'دولة القراء';

  @override
  String get tabReciters => 'المشايخ';

  @override
  String get tabLive => 'البث المباشر';

  @override
  String get tabQuranRadio => 'إذاعة القرآن';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get tagline => 'تلاوات كبار القرّاء المصريين';

  @override
  String get radioSlogan => 'أصوات خالدة .. من بيت الله إلى كل بيت';

  @override
  String get onAir => 'على الهواء';

  @override
  String reciterCount(int count) {
    return '$count قرّاء';
  }

  @override
  String get tapToListen => 'اضغط على أي شريط لتسمعه.';

  @override
  String get viewShelf => 'عرض الرف';

  @override
  String get viewList => 'عرض القائمة';

  @override
  String get searchReciter => 'ابحث عن قارئ';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get noReciterFound => 'مفيش قارئ بالاسم ده';

  @override
  String get nowPlaying => 'يعمل الآن';

  @override
  String get hasLiveStation => 'له بث مباشر';

  @override
  String tapeOf(String name) {
    return 'شريط $name';
  }

  @override
  String get back => 'رجوع';

  @override
  String reciterNumber(String order) {
    return 'القارئ · $order';
  }

  @override
  String get onTape => 'على الشريط';

  @override
  String get reciterLive => 'البث المباشر للشيخ';

  @override
  String surahName(String name) {
    return 'سورة $name';
  }

  @override
  String get surah => 'سورة';

  @override
  String get loadError => 'تعذّر تحميل التسجيلات. اتأكد من الإنترنت.';

  @override
  String get retry => 'حاول تاني';

  @override
  String get comingSoonRecordings =>
      'تسجيلات الشيخ قريباً على الرف إن شاء الله.';

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف';

  @override
  String playReciter(String name) {
    return 'تشغيل $name';
  }

  @override
  String get playPause => 'تشغيل / إيقاف';

  @override
  String get volume => 'الصوت';

  @override
  String get keyRewind => 'ترجيع';

  @override
  String get keyForward => 'تقديم';

  @override
  String volumePercent(int percent) {
    return 'الصوت $percent٪';
  }

  @override
  String get nextReciter => 'القارئ التالي';

  @override
  String get previousReciter => 'القارئ السابق';

  @override
  String get chooseReciter => 'اختيار القارئ';

  @override
  String get fullList => 'قائمة كاملة';

  @override
  String get reciterList => 'قائمة القراء';

  @override
  String get close => 'إغلاق';

  @override
  String get stationError => 'تعذّر الاتصال بالمحطة، حاول تاني';

  @override
  String get live => 'بث مباشر';

  @override
  String get nowOnAir => 'الآن يبث';

  @override
  String reciterTitle(String name) {
    return 'القارئ $name';
  }

  @override
  String sheikhTitle(String name) {
    return 'الشيخ $name';
  }

  @override
  String get playbackError => 'تعذّر التشغيل';

  @override
  String get wifiOnlyBlocked =>
      'التشغيل على الواي فاي بس مفعّل، وانت مش على واي فاي.';

  @override
  String get quranRadioTitle => 'إذاعة القرآن الكريم من القاهرة';

  @override
  String get quranRadioSubtitle => 'بث مباشر على مدار الساعة';

  @override
  String get quranRadioError => 'تعذّر الاتصال بالبث. اتأكد من الإنترنت.';

  @override
  String get quranRadioDisclaimer => 'التطبيق غير تابع لإذاعة القرآن الكريم.';

  @override
  String get notificationChannel => 'التلاوة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'زي النظام';

  @override
  String get settingsAudio => 'الصوت';

  @override
  String get sleepTimer => 'مؤقت النوم';

  @override
  String get sleepOff => 'مقفول';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String sleepRemaining(int minutes) {
    return 'هيقف بعد $minutes دقيقة';
  }

  @override
  String get sleepCancel => 'إلغاء المؤقت';

  @override
  String get wifiOnly => 'شغّل على الواي فاي بس';

  @override
  String get wifiOnlyHint => 'عشان توفّر باقة الموبايل';

  @override
  String get about => 'عن التطبيق';

  @override
  String get aboutBody =>
      'دولة القراء بيجمع تلاوات كبار القرّاء المصريين في مكان واحد: رف شرايط لكل شيخ، وراديو لبث المشايخ على مدار الساعة، وإذاعة القرآن الكريم من القاهرة.';

  @override
  String get aboutIllustrations =>
      'الرسوم تخيّل فنّي للمشايخ، وليست صوراً حقيقية.';

  @override
  String get aboutAudioSources =>
      'التسجيلات من mp3quran.net، والبث المباشر من مصادره. التطبيق غير تابع لأي إذاعة.';

  @override
  String version(String version) {
    return 'الإصدار $version';
  }

  @override
  String get expandedMinimize => 'تصغير';

  @override
  String get openReciterPage => 'صفحة القارئ';

  @override
  String get openStation => 'افتح المحطة';
}
