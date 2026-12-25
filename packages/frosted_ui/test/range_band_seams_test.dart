// The band of a chosen range is one even wash: where a day ends inside a pixel
// (320 wide, a day is 38.86) no darker line stands between two days.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

final _all = GlobalKey();

void main() {
  for (final direction in TextDirection.values) {
    for (final ratio in [1.0, 2.0, 3.0]) {
      testWidgets('at ${ratio}x, ${direction.name}', (tester) async {
        tester.view
          ..devicePixelRatio = ratio
          ..physicalSize = const Size(320, 568) * ratio;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _all,
            child: FrostedApp(
              builder: (context, app) =>
                  Directionality(textDirection: direction, child: app!),
              home: ColoredBox(
                color: const Color(0xffffffff),
                child: Center(
                  child: SizedBox(
                    width: 272,
                    child: FrostedDateRangePicker(
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2027),
                      value: RawDateRange(
                        DateTime(2026, 8, 11),
                        DateTime(2026, 8, 27),
                      ),
                      months: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The week from the 16th to the 22nd, wholly in the range: one line of
        // pixels between the figures' foot and the band's.
        final days = [
          for (var day = 16; day <= 22; day++)
            tester.getRect(find.text('$day').first),
        ];
        final row = days.first.bottom + 2;
        final left = days.map((rect) => rect.center.dx).reduce(_least);
        final right = days.map((rect) => rect.center.dx).reduce(_most);
        final boundary =
            _all.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final colours = (await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: ratio);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          ))!;
          final y = (row * ratio).round();
          final seen = <int>{
            for (
              var x = (left * ratio).round();
              x < (right * ratio).round();
              x++
            )
              bytes.getUint32((y * image.width + x) * 4),
          };
          image.dispose();
          return seen;
        }))!;
        expect(colours, hasLength(1));
        expect(colours, isNot(contains(0xffffffff)));
      });
    }
  }
}

double _least(double a, double b) => a < b ? a : b;
double _most(double a, double b) => a > b ? a : b;
