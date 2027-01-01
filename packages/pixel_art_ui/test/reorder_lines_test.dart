// The dots between two rows of a reorderable list stay in the list as a row is lifted.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

/// What is drawn at each of [spots].
Future<List<Color>> _drawn(
  WidgetTester tester,
  GlobalKey picture,
  Iterable<Offset> spots,
) async {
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
  Color at(Offset spot) {
    final i = (spot.dy.floor() * width + spot.dx.floor()) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  return [for (final spot in spots) at(spot)];
}

void main() {
  testWidgets('a lifted row has no dots at its foot', (tester) async {
    final picture = GlobalKey();
    late double unit;
    await tester.pumpWidget(
      RepaintBoundary(
        key: picture,
        child: host(
          Builder(
            builder: (context) {
              unit = PixelGrid.of(context).unit;
              return PixelReorderableList<String>(
                items: const ['Park', 'Market', 'Pier'],
                labelOf: (stop) => stop,
                longPressToDrag: true,
                onReorder: (_, _) {},
                itemBuilder: (context, stop) => SizedBox(
                  key: ValueKey(stop),
                  height: 30 * unit,
                  // Something to press.
                  child: const ColoredBox(color: Color(0x00000000)),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Along the foot of a row, in the middle of its last line of pixels.
    final market = find.byKey(const ValueKey('Market'));
    Future<Set<Color>> foot() async {
      final row = tester.getRect(market);
      return (await _drawn(tester, picture, [
        for (var i = 0; i < 20; i++)
          Offset(row.left + (20 + i + .5) * unit, row.bottom + 2.5 * unit),
      ])).toSet();
    }

    expect(await foot(), hasLength(2), reason: 'dots in the list');
    final place = tester.getCenter(market);
    final hand = await tester.startGesture(place);
    await tester.pump(const Duration(seconds: 1));
    await hand.moveBy(Offset(0, 4 * unit));
    await tester.pumpAndSettle();
    expect(tester.getCenter(market).dy, greaterThan(place.dy));
    expect(await foot(), hasLength(1));
    await hand.up();
    await tester.pumpAndSettle();
    expect(await foot(), hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
