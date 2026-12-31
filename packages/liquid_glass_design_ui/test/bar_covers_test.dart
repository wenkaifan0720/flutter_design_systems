import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawScrollPadding;

// What a list under a bar learns of it, by itself: how much the bar covers at the top of the page, once scrolled and now.
void main() {
  const dpr = 3.0;
  final list = GlobalKey();
  late int pages, rows;
  late RawScrollPadding seen;

  Future<ScrollController> page(
    WidgetTester t, {
    bool large = true,
    bool own = false,
    bool hides = false,
    GlassToolbarSearch? search,
    Widget Function(double top, Widget list)? round,
  }) async {
    t.view
      ..devicePixelRatio = dpr
      ..physicalSize = const Size(402, 874) * dpr
      ..viewPadding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr)
      ..padding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr);
    addTearDown(t.view.reset);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    pages = rows = 0;
    await t.pumpWidget(
      GlassSizes.touch(
        child: GlassApp(
          home: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('Letters'),
              large: large,
              controller: own ? scroll : null,
              hidesOnScroll: hides,
              search: search,
              searchStays: search != null,
            ),
            builder: (context, top) {
              pages++;
              final rowsOf = Builder(
                builder: (context) {
                  seen = RawScrollPadding.maybeOf(context)!;
                  return ListView.builder(
                    key: list,
                    controller: scroll,
                    padding: EdgeInsets.only(top: top, bottom: 34),
                    physics: const GlassBouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    itemExtent: 52,
                    itemCount: 60,
                    itemBuilder: (context, i) {
                      rows++;
                      return Text('Row $i');
                    },
                  );
                },
              );
              return round?.call(top, rowsOf) ?? rowsOf;
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return scroll;
  }

  double free() => RawScrollPadding.freeOf(list.currentContext!).top;

  for (final own in [true, false]) {
    testWidgets(
      'a large title that goes is told at each moment, and builds nothing again (${own ? 'the list\'s controller' : 'found by the bar'})',
      (t) async {
        final scroll = await page(t, own: own);
        expect(seen.padding.top, 168);
        expect(seen.padding.bottom, 34);
        expect(seen.scrolled.top, 116);
        expect(free(), 168);
        final told = <double>[];
        void hear() => told.add(seen.current!.value.top);
        seen.current!.addListener(hear);
        final (pagesThen, rowsThen) = (pages, rows);
        final was = seen;
        // Not as far as a row: none comes into sight.
        for (var way = 1.0; way <= 60; way++) {
          scroll.jumpTo(way);
          await t.pump(const Duration(milliseconds: 16));
          expect(free(), (168 - way).clamp(116, 168));
        }
        expect(told, [for (var top = 167.0; top >= 116; top--) top]);
        expect(pages, pagesThen);
        expect(rows - rowsThen, lessThanOrEqualTo(2));
        expect(seen, same(was));
        // Pulled down past its top it covers no more than at rest.
        scroll.jumpTo(-40);
        expect(free(), 168);
        seen.current!.removeListener(hear);
      },
    );
  }

  for (final own in [true, false]) {
    testWidgets(
      'a bar that goes away on scroll is told, also as it goes in '
      'its own time (${own ? 'the list\'s controller' : 'found by the bar'})',
      (t) async {
        final scroll = await page(t, large: false, own: own, hides: true);
        final told = <double>[];
        void hear() => told.add(seen.current!.value.top);
        seen.current!.addListener(hear);
        final pagesThen = pages;
        expect(free(), 116);
        final finger = await t.startGesture(const Offset(200, 600));
        for (var i = 0; i < 6; i++) {
          await finger.moveBy(const Offset(0, -5));
          await t.pump(const Duration(milliseconds: 16));
        }
        // With the finger it goes as far as the page.
        final way = scroll.offset;
        expect(way, inInclusiveRange(20, 40));
        expect(free(), closeTo(116 - way, .01));
        expect(told.last, free());
        await t.pump(const Duration(milliseconds: 200));
        await finger.up();
        told.clear();
        final steps = <double>[];
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
          steps.add(free());
        }
        // The page rests, and the bar goes back in its own time.
        expect(scroll.offset, way);
        expect(told.length, greaterThan(5));
        expect(steps.last, 116);
        expect(told.last, 116);
        await t.drag(find.byKey(list), const Offset(0, -300));
        await t.pumpAndSettle();
        expect(free(), 62);
        expect(told.last, 62);
        expect(seen.scrolled.top, 116);
        expect(pages, pagesThen);
        scroll.jumpTo(0);
        await t.pumpAndSettle();
        expect(free(), 116);
        seen.current!.removeListener(hear);
      },
    );
  }

  testWidgets('a small title covers as much all the time', (t) async {
    final scroll = await page(t, large: false);
    expect((seen.padding.top, seen.scrolled.top, free()), (116, 116, 116));
    scroll.jumpTo(300);
    await t.pump();
    expect(free(), 116);
  });

  testWidgets('a search that stays under the bar counts too', (t) async {
    final scroll = await page(t, search: const GlassToolbarSearch());
    final (rest, least) = (seen.padding.top, seen.scrolled.top);
    expect(rest - least, 52);
    expect(least, greaterThan(116));
    expect(free(), rest);
    scroll.jumpTo(300);
    await t.pumpAndSettle();
    expect(free(), least);
  });

  testWidgets('another page without a bar round it has the safe area', (
    t,
  ) async {
    await page(t);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(402, 874),
          padding: EdgeInsets.only(top: 62, bottom: 34),
        ),
        child: SizedBox.expand(key: list),
      ),
    );
    expect(free(), 62);
  });

  testWidgets('a pulled list opens its gap under the bar without being told', (
    t,
  ) async {
    Future<double> gap(double? edge) async {
      await page(
        t,
        round: (top, list) => GlassRefreshControl(
          edgeOffset: edge,
          onRefresh: () async {},
          child: list,
        ),
      );
      return t
          .getTopLeft(
            find
                .descendant(
                  of: find.byType(GlassRefreshControl),
                  matching: find.byType(CustomPaint),
                )
                .last,
          )
          .dy;
    }

    final told = await gap(300);
    expect(told, 300);
    // At the foot of the bar's buttons, as Apple's.
    expect(await gap(null), 106);
  });
}
