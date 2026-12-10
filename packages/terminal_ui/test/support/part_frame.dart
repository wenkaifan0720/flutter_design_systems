// A part shown for a state check: in a theme and a reading direction, inside
// a frame whose pixels a test reads; and how far the pixels in one ring or
// box of it moved between two frames.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'painted.dart';
import 'plain_page.dart';

/// The frame [showPart] draws in.
const partFrame = ValueKey('part frame');

/// Shows [part], [width] wide, in [brightness] and [direction].
Future<void> showPart(
  WidgetTester tester,
  Widget part, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double width = 320,
}) async {
  tester.view
    ..physicalSize = const Size(480, 640)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      home: TermHost(
        brightness: brightness,
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: RepaintBoundary(
              key: partFrame,
              child: plainPage(
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(width: width, child: part),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await settleParts(tester);
}

/// Lets the parts' motion end (a caret's blink keeps going, so frames are
/// pumped rather than settled).
Future<void> settleParts(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The frame's pixels, and its width.
Future<(Uint8List, int)> partPixels(WidgetTester tester) async => (
  await paintedPixels(tester, find.byKey(partFrame)),
  tester.getSize(find.byKey(partFrame)).width.round(),
);

/// [box] in the frame's coordinates.
Rect inPartFrame(WidgetTester tester, Rect box) =>
    box.shift(-tester.getTopLeft(find.byKey(partFrame)));

/// How far the pixels within [outer] but outside [hole] moved from [rest] to
/// [now], in a frame [width] pixels wide.
PaintedChange ringChange(
  Uint8List rest,
  Uint8List now,
  int width,
  Rect outer, [
  Rect? hole,
]) {
  var strong = 0;
  var any = 0;
  var most = 0;
  var pixels = 0;
  final height = rest.length ~/ (4 * width);
  for (var y = outer.top.floor(); y < outer.bottom.ceil(); y++) {
    if (y < 0 || y >= height) continue;
    for (var x = outer.left.floor(); x < outer.right.ceil(); x++) {
      if (x < 0 || x >= width) continue;
      if (hole != null && hole.contains(Offset(x + .5, y + .5))) continue;
      final i = (y * width + x) * 4;
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        if (d > move) move = d;
      }
      if (move > 24) strong++;
      if (move > 8) any++;
      if (move > most) most = move;
      pixels++;
    }
  }
  return (
    strong: pixels == 0 ? 0 : 100 * strong / pixels,
    any: pixels == 0 ? 0 : 100 * any / pixels,
    most: most,
  );
}

/// How far what [part] finds moved from [rest] to [now], over its box grown
/// by [grow] (its edge and what lies just outside it).
PaintedChange boxChange(
  WidgetTester tester,
  (Uint8List, int) rest,
  (Uint8List, int) now,
  Finder part, {
  double grow = 2,
}) {
  final box = inPartFrame(tester, tester.getRect(part));
  return ringChange(rest.$1, now.$1, rest.$2, box.inflate(grow));
}
