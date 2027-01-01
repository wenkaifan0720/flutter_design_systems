import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the line of a popover goes round its arrow as wide as it is', (
    tester,
  ) async {
    // Only high contrast has a line there that can be seen.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final up in [true, false]) {
      await tester.pumpWidget(
        Fluent2App(
          brightness: Brightness.light,
          home: Center(
            child: Fluent2Flyout(
              arrowAt: 60,
              arrowUp: up,
              child: const SizedBox(width: 120, height: 40),
            ),
          ),
        ),
      );
      final arrow = tester.renderObject(
        find
            .descendant(
              of: find.byType(Fluent2Flyout),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      expect(
        arrow,
        paints
          ..path(style: PaintingStyle.fill)
          ..path(style: PaintingStyle.stroke, strokeWidth: 1),
        reason: up ? 'above' : 'below',
      );
    }
  });
}
