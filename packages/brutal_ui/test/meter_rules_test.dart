// A meter's full run keeps its rules: between two full cells the rule is the
// meter's ground, whole and as wide as every other, on device pixels at
// every pixel ratio. The cells' fractional edges drew faint, doubled or
// missing seams there.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';

int _rgba(Color c) =>
    (c.r * 255).round() << 24 |
    (c.g * 255).round() << 16 |
    (c.b * 255).round() << 8 |
    (c.a * 255).round();

void main() {
  for (final ratio in const [1.0, 1.5, 2.0, 3.0]) {
    testWidgets('a full run keeps whole, even rules at ${ratio}x', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(420 * ratio, 200 * ratio)
        ..devicePixelRatio = ratio;
      addTearDown(tester.view.reset);
      const bar = Key('bar');
      await tester.pumpWidget(
        const BrutalApp(
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: bar,
              child: SizedBox(
                width: 347,
                child: BrutalMeter(
                  value: 118,
                  max: 160,
                  label: Text('Hours used'),
                  valueText: '118h of 160h',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final theme = BrutalTheme.of(tester.element(find.byType(BrutalMeter)));
      final full = _rgba(theme.colors.foreground);
      final ground = _rgba(theme.colors.surface);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(bar),
      );
      final image = (await tester.runAsync(
        () => boundary.toImage(pixelRatio: ratio),
      ))!;
      final bytes = (await tester.runAsync(() => image.toByteData()))!;
      image.dispose();
      // The row through the middle of the bar, the meter's foot.
      final y = (image.height - 10 * ratio).round();
      int at(int x) => bytes.getUint32((y * image.width + x) * 4);
      // Inside the bar's frame, from its first cell.
      var x = (theme.borderWidth * ratio).ceil() + 1;
      final runs = <(int colour, int length)>[];
      final room = (3 * theme.borderWidth * ratio).ceil();
      while (x < image.width) {
        final colour = at(x);
        var length = 0;
        while (x < image.width && at(x) == colour) {
          x++;
          length++;
        }
        // The first empty cell: the run is over.
        if (colour == ground && length > room) break;
        runs.add((colour, length));
      }
      expect(runs.map((r) => r.$1).toSet(), {
        full,
        ground,
      }, reason: 'the full run is the fill and its rules, nothing between');
      final rules = [
        for (final (colour, length) in runs)
          if (colour == ground) length,
      ];
      final cells = [
        for (final (colour, length) in runs.take(runs.length - 1))
          if (colour == full) length,
      ];
      // 118 of 160 is 7 of the 10 cells: 6 rules inside the run.
      expect(rules, hasLength(6));
      expect(rules.toSet(), hasLength(1), reason: 'every rule as wide');
      expect(
        cells.reduce((a, b) => a > b ? a : b) -
            cells.reduce((a, b) => a < b ? a : b),
        lessThanOrEqualTo(1),
        reason: 'the cells as wide, to a device pixel',
      );
    });
  }
}
