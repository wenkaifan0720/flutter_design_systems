// A slider's thumb stays within the slider's own edges at either end of its track, at rest, held and under the
// keyboard's focus (where it lifts up and to the start off a print down and to the end): nothing of it stands past the
// rail's ends. Left to right and right to left, at 100, 130, 160 and 200% text.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

const _frame = ValueKey('frame');

enum _State { rest, held, focused }

Widget _app(
  double scale,
  TextDirection direction,
  double value,
  FocusNode node,
) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: Directionality(
      textDirection: direction,
      child: ComicHost(child: child!),
    ),
  ),
  home: Scaffold(
    body: RepaintBoundary(
      key: _frame,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Align(
          alignment: Alignment.topCenter,
          child: ComicSlider(
            label: 'Text size',
            value: value,
            min: 1,
            max: 1.6,
            divisions: 6,
            focusNode: node,
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  late Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    bytes = data!.buffer.asUint8List();
  });
  return bytes;
}

// The slider's track: the 48-high box its rail and thumb are drawn in.
Rect _track(WidgetTester tester) => tester
    .renderObjectList<RenderCustomPaint>(
      find.descendant(
        of: find.byType(ComicSlider),
        matching: find.byType(CustomPaint),
      ),
    )
    .where((box) => box.size.height == 48)
    .map(
      (box) => MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      ),
    )
    .single;

void main() {
  setUpAll(loadComicFonts);

  for (final scale in [1.0, 1.3, 1.6, 2.0]) {
    for (final direction in TextDirection.values) {
      for (final atEnd in [false, true]) {
        for (final state in _State.values) {
          testWidgets('${(scale * 100).round()}% ${direction.name}, '
              "${atEnd ? 'at its end' : 'at its start'}, ${state.name}: "
              "the thumb stays within the slider's edges", (tester) async {
            tester.view.physicalSize = const Size(390, 400);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final node = FocusNode();
            addTearDown(node.dispose);
            // The ground: the thumb mid-track, at rest.
            await tester.pumpWidget(_app(scale, direction, 1.3, node));
            await tester.pumpAndSettle();
            final ground = await _pixels(tester);
            final value = atEnd ? 1.6 : 1.0;
            await tester.pumpWidget(_app(scale, direction, value, node));
            await tester.pumpAndSettle();
            final track = _track(tester);
            final rtl = direction == TextDirection.rtl;
            // The end of the track the value stands at, on screen.
            final right = atEnd != rtl;
            TestGesture? hold;
            switch (state) {
              case _State.rest:
                break;
              case _State.held:
                hold = await tester.startGesture(
                  Offset(
                    right ? track.right - 12 : track.left + 12,
                    track.center.dy,
                  ),
                );
                for (var i = 0; i < 4; i++) {
                  await hold.moveBy(Offset(right ? 8 : -8, 0));
                  await tester.pump();
                }
              case _State.focused:
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                node.requestFocus();
            }
            await tester.pumpAndSettle();
            if (state == _State.focused) expect(node.hasPrimaryFocus, isTrue);
            final now = await _pixels(tester);
            final frame = tester.getTopLeft(find.byKey(_frame));
            final width = tester.getSize(find.byKey(_frame)).width.round();
            final inside = track.shift(-frame);
            var past = 0;
            double? farthest;
            for (var p = 0; p < now.length; p += 4) {
              if ((now[p] - ground[p]).abs() < 3 &&
                  (now[p + 1] - ground[p + 1]).abs() < 3 &&
                  (now[p + 2] - ground[p + 2]).abs() < 3) {
                continue;
              }
              final x = (p ~/ 4) % width + .5;
              // The slider's words (its name, its value) stand above the track, within its span.
              if (x >= inside.left && x <= inside.right) continue;
              past++;
              final by = x < inside.left ? inside.left - x : x - inside.right;
              if (farthest == null || by > farthest) farthest = by;
            }
            expect(
              past,
              0,
              reason:
                  'nothing of the thumb past the track ($past px, up to $farthest px out)',
            );
            await hold?.up();
            await tester.pumpAndSettle();
          });
        }
      }
    }
  }
}
