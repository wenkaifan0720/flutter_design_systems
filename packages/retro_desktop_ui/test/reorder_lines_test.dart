// One line between two rows of a reorderable list, also when the rows are list tiles.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
  for (final (name, row) in <(String, Widget Function(String))>[
    (
      'list tiles',
      (stop) => RetroDesktopListTile(title: Text(stop), onPressed: () {}),
    ),
    ('texts', Text.new),
  ]) {
    testWidgets('a reorderable list of $name', (tester) async {
      final picture = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: picture,
          child: retroDesktopApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 320,
                child: RetroDesktopReorderableListView<String>(
                  items: const ['Park', 'Market'],
                  labelOf: (stop) => stop,
                  onReorder: (_, _) {},
                  itemBuilder: (context, stop) => row(stop),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Down through the gap between the two words, right of both.
      final from = tester.getCenter(find.text('Park')).dy;
      final to = tester.getCenter(find.text('Market')).dy;
      final down = await _drawn(tester, picture, [
        for (var y = from; y < to; y++) Offset(200, y),
      ]);
      expect(down.where((color) => color != down.first), hasLength(1));
    });
  }
}
