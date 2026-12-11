// A row under the pointer glazes evenly across the whole row, inside its
// plate (4 in from the row's edges in a well): never a thin streak of light
// across part of it, and nothing outside the plate changes. The keys' row
// lights its rim in the gel's colour alone and leaves its body be. A disclosure's head glazes the
// same way, and a card under the pointer rises from the page instead of
// catching a streak.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

const _frame = ValueKey('frame');

class _Shot {
  _Shot(this.rgba, this.width);
  final Uint8List rgba;
  final int width;

  int diff(_Shot other, int x, int y) {
    final i = (y * width + x) * 4;
    return (rgba[i] - other.rgba[i]).abs() +
        (rgba[i + 1] - other.rgba[i + 1]).abs() +
        (rgba[i + 2] - other.rgba[i + 2]).abs();
  }

  double luminance(int x, int y) {
    final i = (y * width + x) * 4;
    return (rgba[i] + rgba[i + 1] + rgba[i + 2]) / 3;
  }
}

Future<_Shot> _shot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final shot = _Shot(data!.buffer.asUint8List(), image.width);
    image.dispose();
    return shot;
  }))!;
}

/// [rect] in the frame's own pixels.
Rect _inFrame(WidgetTester tester, Rect rect) =>
    rect.shift(-tester.getTopLeft(find.byKey(_frame)));

/// The share of the columns across [from] to [to] at [y] whose pixel moved.
double _covered(_Shot a, _Shot b, double from, double to, double y) {
  var moved = 0, all = 0;
  for (var x = from.ceil(); x < to.floor(); x++) {
    all++;
    if (a.diff(b, x, y.round()) > 6) moved++;
  }
  return moved / all;
}

/// How much the pixels moved across [from] to [to] at [y], on average.
double _moved(_Shot a, _Shot b, double from, double to, double y) {
  var sum = 0, all = 0;
  for (var x = from.ceil(); x < to.floor(); x++) {
    all++;
    sum += a.diff(b, x, y.round());
  }
  return sum / all;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(-10, -10));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Widget _app(Brightness brightness, TextDirection direction, Widget body) =>
    GlossApp(
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: GlossHost(brightness: brightness, child: child!),
      ),
      home: GlossScreen(
        body: RepaintBoundary(
          key: _frame,
          child: Builder(
            builder: (context) => ColoredBox(
              color: GlossTheme.of(context).colors.page,
              child: body,
            ),
          ),
        ),
      ),
    );

