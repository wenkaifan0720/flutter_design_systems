import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

// The state audit's findings on Material 3 Expressive: a segment's label
// wrapped while the group morphed after a press, and the page indicator
// answered neither the pointer nor the keyboard.

const _frame = ValueKey('frame');

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  debugShowCheckedModeBanner: false,
  home: ExpressiveHost(
    theme: ExpressiveThemeData.baseline(brightness),
    brightness: brightness,
    child: Directionality(
      textDirection: direction,
      child: Builder(
        builder: (context) => Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: ExpressiveTheme.of(context).colors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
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
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("a segment's label stays on one line while the group morphs, "
        '${direction.name}', (tester) async {
      var period = 'Week';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSegmentedButton<String>(
              segments: const [
                ExpressiveButtonSegment('Week', Text('Week')),
                ExpressiveButtonSegment('Month', Text('Month')),
              ],
              value: period,
              onChanged: (next) => setState(() => period = next),
            ),
          ),
          direction: direction,
        ),
      );
      await _settle(tester);
      final line = tester.getSize(find.text('Month')).height;
      final tall = tester.getSize(find.byKey(_frame)).height;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Month')));
      addTearDown(mouse.removePointer);
      void check(String when) {
        for (final word in ['Week', 'Month']) {
          expect(
            tester.getSize(find.text(word)).height,
            line,
            reason: '$word wrapped $when',
          );
        }
        expect(
          tester.getSize(find.byKey(_frame)).height,
          tall,
          reason: 'the group grew $when',
        );
      }

      await mouse.down(tester.getCenter(find.text('Month')));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        check('${i * 16} ms into the press');
      }
      await mouse.up();
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        check('${i * 16} ms after the release');
      }
      expect(period, 'Month');
    });
  }

  group('the page indicator', () {
    Widget dots(ValueChanged<int>? onChanged, {int page = 1}) =>
        ExpressivePageDots(pageCount: 5, page: page, onChanged: onChanged);
    Finder dot(int i) => find
        .descendant(
          of: find.byType(ExpressivePageDots),
          matching: find.byType(DecoratedBox),
        )
        .at(i);
    // The frame's pixel [by] from the middle of dot [i].
    int at(WidgetTester tester, Uint8List pixels, int i, Offset by) {
      final frame = tester.getRect(find.byKey(_frame));
      final p = tester.getCenter(dot(i)) + by - frame.topLeft;
      final o = (p.dy.round() * frame.width.round() + p.dx.round()) * 4;
      return pixels[o] << 16 | pixels[o + 1] << 8 | pixels[o + 2];
    }

    void oneToOne(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    // Beside a dot, inside its state layer: 8dp above its middle.
    const beside = Offset(0, -8);

    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        testWidgets('the dot under the pointer wears the state layer, deeper '
            'while held, in ${brightness.name}, ${direction.name}', (
          tester,
        ) async {
          oneToOne(tester);
          await tester.pumpWidget(
            _app(dots((_) {}), brightness: brightness, direction: direction),
          );
          await _settle(tester);
          final rest = await paintedPixels(tester, find.byKey(_frame));
          final ground = at(tester, rest, 3, beside);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: const Offset(799, 599));
          addTearDown(mouse.removePointer);
          await mouse.moveTo(tester.getCenter(dot(3)));
          await _settle(tester);
          final hover = await paintedPixels(tester, find.byKey(_frame));
          expect(
            at(tester, hover, 3, beside),
            isNot(ground),
            reason: 'no layer round the dot under the pointer',
          );
          expect(
            at(tester, hover, 0, beside),
            ground,
            reason: 'a layer round a dot the pointer is not over',
          );
          await mouse.down(tester.getCenter(dot(3)));
          await _settle(tester);
          final held = await paintedPixels(tester, find.byKey(_frame));
          expect(
            paintedChange(rest, held).most,
            greaterThan(paintedChange(rest, hover).most),
            reason: 'a press goes no further than the pointer',
          );
          await mouse.moveTo(const Offset(799, 599));
          await mouse.up();
          await _settle(tester);
          expect(
            await paintedPixels(tester, find.byKey(_frame)),
            rest,
            reason: 'the layer stays after the pointer left',
          );
        });

        testWidgets('Tab reaches it and the focus ring goes round the dots, '
            'in ${brightness.name}, ${direction.name}', (tester) async {
          oneToOne(tester);
          await tester.pumpWidget(
            _app(dots((_) {}), brightness: brightness, direction: direction),
          );
          await _settle(tester);
          final rest = await paintedPixels(tester, find.byKey(_frame));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _settle(tester);
          final focused = await paintedPixels(tester, find.byKey(_frame));
          expect(paintedChange(rest, focused), readsAtAGlance);
          // The ring stands off the dots (2dp out, 3dp thick): on the ring
          // above a dot, and clear between the ring and the dot.
          final ring =
              ExpressiveTheme.of(
                tester.element(find.byType(ExpressivePageDots)),
              ).colors.secondary.toARGB32() &
              0xFFFFFF;
          expect(at(tester, focused, 2, const Offset(0, -7.5)), ring);
          expect(
            at(tester, focused, 2, const Offset(0, -5)),
            at(tester, rest, 2, const Offset(0, -5)),
          );
        });
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets('the arrow keys step a page, Home and End go to the ends, '
          '${direction.name}', (tester) async {
        var page = 1;
        await tester.pumpWidget(
          _app(
            StatefulBuilder(
              builder: (context, setState) =>
                  dots((next) => setState(() => page = next), page: page),
            ),
            direction: direction,
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final forward = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final back = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        await tester.sendKeyEvent(forward);
        await tester.pump();
        expect(page, 2);
        await tester.sendKeyEvent(back);
        await tester.pump();
        await tester.sendKeyEvent(back);
        await tester.pump();
        expect(page, 0);
        await tester.sendKeyEvent(back);
        await tester.pump();
        expect(page, 0, reason: 'stepped before the first page');
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(page, 4);
        await tester.sendKeyEvent(forward);
        await tester.pump();
        expect(page, 4, reason: 'stepped past the last page');
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(page, 0);
        await _settle(tester);
      });
    }

    testWidgets('a click leaves no focus ring', (tester) async {
      oneToOne(tester);
      var page = 1;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) =>
                dots((next) => setState(() => page = next), page: page),
          ),
        ),
      );
      await _settle(tester);
      final ring =
          ExpressiveTheme.of(tester.element(find.byType(ExpressivePageDots)))
              .colors
              .secondary
              .toARGB32() &
          0xFFFFFF;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(799, 599));
      addTearDown(mouse.removePointer);
      await mouse.down(tester.getCenter(dot(3)));
      await mouse.up();
      await mouse.moveTo(const Offset(799, 599));
      await _settle(tester);
      expect(page, 3);
      final after = await paintedPixels(tester, find.byKey(_frame));
      expect(at(tester, after, 2, const Offset(0, -7.5)), isNot(ring));
    });

    testWidgets('a display-only indicator is no Tab stop and wears no layer', (
      tester,
    ) async {
      oneToOne(tester);
      await tester.pumpWidget(_app(dots(null)));
      await _settle(tester);
      final rest = await paintedPixels(tester, find.byKey(_frame));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(799, 599));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(dot(3)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester);
      expect(await paintedPixels(tester, find.byKey(_frame)), rest);
    });
  });
}
