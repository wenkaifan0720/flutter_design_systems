import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'every_part.dart';
import 'support.dart';

void main() {
  testWidgets('a button that turns on by a key on a picture gets no darker', (
    tester,
  ) async {
    var on = false;
    await show(
      tester,
      SizedBox(
        width: 300,
        height: 300,
        child: HyperScene(
          backdrop: const HyperBackdrop(shade: Color(0xFF4F5BA6)),
          child: StatefulBuilder(
            builder: (context, setState) => Center(
              child: HyperIconButton(
                icon: const HyperIcon(HyperIcons.home),
                semanticLabel: 'Home',
                isSelected: on,
                onPressed: () => setState(() => on = !on),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await wait(tester);
    // Beside the icon.
    final place =
        tester.getCenter(find.byType(HyperIconButton)) - const Offset(0, 15);
    Future<double> light() async =>
        colorAt(tester, await seen(tester), place).computeLuminance();
    final before = await light();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    var darkest = before;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      darkest = math.min(darkest, await light());
    }
    expect(on, isTrue);
    expect(await light(), greaterThan(before));
    expect(darkest, greaterThan(before - 0.01));
    await clear(tester);
  });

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

  for (final theme in [HyperThemeData.light(), HyperThemeData.dark()]) {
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
              return HyperPagination(
                page: page,
                pageCount: 5,
                onChanged: (_) {},
              );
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
      await tester.tap(find.byType(HyperThumbnail));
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
      HyperListGroup(
        children: [
          const HyperListTile(title: Text('Monday')),
          HyperListTile(
            focusNode: node,
            title: const Text('Tuesday'),
            onTap: () {},
          ),
          const HyperListTile(title: Text('Wednesday')),
        ],
      ),
    );
    final row = tester.getRect(
      find.ancestor(
        of: find.text('Tuesday'),
        matching: find.byType(HyperListTile),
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
}
