// The steps of a square box's bevel are drawn as boxes. Clipped as one outline
// with a hole, the web's engine drew a picture of every bevel in every frame of
// a scroll.
import 'dart:ui' show PictureRecorder;

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show retroDesktopBevelStep;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/box_step.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('no square bevel is clipped, ${brightness.name}', (
      tester,
    ) async {
      final classic = RetroDesktopThemeData.classic(brightness);
      await tester.pumpWidget(
        RetroDesktopApp(
          theme: classic.copyWith(appearance: RetroDesktopAppearance.chisel),
          home: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RetroDesktopButton(const Text('Save'), onPressed: () {}),
                const SizedBox(
                  width: 200,
                  child: RetroDesktopTextField(labelText: 'Name'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final canvas = TestRecordingCanvas();
      for (final part in [RetroDesktopButton, RetroDesktopTextField]) {
        tester
            .renderObject(find.byType(part))
            .paint(TestRecordingPaintingContext(canvas), Offset.zero);
      }
      final holed = canvas.invocations.where(
        (call) => switch ((
          call.invocation.memberName,
          call.invocation.positionalArguments.firstOrNull,
        )) {
          (#clipPath, final Path path) => path.fillType == PathFillType.evenOdd,
          _ => false,
        },
      );
      expect(canvas.invocations, isNotEmpty);
      expect(holed, isEmpty);
    });
  }

  testWidgets('a square step is what its outline drew', (tester) async {
    const light = Color(0xFFFFFFFF), shade = Color(0x80404040);
    Future<List<int>> pixels(double scale, void Function(Canvas) draw) async {
      final recorder = PictureRecorder();
      draw(Canvas(recorder)..scale(scale));
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (40 * scale).ceil(),
        (32 * scale).ceil(),
      );
      picture.dispose();
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    }

    for (final scale in [1.0, 2.0, 3.0]) {
      for (final fromRight in [false, true]) {
        for (final (outer, step) in [
          (const Rect.fromLTWH(4, 4, 24, 16), 1.0),
          (const Rect.fromLTWH(4, 4, 24, 16), 3.0),
          // Closed over: as thin as its two sides, and thinner.
          (const Rect.fromLTWH(4, 4, 24, 2), 1.0),
          (const Rect.fromLTWH(4, 4, 24, 1), 1.0),
        ]) {
          final inner = outer.deflate(step);
          final (boxes, outline) = (await tester.runAsync(
            () async => (
              await pixels(
                scale,
                (canvas) => retroDesktopBoxStep(
                  canvas,
                  outer,
                  inner,
                  litFromRight: fromRight,
                  light: light,
                  shade: shade,
                ),
              ),
              await pixels(
                scale,
                (canvas) => retroDesktopBevelStep(
                  canvas,
                  Path()..addRect(outer),
                  inner.isEmpty ? Path() : (Path()..addRect(inner)),
                  Offset(fromRight ? -step : step, step),
                  light,
                  shade,
                ),
              ),
            ),
          ))!;
          expect(boxes, outline, reason: '$scale $fromRight $outer $step');
        }
      }
    }
  });
}
