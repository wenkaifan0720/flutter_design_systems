import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// A strip whose tabs don't fit, as an iPad's (iPadOS 27.2, 834 points upright): from Previous Page to Next Page no wider than the screen less
// 300, Show Sidebar and search on every page, the next page from the first tab that had no room, the last filled back from the end.
void main() {
  SceneBinding.instance;
  // In the tests' font each letter is 17 points wide: a tab of three is 83 with the room beside its name. At 834 four fit beside Show Sidebar,
  // search and Next Page (534 at most); the last page holds Run, You and Collections.
  const names = ['Day', 'Map', 'Pal', 'Run', 'You', 'Collections'];
  late int chosen;

  Widget strip({
    double width = 834,
    TextDirection way = TextDirection.ltr,
    int index = 0,
    List<String> tabs = names,
  }) {
    chosen = index;
    return stage(
      StatefulBuilder(
        builder: (context, set) => GlassTabBar.strip(
          tabs: [for (final name in tabs) GlassTab(label: name)],
          index: chosen,
          onChanged: (i) => set(() => chosen = i),
          onShowSidebar: () {},
          search: const GlassSearchTab(),
          semanticLabel: 'Places to go',
        ),
      ),
      size: Size(width, 600),
      way: way,
    );
  }

  Future<void> show(WidgetTester t, Widget app, {double width = 834}) async {
    await ready(t, size: Size(width, 600));
    await t.pumpWidget(app);
    await t.pumpAndSettle();
  }

  // The names a screen reader finds on the strip, in order.
  List<String> heard(WidgetTester t) => [
    for (final name in [...names, 'Search'])
      if (find.bySemanticsLabel(name).evaluate().isNotEmpty) name,
  ];

  Finder button(String label) => find.bySemanticsLabel(label);

  testWidgets(
    'in a compact width a strip pages where its names don\'t fit its room: nothing is squeezed',
    (t) async {
      final handle = t.ensureSemantics();
      await show(t, strip(width: 390), width: 390);
      // Search keeps its width, and so does each tab shown.
      expect(t.getSize(button('Search')).width, greaterThanOrEqualTo(48));
      expect(button('Next page'), findsOneWidget);
      for (final name in heard(t)) {
        if (name == 'Search') continue;
        expect(
          t.getSize(button(name)).width,
          greaterThanOrEqualTo(83 - .5),
          reason: name,
        );
      }
      // Where they fit, one page, as before.
      await show(
        t,
        strip(width: 440, tabs: names.take(3).toList()),
        width: 440,
      );
      expect(button('Next page'), findsNothing);
      handle.dispose();
    },
  );

  testWidgets('the tabs that fit, then Next Page; search on every page', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await show(t, strip());
    final first = heard(t);
    expect(first, ['Day', 'Map', 'Pal', 'Run', 'Search']);
    expect(button('Next page'), findsOneWidget);
    expect(button('Previous page'), findsNothing);
    // No wider than the screen less 300, from Show Sidebar to Next Page.
    final row = t.getRect(button('Show Sidebar')).left,
        end = t.getRect(button('Next page')).right;
    expect(end - row, lessThanOrEqualTo(834 - 300 + .5));
    handle.dispose();
  });

  testWidgets(
    'the last page is filled back from the end, and Previous Page goes back',
    (t) async {
      final handle = t.ensureSemantics();
      await show(t, strip());
      final before = heard(t);
      await t.tap(button('Next page'));
      await t.pumpAndSettle();
      final after = heard(t);
      // Filled back from the end: Run, the first page's last, is on it again.
      expect(after, ['Run', 'You', 'Collections', 'Search']);
      expect(button('Next page'), findsNothing);
      expect(button('Previous page'), findsOneWidget);
      await t.tap(button('Previous page'));
      await t.pumpAndSettle();
      expect(heard(t), before);
      handle.dispose();
    },
  );

  testWidgets(
    'the page holding the chosen tab comes up: chosen by the app, by the keys, or once the room changes',
    (t) async {
      final handle = t.ensureSemantics();
      await show(t, strip(index: 5));
      expect(heard(t), contains('Collections'));
      // From the first page the arrows go on to a tab that had no room, and its page follows.
      await show(t, strip());
      await t.tap(find.text('Day').first);
      await t.pumpAndSettle();
      for (var i = 0; i < 8 && chosen < 5; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pumpAndSettle();
      }
      expect(chosen, 5);
      expect(heard(t), contains('Collections'));
      // Search is on every page: chosen, it keeps the page shown, and at first the first.
      expect(chosen, 5);
      await t.tap(find.bySemanticsLabel('Search'));
      await t.pumpAndSettle();
      expect(chosen, 6);
      expect(heard(t), contains('Collections'));
      await show(t, const SizedBox());
      await show(t, strip(index: 6));
      expect(heard(t), contains('Day'));
      handle.dispose();
    },
  );

  testWidgets('with room for all, one page and no page buttons', (t) async {
    final handle = t.ensureSemantics();
    await show(t, strip(width: 1300, tabs: names.take(4).toList()));
    expect(heard(t), ['Day', 'Map', 'Pal', 'Run', 'Search']);
    expect(button('Next page'), findsNothing);
    expect(button('Previous page'), findsNothing);
    handle.dispose();
  });

  testWidgets('a narrow window has fewer on a page, at least one', (t) async {
    final handle = t.ensureSemantics();
    await show(t, strip(width: 620), width: 620);
    final page = heard(t)..remove('Search');
    expect(page, isNotEmpty);
    expect(page, ['Day', 'Map']);
    handle.dispose();
  });

  testWidgets(
    'paging moves the names along, a quarter of a second, and at once with less motion',
    (t) async {
      await show(t, strip());
      double run() => t.getRect(find.text('Run').first).left;
      final friends = run();
      await t.tap(button('Next page'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 117));
      final on = run();
      await t.pumpAndSettle();
      final there = run();
      // About 80 % of the way after 117 ms, as Apple's.
      expect((on - friends) / (there - friends), closeTo(.8, .1));
      expect(t.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('right to left: Next Page at the left', (t) async {
    final handle = t.ensureSemantics();
    await show(t, strip(way: TextDirection.rtl));
    expect(
      t.getRect(button('Next page')).right,
      lessThan(t.getRect(find.text('Day').first).left),
    );
    handle.dispose();
  });

  // The names grow with the text to 21 points and no further, as an iPad's: at 800 four tabs fit at 17, three at 21.
  testWidgets('larger text: fewer tabs to a page, each name whole', (t) async {
    Widget grown(double by) => stage(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(by)),
          child: GlassTabBar.strip(
            tabs: [for (final name in names) GlassTab(label: name)],
            index: 0,
            onChanged: (_) {},
            onShowSidebar: () {},
            search: const GlassSearchTab(),
          ),
        ),
      ),
      size: const Size(800, 600),
    );
    await show(t, grown(1), width: 800);
    final plain = heard(t).length;
    await show(t, grown(2), width: 800);
    final shown = heard(t);
    expect(shown.length, lessThan(plain));
    expect(button('Next page'), findsOneWidget);
    // The page fits its room: no name is cut.
    expect(t.takeException(), isNull);
    expect(
      t.getRect(find.byType(GlassTabBar)).width,
      lessThanOrEqualTo(800 - 300 + 8),
    );
  });

  testWidgets('a tab view\'s sidebar takes a header before its first place', (
    t,
  ) async {
    Widget side({Widget? header}) => GlassSidebar<int>.tabs(
      header: header,
      value: 0,
      onChanged: (_) {},
      sections: [
        GlassSidebarSection(
          items: [
            for (final (i, n) in names.indexed)
              GlassSidebarItem(
                value: i,
                icon: const SizedBox.square(dimension: 24),
                label: Text(n),
              ),
          ],
        ),
      ],
    );
    await show(t, stage(side(), size: const Size(834, 600)));
    final before = t.getRect(find.text('Day').first).top;
    await show(
      t,
      stage(side(header: const Text('Walks')), size: const Size(834, 600)),
    );
    final title = t.getRect(find.text('Walks')),
        after = t.getRect(find.text('Day').first).top;
    expect(title.bottom, lessThanOrEqualTo(after));
    // An iPad's first place moves down by 26.5 under its 22-point header.
    expect(after - before, moreOrLessEquals(26.5, epsilon: 1));
    expect(
      t.getSemantics(find.text('Walks')),
      isSemantics(isHeader: true, label: 'Walks'),
    );
  });

  testWidgets('with Reduce Motion the pages change at once', (t) async {
    await show(
      t,
      stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: GlassTabBar.strip(
              tabs: [for (final name in names) GlassTab(label: name)],
              index: 0,
              onChanged: (_) {},
              onShowSidebar: () {},
              search: const GlassSearchTab(),
            ),
          ),
        ),
        size: const Size(834, 600),
      ),
    );
    await t.tap(button('Next page'));
    await t.pump();
    expect(heard(t), ['Run', 'You', 'Collections', 'Search']);
  });

  testWidgets(
    'a press beside a chevron turns the page: it meets its neighbour, both ways round',
    (t) async {
      for (final way in TextDirection.values) {
        await show(t, strip(way: way));
        final rtl = way == TextDirection.rtl,
            search = t.getRect(find.bySemanticsLabel('Search'));
        // Two points past the magnifier's place, where the gap beside Next Page was.
        await t.tapAt(
          Offset(rtl ? search.left - 2 : search.right + 2, search.center.dy),
        );
        await t.pumpAndSettle();
        expect(heard(t), contains('Collections'), reason: way.name);
        final toggle = t.getRect(find.bySemanticsLabel('Show Sidebar'));
        await t.tapAt(
          Offset(rtl ? toggle.right + 2 : toggle.left - 2, toggle.center.dy),
        );
        await t.pumpAndSettle();
        expect(heard(t), contains('Day'), reason: way.name);
      }
    },
  );

  testWidgets(
    'a page turning: what comes in keeps to its place, and the chosen tab\'s mark goes at once',
    (t) async {
      final key = GlobalKey();
      await show(
        t,
        stage(
          Center(
            child: RepaintBoundary(
              key: key,
              child: GlassTabBar.strip(
                tabs: [for (final name in names) GlassTab(label: name)],
                index: 0,
                onChanged: (_) {},
                onShowSidebar: () {},
                search: const GlassSearchTab(),
              ),
            ),
          ),
          size: const Size(834, 600),
        ),
      );
      Color? fill() => t.widget<LensPane>(find.byType(LensPane)).fill;
      final rest = fill();
      expect(rest?.a ?? 1, greaterThan(0));
      await t.tap(button('Next page'));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 20));
        expect(fill()?.a, 0, reason: 'frame $i');
        // Nothing of a name lies on the magnifier's place: its first ten points are glass alone.
        final box =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary,
            place = t.getRect(find.byType(GlassTabBar)),
            search = t.getRect(find.bySemanticsLabel('Search'));
        final darkest = await t.runAsync(() async {
          final image = await box.toImage();
          final bytes = (await image.toByteData())!;
          var least = 255.0;
          for (var x = search.left + 3; x < search.left + 10; x++) {
            for (var y = search.center.dy - 4; y < search.center.dy + 4; y++) {
              final at =
                  (((y - place.top).floor() * image.width) +
                      (x - place.left).floor()) *
                  4;
              final r = bytes.getUint8(at),
                  g = bytes.getUint8(at + 1),
                  b = bytes.getUint8(at + 2);
              least = [
                least,
                .2126 * r + .7152 * g + .0722 * b,
              ].reduce((a, b) => a < b ? a : b);
            }
          }
          image.dispose();
          return least;
        });
        expect(darkest, greaterThan(80), reason: 'frame $i');
      }
      await t.pumpAndSettle();
      await t.tap(button('Previous page'));
      await t.pumpAndSettle();
      expect(fill(), rest);
    },
  );
}
