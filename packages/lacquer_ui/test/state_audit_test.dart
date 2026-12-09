// The states the state audit found missing or faint, on what is painted, by
// day and by night: a switch, a checkbox and a radio answer the pointer; a
// tab off the plaque polishes under it and sinks while held; a focused row's
// brass lines read across its width; and as the plaque slides to another tab
// each word keeps its own colour on each side of the plaque's edge.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Widget _app(
  Brightness brightness,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: lacquerPages,
  debugShowCheckedModeBanner: false,
  home: LacquerHost(
    brightness: brightness,
    child: Directionality(
      textDirection: direction,
      child: Builder(
        builder: (context) => Align(
          alignment: Alignment.topCenter,
          // The page's ground inside the frame: a state's tint is measured
          // on it, as on a page.
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: LacquerTheme.of(context).colors.background,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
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

Future<Uint8List> _pixels(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// What a pointer resting on [at] changes in the frame.
Future<PaintedChange> _hovered(WidgetTester tester, Offset at) async {
  final rest = await _pixels(tester);
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  await mouse.moveTo(at);
  await _settle(tester);
  final over = await _pixels(tester);
  await mouse.removePointer();
  await _settle(tester);
  return paintedChange(rest, over);
}

Widget _tabs(String value, [ValueChanged<String>? onChanged]) =>
    LacquerTabBar<String>(
      tabs: const [
        LacquerSegment(value: 'overview', label: Text('Overview')),
        LacquerSegment(value: 'activity', label: Text('Activity')),
      ],
      value: value,
      onChanged: onChanged ?? (_) {},
    );

void main() {
  setUp(() {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  for (final brightness in Brightness.values) {
    final light = brightness.name;

    testWidgets("a page's lozenge polishes under the pointer and more while "
        "held; the shown page's stays, in $light", (tester) async {
      await tester.pumpWidget(
        _app(
          brightness,
          LacquerPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
        ),
      );
      await _settle(tester);
      final rest = await _pixels(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      addTearDown(mouse.removePointer);
      final other = tester.getCenter(find.bySemanticsLabel('2 of 3'));
      await mouse.moveTo(other);
      await _settle(tester);
      final over = paintedChange(rest, await _pixels(tester));
      await mouse.down(other);
      await _settle(tester);
      final held = paintedChange(rest, await _pixels(tester));
      await mouse.moveTo(const Offset(1, 1));
      await mouse.up();
      await _settle(tester);
      // The lozenge is a few pixels of the frame: it moved sharply, and
      // further while held.
      expect(over.most, greaterThan(24), reason: '$over');
      expect(over.strong, greaterThan(0), reason: '$over');
      expect(held.most, greaterThan(over.most), reason: '$over, $held');
      // The run says "1 of 3" too: the last is the lozenge.
      await mouse.moveTo(
        tester.getCenter(find.bySemanticsLabel('1 of 3').last),
      );
      await _settle(tester);
      final shown = paintedChange(rest, await _pixels(tester));
      expect(shown.most, 0, reason: '$shown');
    });

    testWidgets('a switch answers the pointer, in $light', (tester) async {
      for (final on in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _app(
            brightness,
            LacquerSwitch(
              value: on,
              semanticLabel: 'Reminders',
              onChanged: (_) {},
            ),
          ),
        );
        await _settle(tester);
        final change = await _hovered(
          tester,
          tester.getCenter(find.byType(LacquerSwitch)),
        );
        expect(change, readsAtAGlance, reason: 'on: $on, $change');
      }
    });

    testWidgets('a checkbox and a radio answer the pointer, in $light', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          brightness,
          LacquerCheckbox(
            value: false,
            semanticLabel: 'Email receipt',
            onChanged: (_) {},
          ),
        ),
      );
      await _settle(tester);
      final checkbox = await _hovered(
        tester,
        tester.getCenter(find.byType(LacquerCheckbox)),
      );
      expect(checkbox, readsAtAGlance, reason: '$checkbox');

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _app(
          brightness,
          LacquerRadio<String>(
            value: 'a',
            groupValue: 'b',
            semanticLabel: 'Courier',
            onChanged: (_) {},
          ),
        ),
      );
      await _settle(tester);
      final radio = await _hovered(
        tester,
        tester.getCenter(find.byType(LacquerRadio<String>)),
      );
      expect(radio, readsAtAGlance, reason: '$radio');
    });

    for (final direction in TextDirection.values) {
      testWidgets('a tab off the plaque polishes under the pointer and sinks '
          'while held, in $light, ${direction.name}', (tester) async {
        await tester.pumpWidget(
          _app(brightness, _tabs('overview'), direction: direction),
        );
        await _settle(tester);
        final words = find.text('Activity');
        final hover = await _hovered(tester, tester.getCenter(words));
        expect(hover, showsOnThePart, reason: '$hover');

        final rest = await _pixels(tester);
        final bar = tester.getSize(find.byType(LacquerTabBar<String>));
        final finger = await tester.startGesture(tester.getCenter(words));
        await _settle(tester);
        final held = paintedChange(rest, await _pixels(tester));
        expect(held, showsOnThePart, reason: '$held');
        expect(
          tester.getSize(find.byType(LacquerTabBar<String>)),
          bar,
          reason: 'the press moved the bar',
        );
        final sunk = tester
            .widget<Transform>(
              find.ancestor(of: words, matching: find.byType(Transform)).first,
            )
            .transform
            .getTranslation()
            .y;
        expect(sunk, closeTo(1, 0.01), reason: 'the words sink a pixel');
        await finger.moveTo(const Offset(1, 1));
        await finger.up();
        await _settle(tester);
      });
    }

    testWidgets('a focused row\'s brass lines read across its width, '
        'in $light', (tester) async {
      await tester.pumpWidget(
        _app(
          brightness,
          SizedBox(
            width: 440,
            child: LacquerListGroup(
              children: [
                LacquerListTile(title: const Text('Email'), onTap: () {}),
              ],
            ),
          ),
        ),
      );
      await _settle(tester);
      final rest = await _pixels(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester);
      final change = paintedChange(rest, await _pixels(tester));
      expect(change, readsAtAGlance, reason: '$change');
      // Still two slim lines at its ends: nothing round it, nothing under
      // its words.
      expect(change.strong, lessThan(1.5), reason: '$change');
    });

    for (final direction in TextDirection.values) {
      testWidgets('as the plaque slides, the words keep their colours on '
          'each side of its edge, in $light, ${direction.name}', (
        tester,
      ) async {
        var value = 'overview';
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => _app(
              brightness,
              _tabs(value, (v) => setState(() => value = v)),
              direction: direction,
            ),
          ),
        );
        await _settle(tester);
        final c = LacquerTheme.of(tester.element(find.byKey(_frame))).colors;
        final frame = tester.getRect(find.byKey(_frame));
        final width = frame.width.round();
        final words = tester
            .getRect(find.text('Activity'))
            .shift(-frame.topLeft);
        // A colour's lightness as the pixels below are weighed.
        double value8(Color color) =>
            255 * (0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b);
        final ground = value8(c.background);
        final plaque = value8(c.lacquer);
        // The words off the plaque are darker than the page by day and
        // lighter by night; on the plaque they are light.
        final dayInk = brightness == Brightness.light;

        await tester.tap(find.text('Activity'));
        var split = 0;
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 8));
          final now = await _pixels(tester);
          double lum(int x, int y) {
            final p = (y * width + x) * 4;
            return 0.2126 * now[p] + 0.7152 * now[p + 1] + 0.0722 * now[p + 2];
          }

          // Where the plaque stands along the words' row, read just above
          // them: lacquer there, the page elsewhere.
          final y = words.top.round() - 3;
          bool lacquered(int x) =>
              (lum(x, y) - plaque).abs() < (lum(x, y) - ground).abs();
          final covered = [
            for (var x = words.left.round(); x < words.right.round(); x++)
              lacquered(x),
          ];
          final some = covered.where((on) => on).length;
          // Only frames with the edge well inside the words.
          if (some < 12 || covered.length - some < 12) continue;
          split++;
          var darkestOff = 255.0;
          var lightestOff = 0.0;
          var lightestOn = 0.0;
          for (var x = 0; x < covered.length; x++) {
            // Two pixels clear of the edge, where the plaque's rim is.
            final near = [
              for (var k = -2; k <= 2; k++)
                if (x + k >= 0 && x + k < covered.length) covered[x + k],
            ];
            if (near.toSet().length > 1) continue;
            for (var yy = words.top.round(); yy < words.bottom.round(); yy++) {
              final l = lum(words.left.round() + x, yy);
              if (covered[x]) {
                if (l > lightestOn) lightestOn = l;
              } else {
                if (l < darkestOff) darkestOff = l;
                if (l > lightestOff) lightestOff = l;
              }
            }
          }
          final inkOff = value8(c.textMuted);
          if (dayInk) {
            expect(
              darkestOff,
              lessThan(inkOff + 40),
              reason: 'frame $i: the words off the plaque paled',
            );
          } else {
            expect(
              lightestOff,
              greaterThan(inkOff - 40),
              reason: 'frame $i: the words off the plaque dimmed',
            );
          }
          expect(
            lightestOn,
            greaterThan(value8(c.onLacquer) - 40),
            reason: 'frame $i: the words on the plaque are not light',
          );
        }
        expect(split, greaterThan(1), reason: 'no frame caught the slide');
        await _settle(tester);
        expect(value, 'activity');
      });
    }
  }
}
