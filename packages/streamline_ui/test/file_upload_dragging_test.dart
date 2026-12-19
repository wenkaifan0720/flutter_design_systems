// StreamlineFileUpload's lamp lights while a file is dragged over it, and
// the whole well answers: its rim lights and the lamp pools in its face.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

/// The part as it paints, and its size, with a file dragged over it or not.
Future<(Size, List<int>)> _paint(
  WidgetTester tester, {
  required bool dragging,
}) async {
  final key = GlobalKey();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(500, 400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StreamlineApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 360,
          child: RepaintBoundary(
            key: key,
            child: StreamlineFileUpload(
              buttonLabel: 'Add files',
              onPressed: () {},
              dragging: dragging,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List().toList();
  });
  return (box.size, bytes!);
}

void main() {
  testWidgets('a file dragged over it lights it, in place', (tester) async {
    final (restSize, rest) = await _paint(tester, dragging: false);
    final (overSize, over) = await _paint(tester, dragging: true);
    expect(overSize, restSize);
    expect(over, isNot(equals(rest)));
    final (_, again) = await _paint(tester, dragging: false);
    expect(again, equals(rest));
  });

  testWidgets('the whole well answers, not only its lamp', (tester) async {
    final (_, rest) = await _paint(tester, dragging: false);
    final (_, over) = await _paint(tester, dragging: true);
    var changed = 0;
    for (var i = 0; i < rest.length; i += 4) {
      final d =
          (rest[i] - over[i]).abs() +
          (rest[i + 1] - over[i + 1]).abs() +
          (rest[i + 2] - over[i + 2]).abs();
      if (d > 12) changed++;
    }
    // The corner lamp alone is under 1% of the well.
    expect(changed / (rest.length / 4), greaterThan(0.2));
  });
}
