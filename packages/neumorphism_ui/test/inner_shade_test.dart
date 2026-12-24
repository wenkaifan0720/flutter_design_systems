// The shade inside a sunken edge is drawn with boxes. Drawn as one blurred
// outline with a hole, the web's engine made a picture of it for every place a
// scroll took it to: some 250 MB of them after a short scroll on a phone.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_parts.dart'
    show neumorphicPaintPressed;
import 'package:neumorphism_ui/neumorphism_ui.dart';

/// Everything the parts on the page draw, each on a canvas of its own.
List<Invocation> _drawn(WidgetTester tester) {
  final canvas = TestRecordingCanvas();
  for (final part in tester.renderObjectList<RenderCustomPaint>(
    find.byType(CustomPaint),
  )) {
    part.painter?.paint(canvas, part.size);
    part.foregroundPainter?.paint(canvas, part.size);
  }
  return [for (final call in canvas.invocations) call.invocation];
}

/// Whether [call] is a blurred outline with a hole in it.
bool _blurredHole(Invocation call) =>
    switch ((call.memberName, call.positionalArguments)) {
      (#drawPath, [final Path path, final Paint paint]) =>
        path.fillType == PathFillType.evenOdd && paint.maskFilter != null,
      _ => false,
    };

/// Whether [call] takes a soft box out of a shade laid before it.
bool _softBox(Invocation call) =>
    switch ((call.memberName, call.positionalArguments)) {
      (#drawRRect, [RRect(), final Paint paint]) =>
        paint.blendMode == BlendMode.dstOut && paint.maskFilter != null,
      _ => false,
    };

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a sunken edge is shaded with boxes, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        NeumorphicApp(
          theme: NeumorphicThemeData.light(),
          darkTheme: NeumorphicThemeData.dark(),
          brightness: brightness,
          home: Center(
            child: SizedBox(
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const NeumorphicTextField(labelText: 'Name'),
                  NeumorphicSwitch(
                    value: false,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final calls = _drawn(tester);
      expect(calls.where(_softBox), isNotEmpty);
      expect(calls.where(_blurredHole), isEmpty);
    });
  }

  // A segment at a bank's end is round on one side only: no soft box has such
  // corners, so its shade stays one outline.
  test('a shape with corners of two kinds keeps its own outline', () {
    const box = Rect.fromLTWH(0, 0, 80, 40);
    for (final (corners, boxes) in [
      (BorderRadius.circular(12), true),
      (const BorderRadius.horizontal(left: Radius.circular(12)), false),
    ]) {
      final canvas = TestRecordingCanvas();
      neumorphicPaintPressed(
        canvas,
        NeumorphicRoundedBorder(borderRadius: corners).getOuterPath(box),
        NeumorphicThemeData.light().colors,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
      );
      final calls = [for (final call in canvas.invocations) call.invocation];
      expect(calls.where(_softBox).length, boxes ? 2 : 0, reason: '$corners');
      expect(calls.where(_blurredHole).length, boxes ? 0 : 2);
    }
  });
}
