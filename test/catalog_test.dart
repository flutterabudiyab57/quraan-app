import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/catalog/domain/reciter_search.dart';
import 'package:quraan/features/catalog/domain/surah_names.dart';

void main() {
  test('catalog has 10 reciters with unique ids', () {
    expect(kReciters.length, 10);
    expect(kReciters.map((r) => r.id).toSet().length, 10);
  });

  test('radio dial only lists reciters that have a stream', () {
    expect(kRadioStations.every((r) => r.hasRadio), isTrue);
  });

  test('reciterById returns null for unknown ids', () {
    expect(reciterById('husary')?.id, 'husary');
    expect(reciterById('nope'), isNull);
  });

  test('every reciter has an English name (English UI)', () {
    expect(kReciters.every((r) => r.nameEn.trim().isNotEmpty), isTrue);
    expect(kReciters.first.displayName('en'), kReciters.first.nameEn);
    expect(kReciters.first.displayName('ar'), kReciters.first.name);
  });

  test('114 surah names in both languages', () {
    expect(kSurahNames.length, 114);
    expect(kSurahNamesEn.length, 114);
    expect(surahName(2, 'en'), 'Al-Baqarah');
    expect(surahName(114), 'الناس');
  });

  test('search also matches English names', () {
    expect(filterReciters(kReciters, 'husary').single.id, 'husary');
    expect(filterReciters(kReciters, 'Abdul Basit').single.id, 'abdulbasit');
  });
}
