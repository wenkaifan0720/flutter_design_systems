// What happens between two states: a colour goes straight to the next, a focus ring keeps its shape as it comes and
// goes, and a page comes back behind a picture that closes.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'every_part.dart';
import 'support.dart';

void main() {
  setUpAll(oneLoadFonts);

  // The worst a colour at [place] leaves the way between its first and its last, over [frames] of 16 ms.
  Future<double> strays(
    WidgetTester tester,
    Offset place,
    Future<void> Function() change, {
    int frames = 50,
  }) async {
    final colors = [colorAt(tester, await seen(tester), place)];
    await change();
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      colors.add(colorAt(tester, await seen(tester), place));
    }
    double off(double a, double b, double x) =>
        math.max(0, math.max(math.min(a, b) - x, x - math.max(a, b)));
    final a = colors.first, b = colors.last;
    return colors
        .map(
          (c) => [off(a.r, b.r, c.r), off(a.g, b.g, c.g), off(a.b, b.b, c.b)],
        )
        .expand((channels) => channels)
        .reduce(math.max);
  }

  for (final theme in [OneThemeData.light(), OneThemeData.dark()]) {
    final mode = theme.colors.isDark ? 'dark' : 'light';

    testWidgets('a page number goes straight to its colour, $mode', (
      tester,
    ) async {
      var page = 0;
      late StateSetter set;
      for (final number in ['1', '2']) {
        page = 0;
        await show(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return OnePagination(page: page, pageCount: 5, onChanged: (_) {});
            },
          ),
          theme: theme,
        );
        // Beside the figure, on its round ground.
        final place = tester.getCenter(find.text(number)) + const Offset(0, 13);
        expect(
          await strays(tester, place, () async => set(() => page = 1)),
          lessThan(0.03),
          reason: 'behind $number',
        );
      }
      await clear(tester);
    });

    testWidgets('a picture that closes leaves no black behind, $mode', (
      tester,
    ) async {
      await show(
        tester,
        everyPart['small picture']!(),
        theme: theme,
        size: const Size(1200, 800),
      );
      await tester.tap(find.byType(OneThumbnail));
      await wait(tester, 12);
      expect(
        await strays(
          tester,
          const Offset(600, 780),
          () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        ),
        lessThan(0.03),
      );
      await clear(tester);
    });
  }

  testWidgets('the focus ring of a row is round from first to last', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await show(
      tester,
      OneListGroup(
        children: [
          const OneListTile(title: Text('Monday')),
          OneListTile(
            focusNode: node,
            title: const Text('Tuesday'),
            onTap: () {},
          ),
          const OneListTile(title: Text('Wednesday')),
        ],
      ),
    );
    final row = tester.getRect(
      find.ancestor(
        of: find.text('Tuesday'),
        matching: find.byType(OneListTile),
      ),
    );
    final rest = await seen(tester);
    final corner = Rect.fromLTWH(row.left, row.top, 4, 4);
    final side = Rect.fromLTWH(row.left, row.center.dy - 2, 6, 4);
    for (final on in [true, false]) {
      on ? node.requestFocus() : node.unfocus();
      var most = 0, shown = 0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = await seen(tester);
        most = math.max(most, changed(tester, rest, now, corner, least: 60));
        shown = math.max(shown, changed(tester, rest, now, side, least: 60));
      }
      expect(shown, greaterThan(0), reason: 'the ring is seen');
      expect(most, 0, reason: on ? 'as it comes' : 'as it goes');
    }
    await clear(tester);
  });

  testWidgets('a round button grows with its icon', (tester) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      await show(
        tester,
        OneIconButton(
          icon: const OneIcon(OneIcons.home),
          semanticLabel: 'Add',
          onPressed: () {},
        ),
        scale: scale,
      );
      final icon = tester.getSize(find.byType(OneIcon));
      final disc = tester.getSize(
        find.descendant(
          of: find.byType(OneIconButton),
          matching: find.byType(OneSurface),
        ),
      );
      expect(icon.height, 22 * scale);
      expect(disc.height - icon.height, 18, reason: 'text at $scale');
      expect(disc.width, disc.height);
    }
    await clear(tester);
  });

  testWidgets('the count on a place keeps off its icon in large text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await show(
        tester,
        SizedBox(
          height: 600,
          child: OneScaffold(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              OneDestination(
                icon: OneIcon(OneIcons.home),
                label: 'Today',
                badge: '2',
              ),
              OneDestination(icon: OneIcon(OneIcons.bell), label: 'Search'),
            ],
            body: const SizedBox(),
          ),
        ),
        scale: scale,
      );
      final icon = tester.getRect(
        find.byWidgetPredicate((w) => w is OneIcon && w.icon == OneIcons.home),
      );
      final count = tester.getRect(
        find
            .ancestor(of: find.text('2'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(
        count.intersect(icon).width,
        lessThan(8),
        reason: 'text at $scale: $count on $icon',
      );
    }
    await clear(tester);
  });

  testWidgets("a chosen day's number turns with the ground under it", (
    tester,
  ) async {
    var day = DateTime(2026, 11, 12);
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => SizedBox(
          width: 340,
          child: OneCalendar(
            cells: false,
            selectedDate: day,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            onDateChanged: (to) => set(() => day = to),
          ),
        ),
      ),
    );
    Color ink() =>
        DefaultTextStyle.of(tester.element(find.text('19'))).style.color!;
    final before = ink();
    await tester.tap(find.text('19'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final between = ink();
    await tester.pump(const Duration(seconds: 1));
    final after = ink();
    expect(after, isNot(before));
    expect(between, isNot(before));
    expect(between, isNot(after));
    await tester.tap(find.text('18'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(ink(), isNot(before), reason: 'it goes back as it came');
    await clear(tester);
  });
}
