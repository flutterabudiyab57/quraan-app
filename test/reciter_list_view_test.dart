import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraan/features/catalog/data/reciters_catalog.dart';
import 'package:quraan/features/catalog/domain/reciter.dart';
import 'package:quraan/features/shelf/widgets/reciter_list_view.dart';
import 'package:quraan/features/shelf/widgets/reciter_tile.dart';
import 'package:quraan/features/shelf/widgets/view_toggle.dart';

Widget _host(Widget sliver) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: CustomScrollView(slivers: [sliver])),
        ),
      ),
    );

void main() {
  testWidgets('search filters the list and clear restores it', (tester) async {
    tester.view.physicalSize = const Size(1170, 4000);
    addTearDown(tester.view.reset);
    final controller = TextEditingController();
    Reciter? opened;

    await tester.pumpWidget(_host(ReciterListView(
      reciters: kReciters,
      controller: controller,
      onOpen: (r) => opened = r,
    )));
    expect(find.byType(ReciterTile), findsNWidgets(kReciters.length));

    await tester.enterText(find.byType(TextField), 'المنشاوي');
    await tester.pump();
    expect(find.byType(ReciterTile), findsOneWidget);

    await tester.tap(find.byType(ReciterTile));
    expect(opened?.id, 'minshawi');

    await tester.tap(find.byTooltip('مسح البحث'));
    await tester.pump();
    expect(find.byType(ReciterTile), findsNWidgets(kReciters.length));

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.byType(ReciterTile), findsNothing);
    expect(find.text('مفيش قارئ بالاسم ده'), findsOneWidget);
  });

  testWidgets('view toggle reports the tapped mode', (tester) async {
    ShelfViewMode? picked;
    await tester.pumpWidget(_host(SliverToBoxAdapter(
      child:
          ViewToggle(mode: ShelfViewMode.shelf, onChanged: (m) => picked = m),
    )));
    await tester.tap(find.byIcon(Icons.view_list));
    expect(picked, ShelfViewMode.list);
  });
}
