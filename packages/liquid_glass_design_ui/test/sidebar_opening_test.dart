import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A tab view's sidebar growing out of its strip and going back into it, against a SwiftUI TabView with .sidebarAdaptable on the iPadOS 27.2
// simulator, filmed opening and closing: something to read on it all the way, the sidebar's colour on its glass alone, a second tap on the
// way turning it round from where it is, and from 1,024 points the same beside the page with no shade.
typedef _Frame = ({Rect glass, double names, double head, double places});

void main() {
  const mini = Size(744, 1133), wide = Size(1032, 1376);
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> pad(
    WidgetTester t,
    Widget home, {
    Size size = mini,
    TextDirection way = TextDirection.ltr,
    Brightness light = Brightness.light,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(platformBrightness: light),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  late List<GlassSplitColumns> changes;
  late List<int> chosen;
  setUp(() {
    changes = [];
    chosen = [];
  });

  Widget app() {
    var value = 1;
    var columns = GlassSplitColumns.detailOnly;
    return StatefulBuilder(
      builder: (context, setState) => GlassSplitView.tabs(
        columns: columns,
        onColumnsChanged: (c) {
          changes.add(c);
          setState(() => columns = c);
        },
        sidebar: GlassSidebar<int>.tabs(
          value: value,
          onChanged: (v) {
            chosen.add(v);
            setState(() => value = v);
          },
          sections: [
            GlassSidebarSection(
              items: [
                for (final (i, name) in names.indexed)
                  GlassSidebarItem(
                    value: i,
                    icon: const SizedBox.square(dimension: 24),
                    label: Text(name),
                  ),
              ],
            ),
          ],
        ),
        detail: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFFFFFFFF))),
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: GlassTabBar.strip(
                  index: value,
                  onChanged: (i) => setState(() => value = i),
                  onShowSidebar: () =>
                      setState(() => columns = GlassSplitColumns.all),
                  tabs: [for (final name in names) GlassTab(label: name)],
                ),
              ),
            ),
            Center(
              child: Builder(
                builder: (context) =>
                    Text('inset ${MediaQuery.paddingOf(context).left}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  final side = find.byType(GlassSidebar<int>);
  Finder place(String name) =>
      find.descendant(of: side, matching: find.text(name));
  Finder stripGlass() => find
      .descendant(of: find.byType(GlassTabBar), matching: find.byType(Glass))
      .first;
  Finder sideGlass() =>
      find.descendant(of: side, matching: find.byType(Glass)).first;
  Finder hideSidebar() => find.bySemanticsLabel('Hide Sidebar');

  // How much of what [of] finds shows, through every fade around it; none where it is not there.
  double shows(WidgetTester t, Finder of) {
    if (of.evaluate().isEmpty) return 0;
    return t
        .widgetList<Opacity>(
          find.ancestor(of: of.first, matching: find.byType(Opacity)),
        )
        .fold(1.0, (shown, fade) => shown * fade.opacity);
  }

  // What can be read on the sidebar now: the strip's names on its glass, Hide Sidebar, a place; the most of them that shows.
  ({double names, double head, double places}) words(WidgetTester t) => (
    names: shows(t, find.descendant(of: side, matching: find.byType(RawImage))),
    head: shows(t, hideSidebar()),
    places: shows(t, place('Time')),
  );
  double most(({double names, double head, double places}) w) =>
      [w.names, w.head, w.places].reduce(math.max);

  // Frame by frame, 8 ms apart, until it rests: what shows and where its glass is.
  Future<List<_Frame>> run(WidgetTester t, {int frames = 90}) async {
    final seen = <_Frame>[];
    for (var i = 0; i < frames && side.evaluate().isNotEmpty; i++) {
      final w = words(t);
      seen.add((
        glass: t.getRect(sideGlass()),
        names: w.names,
        head: w.head,
        places: w.places,
      ));
      await t.pump(const Duration(milliseconds: 8));
    }
    return seen;
  }

  double step(Rect a, Rect b) => [
    (a.left - b.left).abs(),
    (a.top - b.top).abs(),
    (a.right - b.right).abs(),
    (a.bottom - b.bottom).abs(),
  ].reduce(math.max);

  for (final way in TextDirection.values) {
    testWidgets(
      'no frame without words: the names on the glass, Hide Sidebar as it reaches the corner, then the places; back the other way round, ${way.name}',
      (t) async {
        await pad(t, app(), way: way);
        final strip = t.getRect(stripGlass());
        await t.tap(find.bySemanticsLabel('Show Sidebar'));
        await t.pump();
        // It starts as the strip's glass, with the strip's names on it.
        expect(t.getRect(sideGlass()), strip);
        expect(words(t).names, 1);
        final out = await run(t);
        for (final (i, frame) in out.indexed) {
          expect(
            most((names: frame.names, head: frame.head, places: frame.places)),
            greaterThanOrEqualTo(.3),
            reason: 'out, frame $i',
          );
        }
        // Each comes as the one before goes: the names gone before the places come, Hide Sidebar there between.
        final firstPlaces = out.indexWhere((f) => f.places > 0);
        expect(out[firstPlaces].names, 0);
        expect(out[firstPlaces].head, 1);
        await t.pumpAndSettle();
        expect(words(t), (names: 0.0, head: 1.0, places: 1.0));
        await t.tap(hideSidebar());
        await t.pump();
        final back = await run(t);
        for (final (i, frame) in back.indexed) {
          expect(
            most((names: frame.names, head: frame.head, places: frame.places)),
            greaterThanOrEqualTo(.3),
            reason: 'back, frame $i',
          );
        }
        final lastPlaces = back.lastIndexWhere((f) => f.places > 0);
        expect(back[lastPlaces].names, 0);
        expect(back[lastPlaces].head, 1);
        expect(back.last.names, greaterThan(.9));
        await t.pumpAndSettle();
        expect(side, findsNothing);
        expect(t.getRect(stripGlass()), strip);
      },
    );
  }

  testWidgets(
    "no seam: the sidebar's colour lies on its glass alone, all of it, from the first frame",
    (t) async {
      final shadeOn = find.descendant(
        of: side,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Shade',
        ),
      );
      await pad(t, app());
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pump();
      var at = 0;
      for (final ms in [0, 7, 30, 60, 90, 150, 300]) {
        await t.pump(Duration(milliseconds: ms - at));
        at = ms;
        expect(shadeOn, findsOneWidget);
        expect(t.getRect(shadeOn), t.getRect(sideGlass()), reason: '$ms ms');
      }
    },
  );

  for (final (what, back) in [('out', false), ('back', true)]) {
    testWidgets(
      'a second tap on its way $what turns it round from where it is, without a jump',
      (t) async {
        await pad(t, app());
        await t.tap(find.bySemanticsLabel('Show Sidebar'));
        await t.pump();
        if (back) {
          await t.pumpAndSettle();
          await t.tap(hideSidebar());
          await t.pump();
        }
        final before = await run(t, frames: 11);
        await t.tap(hideSidebar());
        await t.pump();
        final after = await run(t);
        final steps = [
          for (var i = 1; i < before.length; i++)
            step(before[i - 1].glass, before[i].glass),
        ];
        final most = steps.reduce(math.max);
        // Across the tap it moves no further in a frame than it did on its way there, and nothing that reads jumps.
        expect(
          step(before.last.glass, after.first.glass),
          lessThanOrEqualTo(most * 1.5 + 1),
        );
        expect(
          step(after[0].glass, after[1].glass),
          lessThanOrEqualTo(most * 1.5 + 1),
        );
        for (final pick in <double Function(_Frame)>[
          (f) => f.names,
          (f) => f.head,
          (f) => f.places,
        ]) {
          final seen = [
            pick(before.last),
            for (final f in after.take(3)) pick(f),
          ];
          for (var i = 1; i < seen.length; i++) {
            expect((seen[i] - seen[i - 1]).abs(), lessThan(.35));
          }
        }
        await t.pumpAndSettle();
        if (back) {
          expect(t.getRect(side), Rect.fromLTWH(0, 0, 280, mini.height));
          expect(changes, [
            GlassSplitColumns.detailOnly,
            GlassSplitColumns.all,
          ]);
        } else {
          expect(side, findsNothing);
          expect(changes, [GlassSplitColumns.detailOnly]);
        }
      },
    );
  }

  testWidgets(
    'from 1,024 points it grows out of the strip beside the page with no shade, the page moving aside from the start; back into the strip, which shows again only then',
    (t) async {
      final dimmed = find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color.a > 0 &&
            w.color.r == 0 &&
            w.color.g == 0 &&
            w.color.b == 0,
      );
      double inset() => double.parse(
        (t.widget<Text>(find.textContaining('inset')).data!).split(' ').last,
      );
      await pad(t, app(), size: wide);
      final strip = t.getRect(stripGlass());
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pump();
      expect(t.getRect(sideGlass()), strip);
      expect(dimmed, findsNothing);
      await t.pump(const Duration(milliseconds: 100));
      // The page on a spring with no bounce (ω 20): three fifths of the way at 100 ms.
      expect(inset(), closeTo(280 * (1 - 3 * math.exp(-2)), 1));
      expect(dimmed, findsNothing);
      await t.pumpAndSettle();
      expect(inset(), 280);
      expect(t.getRect(side), Rect.fromLTWH(0, 0, 280, wide.height));
      await t.tap(hideSidebar());
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(
        t
            .widget<Opacity>(
              find
                  .descendant(
                    of: find.byType(GlassTabBar),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        1 / 255,
      );
      expect(inset(), inInclusiveRange(1, 279));
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(inset(), 0);
      expect(t.getRect(stripGlass()), strip);
    },
  );
}
