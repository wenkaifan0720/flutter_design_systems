// PixelFileUpload dithers while a file is dragged over it, and its dotted
// line goes solid: a file over it shows more than a pointer resting on it.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// The part as it paints, and its size, with a file dragged over it or not.
Future<(Size, List<int>)> _paint(
  WidgetTester tester, {
  required bool dragging,
  bool hovered = false,
}) async {
  final key = GlobalKey();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(500, 400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PixelApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 360,
          child: RepaintBoundary(
            key: key,
            child: PixelFileUpload(
              buttonLabel: const Text('Choose a file'),
              onPressed: () {},
              dragging: dragging,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  TestGesture? mouse;
  if (hovered) {
    mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(PixelFileUpload)));
    await tester.pumpAndSettle();
  }
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List().toList();
  });
  // The pointer leaves before the next picture.
  if (mouse != null) {
    await mouse.removePointer();
    await tester.pumpAndSettle();
  }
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

  testWidgets('a file over it shows more than a resting pointer', (
    tester,
  ) async {
    final (_, hovered) = await _paint(tester, dragging: false, hovered: true);
    final (_, rest) = await _paint(tester, dragging: false);
    final (_, over) = await _paint(tester, dragging: true);
    // The pointer did rest on it: its dither shows.
    expect(hovered, isNot(equals(rest)));
    expect(over, isNot(equals(hovered)));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
