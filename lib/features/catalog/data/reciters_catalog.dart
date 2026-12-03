import '../domain/reciter.dart';

/// The 10 shelf reciters, ordered by birth year (design: "ترتيب الميلاد").
/// Bio/tagline/image are not in any API, so they live here.
///
/// Radio: only reciters with a mp3quran 24h stream get [radioUrl]; the
/// others stay on the shelf only (user decision 2026-11-25).
/// Taglines marked TODO must be copied from the Figma file.
const _radioBase = 'https://backup.qurango.net/radio/';

const List<Reciter> kReciters = [
  Reciter(
    id: 'refaat',
    order: 1,
    name: 'محمد رفعت',
    nameEn: 'Mohamed Refaat',
    tagline: 'قيثارة السماء',
    taglineEn: 'The harp of heaven',
    born: 1882,
    died: 1950,
    // mp3quran has him (server muhammad-refaat/r1) but only surah 12 seen.
    // Switch to manifest if we get a licensed fuller collection.
    sourceType: AudioSourceType.mp3quran,
    mp3quranNameMatch: 'رفعت',
  ),
  Reciter(
    id: 'shaashaai',
    order: 2,
    name: 'عبدالفتاح الشعشاعي',
    nameEn: 'Abdel Fattah El-Shaashaai',
    tagline: 'وقار المدرسة الأولى',
    taglineEn: 'Dignity of the first school',
    born: 1890,
    died: 1962,
    // No source found anywhere yet -> empty manifest -> "قريباً".
    sourceType: AudioSourceType.manifest,
  ),
  Reciter(
    id: 'mustafa_ismail',
    order: 3,
    name: 'مصطفى إسماعيل',
    nameEn: 'Mustafa Ismail',
    tagline: 'سيد المقامات',
    taglineEn: 'Master of the maqamat',
    born: 1905,
    died: 1978,
    sourceType: AudioSourceType.mp3quran,
    mp3quranId: 125,
    radioUrl: '${_radioBase}mustafa_ismail',
  ),
  Reciter(
    id: 'husary',
    order: 4,
    name: 'محمود خليل الحصري',
    nameEn: 'Mahmoud Khalil Al-Husary',
    tagline: 'شيخ عموم المقارئ',
    taglineEn: "Head of Egypt's Quran readers",
    born: 1917,
    died: 1980,
    sourceType: AudioSourceType.mp3quran,
    mp3quranId: 118,
    radioUrl: '${_radioBase}mahmoud_khalil_alhussary',
  ),
  Reciter(
    id: 'minshawi',
    order: 5,
    name: 'محمد صديق المنشاوي',
    nameEn: 'Mohamed Siddiq El-Minshawi',
    tagline: '', // TODO: from Figma
    born: 1920,
    died: 1969,
    sourceType: AudioSourceType.mp3quran,
    mp3quranId: 112,
    radioUrl: '${_radioBase}mohammed_siddiq_alminshawi',
  ),
  Reciter(
    id: 'shuaisha',
    order: 6,
    name: 'أبو العينين شعيشع',
    nameEn: 'Abul Ainain Shuaisha',
    tagline: '', // TODO: from Figma
    born: 1922,
    died: 2011,
    sourceType: AudioSourceType.manifest,
  ),
  Reciter(
    id: 'behairy',
    order: 7,
    name: 'كامل يوسف البهتيمي',
    nameEn: 'Kamel Youssef El-Behtimi',
    tagline: '', // TODO: from Figma
    born: 1922,
    died: 1969,
    sourceType: AudioSourceType.manifest,
  ),
  Reciter(
    id: 'banna',
    order: 8,
    name: 'محمود علي البنا',
    nameEn: 'Mahmoud Ali El-Banna',
    tagline: '', // TODO: from Figma
    born: 1926,
    died: 1985,
    sourceType: AudioSourceType.mp3quran,
    mp3quranId: 121,
    radioUrl: '${_radioBase}mahmoud_ali__albanna',
  ),
  Reciter(
    id: 'abdulbasit',
    order: 9,
    name: 'عبدالباسط عبدالصمد',
    nameEn: 'Abdul Basit Abdul Samad',
    tagline: '', // TODO: from Figma
    born: 1927,
    died: 1988,
    // id not confirmed yet -> matched by name at runtime.
    sourceType: AudioSourceType.mp3quran,
    mp3quranNameMatch: 'عبدالباسط',
    radioUrl: '${_radioBase}abdulbasit_abdulsamad',
  ),
  Reciter(
    id: 'tablawi',
    order: 10,
    name: 'محمد محمود الطبلاوي',
    nameEn: 'Mohamed Mahmoud El-Tablawi',
    tagline: '', // TODO: from Figma
    born: 1934,
    died: 2020,
    sourceType: AudioSourceType.mp3quran,
    mp3quranId: 106,
    radioUrl: '${_radioBase}mohammad_altablaway',
  ),
];

/// Radio dial = shelf reciters that have a live stream (6 today).
List<Reciter> get kRadioStations =>
    kReciters.where((r) => r.hasRadio).toList(growable: false);

Reciter? reciterById(String id) {
  for (final r in kReciters) {
    if (r.id == id) return r;
  }
  return null;
}
