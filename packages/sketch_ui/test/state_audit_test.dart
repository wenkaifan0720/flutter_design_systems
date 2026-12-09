import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'support/painted.dart';

// The state audit's findings on Sketch: page dots and a table's page check
// answered neither the pointer nor a press, where every other small control
// takes the pencil wash; and a rating's focus, a hatch in the star's own
// ink, did not show on a filled star.

const _frame = ValueKey('frame');
const _away = Offset(799, 599);

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => SketchApp(
  brightness: brightness,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: Builder(
      builder: (context) => Align(
        alignment: Alignment.topCenter,
        // The paper inside the frame: a state is measured on it.
        child: RepaintBoundary(
          key: _frame,
          child: ColoredBox(
            color: SketchTheme.of(context).colors.paper,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _oneToOne(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// How many pixels of [box], a place on the screen, moved more than 8 levels
/// between two shots of the frame, how far they moved in all, and the most.
({int moved, int total, int most}) _moved(
  WidgetTester tester,
  Uint8List rest,
  Uint8List now,
  Rect box,
) {
  final region = box.shift(-tester.getTopLeft(find.byKey(_frame)));
  // A frame a fraction of a pixel wide is shot a whole pixel wider.
  final width = tester.getSize(find.byKey(_frame)).width.ceil();
  final height = rest.length ~/ 4 ~/ width;
  var moved = 0;
  var total = 0;
  var most = 0;
  for (var y = region.top.floor(); y < region.bottom.ceil(); y++) {
    if (y < 0 || y >= height) continue;
    for (var x = region.left.floor(); x < region.right.ceil(); x++) {
      if (x < 0 || x >= width) continue;
      final i = 4 * (y * width + x);
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        total += d;
        if (d > move) move = d;
      }
      if (move > 8) moved++;
      if (move > most) most = move;
    }
  }
  return (moved: moved, total: total, most: most);
}

/// The frame at rest, with the pointer [at] a place, and held there.
Future<({Uint8List rest, Uint8List hover, Uint8List held})> _point(
  WidgetTester tester,
  Offset at, {
  TestGesture? pointer,
}) async {
  await tester.pumpAndSettle();
  final rest = await _shot(tester);
  final mouse = pointer ?? await _mouse(tester);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  final hover = await _shot(tester);
  await mouse.down(at);
  await tester.pumpAndSettle();
  final held = await _shot(tester);
  await mouse.moveTo(_away);
  await mouse.up();
  await tester.pumpAndSettle();
  expect(await _shot(tester), rest, reason: 'the wash stayed after it');
  return (rest: rest, hover: hover, held: held);
}

void main() {
  // The cross that takes a label out of a tag field answered neither: it
  // takes the wash too, inside the tag's box.
  for (final brightness in Brightness.values) {
    testWidgets("a tag's cross takes the wash under the pointer, darker held "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          SketchTagInput<String>(
            labelText: 'Labels',
            options: const ['Work', 'Home'],
            values: const ['Work'],
            displayStringForOption: (name) => name,
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final cross = tester.getRect(find.bySemanticsLabel('Delete Work'));
      final mouse = await _mouse(tester);
      final shots = await _point(tester, cross.center, pointer: mouse);
      final hover = _moved(tester, shots.rest, shots.hover, cross);
      final held = _moved(tester, shots.rest, shots.held, cross);
      expect(hover.moved, greaterThan(100), reason: '$hover');
      expect(
        held.total,
        greaterThan(hover.total * 1.4),
        reason: 'held $held, under the pointer $hover',
      );
    });
  }

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('a page dot takes the wash under the pointer, darker held '
          '(${brightness.name}, ${direction.name})', (tester) async {
        _oneToOne(tester);
        await tester.pumpWidget(
          _app(
            SketchPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
            brightness: brightness,
            direction: direction,
          ),
        );
        final dots = find.byType(RawButton);
        expect(dots, findsNWidgets(3));
        final mouse = await _mouse(tester);
        for (final i in [0, 1]) {
          final cell = tester.getRect(dots.at(i));
          final shots = await _point(tester, cell.center, pointer: mouse);
          final hover = _moved(tester, shots.rest, shots.hover, cell);
          final held = _moved(tester, shots.rest, shots.held, cell);
          expect(hover.moved, greaterThan(100), reason: 'dot $i: $hover');
          expect(
            held.total,
            greaterThan(hover.total * 1.4),
            reason: 'dot $i held $held, under the pointer $hover',
          );
          // The wash keeps to the dot's own cell.
          for (final other in [0, 1, 2].where((o) => o != i)) {
            expect(
              _moved(
                tester,
                shots.rest,
                shots.held,
                tester.getRect(dots.at(other)).deflate(1),
              ).moved,
              0,
              reason: "dot $i's wash on dot $other",
            );
          }
        }
      });
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets("a table's page check takes the wash, darker held "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      final stock = SketchTableController<(String, int)>(
        rows: const [('Ink', 12), ('Paper', 4)],
        rowKey: (item) => item.$1,
        columns: [
          SketchDataColumn(id: 'item', label: 'Item', sortKey: (i) => i.$1),
        ],
      );
      addTearDown(stock.dispose);
      await tester.pumpWidget(
        _app(
          SketchDataTable<(String, int)>(
            controller: stock,
            selectable: true,
            cell: (item, column) => item.$1,
          ),
          brightness: brightness,
        ),
      );
      final box = tester.getRect(find.byType(SketchCheckbox).first);
      final shots = await _point(tester, box.center);
      final around = box.inflate(8);
      final hover = _moved(tester, shots.rest, shots.hover, around);
      final held = _moved(tester, shots.rest, shots.held, around);
      expect(
        hover.moved,
        greaterThan(300),
        reason: 'under the pointer: $hover',
      );
      expect(
        held.total,
        greaterThan(hover.total * 1.4),
        reason: 'held $held, under the pointer $hover',
      );
    });

    testWidgets("a rating's focus hatches its last filled star "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          SketchRating(
            value: 3,
            semanticLabel: 'Your rating',
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final rest = await _shot(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final now = await _shot(tester);
      final all = tester.getRect(find.byType(SketchRating));
      final star = Rect.fromLTWH(
        all.left + 2 * all.width / 5,
        all.top,
        all.width / 5,
        all.height,
      );
      final hatch = _moved(tester, rest, now, star);
      expect(hatch.moved, greaterThan(20), reason: 'the third star: $hatch');
      expect(hatch.most, greaterThan(60), reason: 'the third star: $hatch');
      expect(
        _moved(tester, rest, now, all).moved,
        hatch.moved,
        reason: 'another star changed',
      );
    });
  }
}
