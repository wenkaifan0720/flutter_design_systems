import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/src/internal/drawn_pixels.dart';

void main() {
  const page = Key('page');
  Widget filled(Color color) => Center(
    child: RepaintBoundary(
      key: page,
      child: SizedBox.square(dimension: 20, child: ColoredBox(color: color)),
    ),
  );
  Future<DrawnPixels> read(WidgetTester tester, {double ratio = 1}) =>
      DrawnPixels.read(
        tester.renderObject<RenderRepaintBoundary>(find.byKey(page)),
        ratio,
        tester.runAsync,
      );

  testWidgets('a page is drawn once a frame for all who read it', (t) async {
    await t.pumpWidget(filled(const Color(0xFFFF0000)));
    final red = await read(t);
    expect(await read(t), same(red));
    final large = await read(t, ratio: 2);
    expect((red.width, large.width), (20, 40));
    expect(await read(t), same(red));
    expect(await read(t, ratio: 2), same(large));
  });

  testWidgets('the next frame is drawn anew', (t) async {
    await t.pumpWidget(filled(const Color(0xFFFF0000)));
    final red = await read(t);
    await t.pumpWidget(filled(const Color(0xFF0000FF)));
    final blue = await read(t);
    expect((red.ground, blue.ground), (0xFF0000FF, 0x0000FFFF));
  });

  testWidgets('what waits for a frame is refused, read before or not', (
    t,
  ) async {
    await t.pumpWidget(filled(const Color(0xFFFF0000)));
    await read(t);
    t.renderObject<RenderRepaintBoundary>(find.byKey(page)).markNeedsPaint();
    await expectLater(read(t), throwsStateError);
    await t.pump();
  });
}
