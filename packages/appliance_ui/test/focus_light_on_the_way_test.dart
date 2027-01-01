// As a key with the keyboard focus goes down, the light under it gives way to the one inside it. Halfway it had the small
// lamp of a text button in its middle. A text button that comes up again had the light of a raised key for a moment, which
// showed through its clear face.
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:appliance_ui/src/appliance/material.dart'
    show paintApplianceSurface;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder, RawCornerStyle;

const Rect _face = Rect.fromLTWH(20, 20, 100, 40);

void main() {
  final colors = ApplianceThemeData.light().colors;

  void paint(Canvas canvas, ApplianceSurfaceDecoration decoration) =>
      paintApplianceSurface(canvas, _face, decoration, colors);

  int lamps(ApplianceSurfaceDecoration decoration) {
    final canvas = TestRecordingCanvas();
    paint(canvas, decoration);
    return canvas.invocations
        .where((call) => call.invocation.memberName == #drawCircle)
        .length;
  }

  // How much light there is just below the face: the alpha of its pixel.
  Future<int> below(ApplianceSurfaceDecoration decoration) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), decoration);
    final picture = recorder.endRecording();
    final image = await picture.toImage(140, 90);
    final bytes = (await image.toByteData())!;
    image.dispose();
    picture.dispose();
    final x = _face.center.dx.round(), y = _face.bottom.round() + 3;
    return bytes.getUint8((y * 140 + x) * 4 + 3);
  }

  for (final style in [RawCornerStyle.round, RawCornerStyle.bevel]) {
    ApplianceSurfaceDecoration lit(ApplianceSurfaceDecoration decoration) =>
        decoration.copyWith(
          focus: colors.focus,
          shape: style == RawCornerStyle.round
              ? null
              : RawCornerBorder(
                  style: style,
                  borderRadius: BorderRadius.circular(10),
                ),
        );
    final up = lit(ApplianceSurfaceDecoration.key(colors));
    final down = lit(ApplianceSurfaceDecoration.keyDown(colors));
    final printed = lit(
      ApplianceSurfaceDecoration(
        top: colors.keyTop.withValues(alpha: 0),
        bottom: colors.keyBottom.withValues(alpha: 0),
      ),
    );

    testWidgets('at rest, ${style.name}', (tester) async {
      await tester.runAsync(() async {
        expect(lamps(up), 0);
        expect(await below(up), greaterThan(100));
        expect(lamps(down), 0);
        expect(lamps(printed), 1);
        // Only the edge of the lamp's own glow.
        expect(await below(printed), lessThan(30));
      });
    });

    test('a key that goes down or comes up, ${style.name}', () {
      for (final (from, to) in [(up, down), (down, up)]) {
        for (var t = 0.0; t <= 1; t += 0.02) {
          final now = ApplianceSurfaceDecoration.lerp(from, to, t);
          expect(lamps(now), 0, reason: 'lift ${now.lift}');
          // Turned back on its way, it is still a key.
          for (var back = 0.0; back < 1; back += 0.1) {
            final turned = ApplianceSurfaceDecoration.lerp(now, from, back);
            expect(lamps(turned), 0, reason: 'back, lift ${turned.lift}');
          }
        }
      }
    });

    testWidgets('a text button that comes up, ${style.name}', (tester) async {
      await tester.runAsync(() async {
        // Its spring goes a little further than it will stay.
        for (final t in [1.0, 1.02, 1.05]) {
          final now = ApplianceSurfaceDecoration.lerp(
            printed.copyWith(
              top: colors.keyDownTop,
              bottom: colors.keyDownBottom,
              lift: -0.6,
            ),
            printed,
            t,
          );
          expect(lamps(now), 1, reason: 'at $t');
          expect(await below(now), lessThan(30), reason: 'at $t');
        }
      });
    });
  }
}
