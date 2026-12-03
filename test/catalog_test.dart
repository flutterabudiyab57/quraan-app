import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';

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
}
