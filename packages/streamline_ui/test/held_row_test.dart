// A row taken up in a reorderable list hides the rows it passes over.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

const _red = Color(0xFFFF0000);

void main() {
  testWidgets('a held row hides the row under it', (tester) async {
    final picture = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: picture,
        child: StreamlineApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: StreamlineReorderableList<String>(
              items: const ['Market', 'Pier'],
              onReorder: (_, _) {},
              labelOf: (item) => item,
              itemBuilder: (context, item) => item == 'Pier'
                  ? const SizedBox(
                      key: ValueKey('red'),
                      height: 56,
                      child: ColoredBox(color: _red),
                    )
                  : Text(item),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final red = tester.getRect(find.byKey(const ValueKey('red')));
    Future<Color> at(Offset spot) async {
      final boundary =
          picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final (bytes, width) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        final width = image.width;
        image.dispose();
        return (data!, width);
      }))!;
      final i = (spot.dy.round() * width + spot.dx.round()) * 4;
      return Color.fromARGB(
        bytes.getUint8(i + 3),
        bytes.getUint8(i),
        bytes.getUint8(i + 1),
        bytes.getUint8(i + 2),
      );
    }

    final spot = red.topCenter + const Offset(0, 8);
    expect(await at(spot), _red);

    final hold = await tester.startGesture(Offset(red.center.dx, red.top - 30));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 5; i++) {
      await hold.moveBy(const Offset(0, 5));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final now = await at(spot);
    expect(
      now.g,
      greaterThan(0.5),
      reason: 'the red row is seen through the held one: $now',
    );
    await hold.up();
    await tester.pumpAndSettle();
  });
}
