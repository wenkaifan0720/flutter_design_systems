// A focused part whose surface comes or goes, such as a row of a tree that is
// chosen, never lights up as a whole: the light stays round it or behind its
// words.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final depth in [StudioDepth.raised, StudioDepth.sunk]) {
      testWidgets('${depth.name}, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(400, 120)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final frame = GlobalKey();
        // How much warmer than cold the middle of the part is.
        Future<int> warmth(double presence) async {
          await tester.pumpWidget(
            StudioApp(
              debugShowCheckedModeBanner: false,
              brightness: brightness,
              home: RepaintBoundary(
                key: frame,
                child: Builder(
                  builder: (context) {
                    final c = StudioTheme.of(context).colors;
                    final part = depth == StudioDepth.raised
                        ? c.keyDecoration
                        : c.recessDecoration;
                    return ColoredBox(
                      color: c.panel,
                      child: Center(
                        child: StudioSurface(
                          decoration: part.copyWith(
                            presence: presence,
                            focus: c.focusRing,
                          ),
                          child: const SizedBox(width: 320, height: 40),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final drawn = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(frame),
          );
          return (await tester.runAsync(() async {
            final image = await drawn.toImage();
            final data = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            final at = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
            image.dispose();
            return data.getUint8(at) - data.getUint8(at + 2);
          }))!;
        }

        final most = math.max(await warmth(0), await warmth(1));
        for (final presence in [0.02, 0.25, 0.5, 0.75, 0.98]) {
          expect(
            await warmth(presence),
            lessThanOrEqualTo(most + 3),
            reason: 'at $presence',
          );
        }
      });
    }
  }
}
