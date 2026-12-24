// The engine of a web build without WebAssembly draws a picture of every eased
// outline it clips to or fills, in every frame of a scroll. Clay's own corners
// are plain round ones there, and eased everywhere else.
import 'package:clay_ui/clay_parts.dart';
import 'package:clay_ui/src/clay/shared/plain_corners.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => clayPlainCorners = false);

  const box = Rect.fromLTWH(0, 0, 200, 120);
  for (final plain in [true, false]) {
    final where = plain ? 'without WebAssembly' : 'elsewhere';

    test('a part is drawn, clipped and cut in one corner $where', () {
      clayPlainCorners = plain;
      final canvas = TestRecordingCanvas();
      clayDrawShape(canvas, box, 24, Paint());
      clayClipShape(canvas, box, 24);
      expect(
        [for (final call in canvas.invocations) call.invocation.memberName],
        plain
            ? [#drawRRect, #clipRRect]
            : [#drawRSuperellipse, #clipRSuperellipse],
      );
      final path = Path();
      clayAddShape(path, box, 24);
      final round = Path()
        ..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(24)));
      var same = true;
      for (var x = 0.0; x < 30; x += .25) {
        for (var y = 0.0; y < 30; y += .25) {
          same &= path.contains(Offset(x, y)) == round.contains(Offset(x, y));
        }
      }
      expect(same, plain);
    });

    testWidgets('no part of a page clips to an eased corner $where', (
      tester,
    ) async {
      clayPlainCorners = plain;
      await tester.pumpWidget(
        ClayApp(
          theme: ClayThemeData.light(),
          home: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClayCard(child: SizedBox(width: 200, height: 80)),
                ClayButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final canvas = TestRecordingCanvas();
      for (final part in [ClayCard, ClayButton]) {
        tester
            .renderObject(find.byType(part))
            .paint(TestRecordingPaintingContext(canvas), Offset.zero);
      }
      final eased = canvas.invocations.where(
        (call) =>
            call.invocation.positionalArguments.firstOrNull is RSuperellipse,
      );
      expect(eased, plain ? isEmpty : isNotEmpty);
    });
  }
}
