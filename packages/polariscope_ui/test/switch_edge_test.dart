// The line round a switch comes and goes with the turn. It was gone in the first picture and back in the last.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  for (final day in [true, false]) {
    testWidgets('the edge of a switch fades, ${day ? 'light' : 'dark'}', (
      tester,
    ) async {
      var on = true;
      await tester.pumpWidget(
        host(
          day: day,
          StatefulBuilder(
            builder: (context, setState) => RepaintBoundary(
              child: PolariscopeSwitch(
                value: on,
                onChanged: (next) => setState(() => on = next),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // How light the middle of its upper edge is, from 0 to 1.
      Future<double> edge() async {
        final box = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(PolariscopeSwitch),
                matching: find.byType(RepaintBoundary),
              )
              .first,
        );
        return (await tester.runAsync(() async {
          final image = await box.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          ))!;
          // The pill is 30 high.
          final at =
              (((image.height - 30) ~/ 2) * image.width + image.width ~/ 2) * 4;
          image.dispose();
          return [for (var i = 0; i < 3; i++) data.getUint8(at + i)]
                  .reduce((a, b) => a + b) /
              765;
        }))!;
      }

      for (var turn = 0; turn < 2; turn++) {
        await tester.tap(find.byType(PolariscopeSwitch));
        await tester.pump();
        var last = await edge();
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 4));
          final now = await edge();
          expect(
            now,
            closeTo(last, .2),
            reason: 'turned ${on ? 'on' : 'off'}, picture $i',
          );
          last = now;
        }
      }
    });
  }
}