/// The whole row moved, evenly: near the plate's top and near its foot,
/// from one end to the other, the left third as much as the right.
void _evenAcross(_Shot idle, _Shot lit, Rect plate, double corner, String why) {
  final from = plate.left + corner, to = plate.right - corner;
  for (final y in [plate.top + 3, plate.center.dy, plate.bottom - 3]) {
    if (y == plate.center.dy) continue; // the words stand there
    expect(
      _covered(idle, lit, from, to, y),
      greaterThanOrEqualTo(0.95),
      reason: '$why: the glaze runs the whole row at y $y',
    );
    final third = (to - from) / 3;
    final start = _moved(idle, lit, from, from + third, y);
    final end = _moved(idle, lit, to - third, to, y);
    expect(
      start / end,
      inInclusiveRange(0.6, 1 / 0.6),
      reason: '$why: even from end to end at y $y ($start, $end)',
    );
  }
}

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('${brightness.name}, ${direction.name}: a row in a well '
          'glazes evenly inside its plate', (tester) async {
        tester.view.physicalSize = const Size(390, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final mouse = await _mouse(tester);
        await tester.pumpWidget(
          _app(
            brightness,
            direction,
            GlossWell(
              children: [
                for (final title in ['Dune', 'Middlemarch', 'Beloved'])
                  GlossListTile(
                    title: Text(title),
                    subtitle: const Text('Mary Ann Evans'),
                    onTap: () {},
                  ),
              ],
            ),
          ),
        );
        await _settle(tester);
        final idle = await _shot(tester);
        final row = _inFrame(
          tester,
          tester.getRect(
            find.ancestor(
              of: find.text('Middlemarch'),
              matching: find.byType(GlossListTile),
            ),
          ),
        );
        final plate = row.deflate(4);
        await mouse.moveTo(tester.getCenter(find.text('Middlemarch')));
        await _settle(tester);
        final lit = await _shot(tester);

        // Nothing outside the plate moves: not past its inset, not the rows
        // beside it, not the well.
        final size = tester.getSize(find.byKey(_frame));
        var outside = 0;
        for (var y = 0; y < size.height.floor(); y++) {
          for (var x = 0; x < size.width.floor(); x++) {
            if (plate.inflate(0.5).contains(Offset(x + 0.5, y + 0.5))) continue;
            if (idle.diff(lit, x, y) > 3) outside++;
          }
        }
        expect(outside, 0, reason: 'pixels moved outside the plate');
        _evenAcross(idle, lit, plate, 12, 'hovered');

        // The keys' row: the same even glaze across the whole row, the gel's
        // light glowing up from its foot, and no edge lit round it.
        await mouse.moveTo(const Offset(-10, -10));
        await _settle(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester);
        final keyed = await _shot(tester);
        _evenAcross(idle, keyed, plate, 12, 'keyed');
        final middle = plate.center.dx.round();
        expect(
          lit.diff(keyed, middle, (plate.bottom - 3).round()),
          greaterThan(6),
          reason: "the gel's light at the keys' row's foot",
        );
        var lined = 0, all = 0;
        for (var y = plate.top + 12; y < plate.bottom - 12; y++) {
          all++;
          final edge = idle.diff(keyed, (plate.left + 0.5).floor(), y.round());
          // Inside the plate, before its words start.
          final body = idle.diff(keyed, (plate.left + 6).round(), y.round());
          if (edge > body + 6) lined++;
        }
        expect(lined / all, lessThanOrEqualTo(0.05), reason: 'no edge lit');
      });
    }

    testWidgets('${brightness.name}: a disclosure head glazes evenly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final mouse = await _mouse(tester);
      await tester.pumpWidget(
        _app(
          brightness,
          TextDirection.ltr,
          const GlossDisclosure(
            title: Text('Storage'),
            child: Text('Keeps three days in the fridge.'),
          ),
        ),
      );
      await _settle(tester);
      final idle = await _shot(tester);
      final head = _inFrame(
        tester,
        tester.getRect(
          find
              .ancestor(
                of: find.text('Storage'),
                matching: find.byType(AnimatedGlossSurface),
              )
              .first,
        ),
      );
      await mouse.moveTo(tester.getCenter(find.text('Storage')));
      await _settle(tester);
      _evenAcross(idle, await _shot(tester), head, 10, 'disclosure');
    });

    testWidgets('${brightness.name}: a card under the pointer rises, no '
        'streak across it', (tester) async {
      tester.view.physicalSize = const Size(390, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final mouse = await _mouse(tester);
      await tester.pumpWidget(
        _app(
          brightness,
          TextDirection.ltr,
          Padding(
            padding: const EdgeInsets.all(16),
            child: GlossCard(
              onTap: () {},
              child: const SizedBox(height: 80, child: Text('Miso aubergine')),
            ),
          ),
        ),
      );
      await _settle(tester);
      final idle = await _shot(tester);
      final card = _inFrame(tester, tester.getRect(find.byType(GlossCard)));
      await mouse.moveTo(tester.getCenter(find.byType(GlossCard)));
      await _settle(tester);
      final lit = await _shot(tester);
      // Its glaze holds still across its crown: no streak of light.
      expect(
        _covered(idle, lit, card.left + 20, card.right - 20, card.top + 4),
        lessThanOrEqualTo(0.05),
        reason: 'a streak across its crown',
      );
      // Its shadow deepens under it as it rises.
      var before = 0.0, after = 0.0;
      for (var x = (card.left + 20).round(); x < card.right - 20; x++) {
        before += idle.luminance(x, (card.bottom + 2).round());
        after += lit.luminance(x, (card.bottom + 2).round());
      }
      expect(after, lessThan(before), reason: 'its shadow deepens');
    });
  }
}
