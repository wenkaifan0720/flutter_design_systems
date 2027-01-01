// Round the ball of a radio button it is pale, chosen or not. On the way from one
// to the other it was as dark as the track for a moment.
import 'dart:math' as math;

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final chosen in [true, false]) {
    testWidgets(
      'a radio button stays pale as it goes ${chosen ? 'on' : 'off'}',
      (tester) async {
        final picture = GlobalKey();
        Widget page(bool chosen) => ClayApp(
          home: Center(
            child: RepaintBoundary(
              key: picture,
              child: ClayRadioMark(chosen: chosen, states: const {}),
            ),
          ),
        );
        // Between the ball and the rim, at the foot.
        Future<double> pale() async {
          final box =
              picture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = box.toImageSync();
          final bytes = (await tester.runAsync(() => image.toByteData()))!;
          final at =
              ((box.size.height * .83).floor() * image.width +
                  image.width ~/ 2) *
              4;
          image.dispose();
          return Color.fromARGB(
            255,
            bytes.getUint8(at),
            bytes.getUint8(at + 1),
            bytes.getUint8(at + 2),
          ).computeLuminance();
        }

        await tester.pumpWidget(page(!chosen));
        await tester.pumpAndSettle();
        final before = await pale();
        await tester.pumpWidget(page(chosen));
        var least = 1.0;
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          least = math.min(least, await pale());
        }
        await tester.pumpAndSettle();
        expect(least, greaterThan(math.min(before, await pale()) - .1));
      },
    );
  }
}
