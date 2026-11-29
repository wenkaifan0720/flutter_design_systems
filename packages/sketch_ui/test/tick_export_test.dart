// The look's tick from the main library: an app whose whole row is the target
// (a selection mode) draws the tick a chosen menu row carries.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('an app draws the look\'s tick for a selection of its own', (
    tester,
  ) async {
    const key = ValueKey('tick');
    await pumpSketch(
      tester,
      Builder(
        builder: (context) => RepaintBoundary(
          key: key,
          child: CustomPaint(
            size: const Size.square(18),
            painter: SketchTickPainter(SketchTheme.of(context).colors.accent),
          ),
        ),
      ),
    );
    final painter = tester.widget<CustomPaint>(
      find.descendant(of: find.byKey(key), matching: find.byType(CustomPaint)),
    );
    expect(painter.painter, isA<SketchTickPainter>());
  });
}
