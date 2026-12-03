import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/radio/cubit/radio_cubit.dart';
import 'package:quraan/features/radio/widgets/station_dial.dart';

Widget _dial(int index, ValueChanged<int> onChanged) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: Scaffold(
          body: StationDial(
            stations: kRadioStations,
            index: index,
            onChanged: onChanged,
          ),
        ),
      ),
    );

void main() {
  testWidgets(
      'dial following an outside index change does not report the pages it '
      'passes (no phantom station selects)', (tester) async {
    final reported = <int>[];
    await tester.pumpWidget(_dial(0, reported.add));
    await tester.pumpWidget(_dial(3, reported.add));
    await tester.pumpAndSettle();
    expect(reported, isEmpty);
  });

  testWidgets('a user swipe is still reported', (tester) async {
    final reported = <int>[];
    await tester.pumpWidget(_dial(0, reported.add));
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(reported, isNotEmpty);
  });

  test('stationIndexOf finds stations and rejects shelf-only reciters', () {
    expect(stationIndexOf(kRadioStations, kRadioStations[2].id), 2);
    final shelfOnly = kReciters.firstWhere((r) => !r.hasRadio);
    expect(stationIndexOf(kRadioStations, shelfOnly.id), -1);
    expect(stationIndexOf(kRadioStations, 'nope'), -1);
  });
}
