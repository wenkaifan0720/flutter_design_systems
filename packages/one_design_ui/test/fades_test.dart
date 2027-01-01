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
}
