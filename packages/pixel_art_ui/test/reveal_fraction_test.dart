// A reveal shows the fraction of its child it is given, cut on a whole art
// pixel, whatever an art pixel's size.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  for (final (axis, fraction) in [
    (Axis.vertical, 0.5),
    (Axis.horizontal, 0.3),
  ]) {
    testWidgets('$fraction of a reveal along ${axis.name} shows that much', (
      tester,
    ) async {
      await tester.pumpWidget(
        PixelApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: PixelReveal(
              fraction: fraction,
              axis: axis,
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      final unit = PixelGrid.of(tester.element(find.byType(PixelReveal))).unit;
      expect(unit, greaterThan(1));
      final size = tester.getSize(find.byType(PixelReveal));
      final shown = axis == Axis.vertical ? size.height : size.width;
      expect(shown, (100 * fraction / unit).round() * unit);
    });
  }
}
