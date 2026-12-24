// The shade inside a sunken edge is drawn with boxes. Drawn as one blurred
// outline with a hole, the web's engine made a picture of it for every place a
// scroll took it to: some 250 MB of them after a short scroll on a phone.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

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
        StudioApp(
          theme: StudioThemeData.light(),
          darkTheme: StudioThemeData.dark(),
          brightness: brightness,
          home: Center(
            child: SizedBox(
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StudioTextField(labelText: 'Name'),
                  StudioSwitch(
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
}
