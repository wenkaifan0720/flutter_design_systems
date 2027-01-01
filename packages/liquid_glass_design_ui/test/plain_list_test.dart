import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _tall =
    'Ben, Bianca, Boris and everybody else whose name begins with the letter B';

void main() {
  final scroll = ScrollController();

  Widget app({
    Map<String, int> letters = const {'A': 8, _tall: 8, 'C': 60},
    bool large = false,
    GlassToolbarSearch? search,
    double text = 1,
    bool index = false,
    bool boxes = false,
    bool hides = false,
    bool plain = true,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(402, 874),
        padding: const EdgeInsets.only(top: 62, bottom: 34),
        textScaler: TextScaler.linear(text),
      ),
      child: GlassScope(
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('People'),
              large: large,
              hidesOnScroll: hides,
              search: search,
              searchStays: search != null,
              controller: scroll,
            ),
            builder: (context, top) {
              if (boxes) {
                return GlassList(
                  style: plain ? GlassListStyle.plain : GlassListStyle.grouped,
                  controller: scroll,
                  padding: EdgeInsets.only(top: top),
                  children: [
                    for (final MapEntry(:key, :value) in letters.entries)
                      GlassListSection(
                        header: Text(key),
                        children: [
                          for (var i = 0; i < value; i++)
                            GlassListRow(
                              title: Text('$i', key: ValueKey('$key $i')),
                            ),
                        ],
                      ),
                  ],
                );
              }
              final list = CustomScrollView(
                controller: scroll,
                slivers: [
                  SliverPadding(padding: EdgeInsets.only(top: top)),
                  for (final MapEntry(:key, :value) in letters.entries)
                    GlassSliverListSection<String>(
                      style: GlassListStyle.plain,
                      header: Text(key),
                      indexLabel: key[0],
                      items: [for (var i = 0; i < value; i++) '$key $i'],
                      itemBuilder: (context, name) => GlassListRow(
                        title: Text(name.split(' ').last, key: ValueKey(name)),
                      ),
                    ),
                ],
              );
              return index
                  ? GlassListIndex(
                      padding: EdgeInsets.only(top: top, bottom: 34),
                      child: list,
                    )
                  : list;
            },
          ),
        ),
      ),
    ),
  );

  void screen(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // Where the bar's edge ends, by its line on the screen, beside the rows' ends.
  Future<List<int>> lines(WidgetTester tester) async => (await tester.runAsync(
    () async {
      final view = tester.binding.renderViews.first,
          image = await (view.debugLayer! as OffsetLayer).toImage(
            view.paintBounds,
          ),
          bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int at(int y) => bytes.getUint8((y * image.width + 397) * 4);
      return [
        for (var y = 60; y < 860; y++)
          if (at(y) < at(y - 1) - 8 && at(y) < at(y + 1) - 8) y,
      ];
    },
  ))!;

  Finder words(String name) => find.descendant(
    of: find.byWidgetPredicate((widget) => widget is ScrollView),
    matching: find.text(name),
  );

  Rect head(WidgetTester tester, String name) => tester.getRect(
    find.ancestor(of: words(name), matching: find.byType(Semantics)).first,
  );

  const all = ['A', _tall, 'C'];

  // At each place on the way down the edge has to end under the head that stands, with the height of the one before it until the page has gone
  // on by as much as that is higher, and nowhere else.
  Future<void> together(
    WidgetTester tester,
    Iterable<double> places, {
    List<String> names = all,
    double bar = 116,
  }) async {
    // Where a head came in, before it stood.
    final came = <String, double>{}, highs = <String, double>{};
    var held = 0;
    for (final y in places) {
      scroll.jumpTo(y);
      await tester.pump();
      var foot = bar, before = 0.0;
      for (final name in names) {
        if (words(name).evaluate().isEmpty) {
          before = highs[name] ?? 0;
          continue;
        }
        final at = head(tester, name), top = at.top - 10, high = at.height + 18;
        if (top > bar + .01) {
          came[name] = top + scroll.offset;
        } else {
          final edge = [
            bar + high,
            if (came[name] case final at?) at - scroll.offset + before,
          ].reduce((a, b) => a > b ? a : b);
          foot = edge;
        }
        before = highs[name] = high;
      }
      final seen = await lines(tester);
      if (foot > bar) held++;
      expect(seen, hasLength(1), reason: 'at $y');
      expect(seen.single + 1, closeTo(foot, 1), reason: 'at $y');
    }
    expect(held, greaterThan(places.length ~/ 2));
  }

  testWidgets('the edge ends under the head that stands, in the same frame', (
    tester,
  ) async {
    screen(tester);
    for (final boxes in [false, true]) {
      await tester.pumpWidget(app(boxes: boxes));
      await together(tester, [for (var y = 8.0; y < 1000; y += 13) y]);
      scroll.jumpTo(0);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a head that wraps at the largest text', (tester) async {
    screen(tester);
    const name = 'Ben and all others';
    await tester.pumpWidget(
      app(letters: const {'A': 8, name: 8, 'C': 60}, text: 3.1, boxes: true),
    );
    await together(
      tester,
      [for (var y = 8.0; y < 2600; y += 41) y],
      names: const ['A', name, 'C'],
    );
  });

  testWidgets('under a large title that goes small', (tester) async {
    screen(tester);
    await tester.pumpWidget(app(large: true));
    final top = head(tester, 'A').top;
    scroll.jumpTo(20);
    await tester.pump();
    expect(head(tester, 'A').top, top - 20);
    await together(tester, [for (var y = 60.0; y < 1000; y += 13) y]);
  });

  testWidgets('under a search that stays, with a large title and without', (
    tester,
  ) async {
    screen(tester);
    for (final large in [false, true]) {
      await tester.pumpWidget(
        app(search: const GlassToolbarSearch(), large: large),
      );
      await together(tester, [
        for (var y = 70.0; y < 1000; y += 23) y,
      ], bar: 170);
      scroll.jumpTo(0);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'a search that stays has no edge until the large title has gone',
    (tester) async {
      screen(tester);
      for (final plain in [true, false]) {
        await tester.pumpWidget(
          app(
            search: const GlassToolbarSearch(),
            large: true,
            boxes: true,
            plain: plain,
          ),
        );
        final docks = tester.getTopLeft(find.byType(GlassListSection).first).dy;
        for (var y = 0.0; y < 90; y += 3) {
          scroll.jumpTo(y);
          await tester.pump();
          final gone = y - (docks - 170);
          final seen = await lines(tester);
          if (gone <= 0) {
            expect(seen, isEmpty, reason: '$plain at $y');
          } else if (gone > 6) {
            // Under the header that stands; under the search alone the page thins out without a line.
            expect(seen, plain ? [209] : isEmpty, reason: '$plain at $y');
          }
        }
        scroll.jumpTo(0);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'the head goes up with a bar that hides, and comes back with it',
    (tester) async {
      screen(tester);
      await tester.pumpWidget(
        app(letters: const {'A': 60, 'B': 60}, hides: true),
      );
      double top() => head(tester, 'A').top - 10;
      Future<List<double>> drag(double by) async {
        final tops = <double>[],
            finger = await tester.startGesture(const Offset(200, 500));
        for (var i = 0; i < 20; i++) {
          await finger.moveBy(Offset(0, by / 20));
          await tester.pump(const Duration(milliseconds: 16));
          tops.add(top());
        }
        await tester.pump(const Duration(milliseconds: 200));
        await finger.up();
        await tester.pumpAndSettle();
        return tops;
      }

      final up = await drag(-300);
      expect(top(), closeTo(62, .01));
      // Step by step, not from one frame to the next.
      expect(up.where((at) => at > 63 && at < 115), isNotEmpty);
      // The edge stays round it without the bar.
      expect(await lines(tester), [101]);
      await drag(200);
      expect(top(), closeTo(116, .01));
    },
  );

  testWidgets('5,000 rows and a jump by the index', (tester) async {
    screen(tester);
    final letters = {
      for (var i = 0; i < 25; i++) String.fromCharCode(65 + i): 200,
    };
    await tester.pumpWidget(app(letters: letters, index: true));
    final names = letters.keys.toList();
    for (final letter in ['T', 'C', 'Y', 'A', 'M']) {
      final marks = find.descendant(
        of: find.byType(GlassListIndex),
        matching: find.text(letter),
      );
      await tester.tapAt(tester.getCenter(marks.last));
      await tester.pump();
      if (letter != 'A') {
        expect(head(tester, letter).top - 10, closeTo(116, .01));
        expect(await lines(tester), [155]);
      }
      expect(find.byType(GlassListRow).evaluate().length, lessThan(30));
      await tester.pump(const Duration(seconds: 1));
    }
    await together(tester, [
      for (var y = 0; y < 30; y++) scroll.offset + 90,
    ], names: names);
  });
}
