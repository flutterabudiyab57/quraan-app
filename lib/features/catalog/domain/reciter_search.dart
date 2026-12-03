import 'reciter.dart';

/// Folds the Arabic spelling variants people type differently, so a search
/// for "عبد الباسط" finds "عبدالباسط", "ابو" finds "أبو", and diacritics or
/// tatweel never block a match.
String normalizeArabic(String s) => s
    .replaceAll(RegExp('[ً-ْٰـ]'), '') // tashkeel, tatweel
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'\s+'), '')
    .toLowerCase();

/// Reciters whose name or tagline contains [query]. Keeps catalog order.
/// An empty or blank query returns [reciters] unchanged.
List<Reciter> filterReciters(List<Reciter> reciters, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return reciters;
  return [
    for (final r in reciters)
      if (normalizeArabic(r.name).contains(q) ||
          normalizeArabic(r.tagline).contains(q))
        r,
  ];
}
