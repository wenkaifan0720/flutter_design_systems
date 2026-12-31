// A gauge in a box that is wider or narrower than its own size.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart' show RawGauge;

void main() {
  for (final width in [340.0, 100.0]) {
    testWidgets('it stays round at a width of ${width.round()}', (t) async {
      Future<Rect> gaugeIn(double? width) async {
        await t.pumpWidget(
          PolariscopeApp(
            debugShowCheckedModeBanner: false,
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: const PolariscopeGauge(value: 0.7),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        return t.getRect(find.byType(RawGauge));
      }

      final own = await gaugeIn(null);
      final set = await gaugeIn(width);
      expect(set.width, moreOrLessEquals(math.min(own.width, width)));
      expect(
        set.size.aspectRatio,
        moreOrLessEquals(own.size.aspectRatio, epsilon: 0.01),
      );
      expect(set.center.dx, moreOrLessEquals(width / 2));
    });
  }
}
