// Two months side by side: the last row of the one with fewer weeks has a line
// below it, as every row has.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/foundation.dart' show ByteData;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a month with fewer weeks has a line below its last row', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(900, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      BrutalApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: BrutalCalendar.range(
                // January 2027 has six weeks and February five.
                firstDate: DateTime(2027),
                lastDate: DateTime(2027, 12, 31),
                currentDate: DateTime(2027),
                months: 2,
                onRangeChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double lightBelow(Finder day, ByteData bytes, int width) {
      final cell = tester.getRect(
        find.ancestor(of: day, matching: find.byType(CustomPaint)).first,
      );
      var darkest = 1.0;
      for (var y = cell.center.dy.ceil() + 12; y < cell.bottom + 3; y++) {
        final at = (y * width + cell.center.dx.round()) * 4;
        darkest = math.min(darkest, bytes.getUint8(at) / 255);
      }
      return darkest;
    }

    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final (bytes, width) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      final width = image.width;
      image.dispose();
      return (bytes!, width);
    }))!;
    // The 28th of January has another row below it, that of February has none.
    for (final day in [find.text('28').first, find.text('28').last]) {
      expect(lightBelow(day, bytes, width), lessThan(.2));
    }
  });
}
