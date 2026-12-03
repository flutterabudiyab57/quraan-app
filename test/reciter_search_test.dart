import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/catalog/domain/reciter_search.dart';

void main() {
  List<String> ids(String q) =>
      filterReciters(kReciters, q).map((r) => r.id).toList();

  test('blank query returns the full catalog in order', () {
    expect(filterReciters(kReciters, ''), same(kReciters));
    expect(filterReciters(kReciters, '   '), same(kReciters));
  });

  test('ignores spaces between words', () {
    expect(ids('عبد الباسط'), ['abdulbasit']);
  });

  test('folds hamza, ta marbuta and alef maqsura variants', () {
    expect(normalizeArabic('أبو'), normalizeArabic('ابو'));
    expect(normalizeArabic('إسماعيل'), normalizeArabic('اسماعيل'));
    expect(normalizeArabic('قيثارة'), normalizeArabic('قيثاره'));
    expect(normalizeArabic('مصطفى'), normalizeArabic('مصطفي'));
    expect(ids('اسماعيل'), contains('mustafa_ismail'));
  });

  test('ignores diacritics and tatweel', () {
    expect(normalizeArabic('الحُصَرِي'), normalizeArabic('الحصري'));
    expect(normalizeArabic('المنشـــاوي'), normalizeArabic('المنشاوي'));
  });

  test('matches the tagline too', () {
    expect(ids('قيثارة السماء'), ['refaat']);
  });

  test('no match returns an empty list', () {
    expect(ids('zzz'), isEmpty);
  });
}
