/// Tests that a finger and a mouse push the thumb of a design system's switch.
///
/// ```dart
/// testSwitchDrag(
///   app: (home) => PlannerApp(home: home),
///   control: (value, onChanged) =>
///       PlannerSwitch(value: value, onChanged: onChanged),
/// );
/// testSwitchRowDrag(
///   app: (home) => PlannerApp(home: home),
///   row: (value, onChanged) =>
///       PlannerSwitchRow(value: value, onChanged: onChanged),
/// );
/// ```
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a slow push past the middle turns the switch, that one that comes back leaves it, that a throw turns it,
/// that a tap still does, right to left the other way round, and that the thumb goes with the finger in the same frame.
///
/// [app] puts a home page in the design system's app. [control] builds a switch; with a null `onChanged` it is
/// disabled.
void testSwitchDrag({
  required Widget Function(Widget home) app,
  required Widget Function(bool value, ValueChanged<bool>? onChanged) control,
}) {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    testWidgets('a push turns the switch${rtl ? ', right to left' : ''}', (
      tester,
    ) async {
      final log = <bool>[];
      await _show(tester, app, direction, log, control);
      // The first 20 pixels only begin the push; [back] of the way is taken back.
      Future<void> push(
        double by,
        PointerDeviceKind kind, {
        bool back = false,
      }) async {
        final way = rtl ? -by : by;
        final pointer = await tester.startGesture(_middle(tester), kind: kind);
        Future<void> move(double dx) async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 50));
            await pointer.moveBy(Offset(dx / 6, 0));
          }
        }

        await pointer.moveBy(Offset(20 * way.sign, 0));
        await move(way);
        if (back) await move(-way - 18 * way.sign);
        await tester.pump(const Duration(milliseconds: 200));
        await pointer.up();
        if (kind == PointerDeviceKind.mouse) await pointer.removePointer();
        await _rest(tester);
      }

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        await push(3, kind, back: true);
        expect(log, isEmpty, reason: 'Pushed and back with ${kind.name}.');
        await push(60, kind);
        expect(log, [true], reason: 'Pushed on with ${kind.name}.');
        await push(-3, kind, back: true);
        expect(log, [true], reason: 'Pushed and back with ${kind.name}.');
        await push(-60, kind);
        expect(log, [true, false], reason: 'Pushed off with ${kind.name}.');
        log.clear();
      }
      const quick = Duration(milliseconds: 40);
      final on = Offset(rtl ? -26 : 26, 0);
      await tester.timedDragFrom(_middle(tester), on, quick);
      await _rest(tester);
      expect(log, [true], reason: 'A throw on.');
      await tester.timedDragFrom(_middle(tester), -on, quick);
      await _rest(tester);
      expect(log, [true, false], reason: 'A throw off.');
      await tester.tapAt(_middle(tester));
      await _rest(tester);
      expect(log, [true, false, true], reason: 'A tap.');
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    });
  }

  testWidgets('the thumb of the switch is under the finger at once', (
    tester,
  ) async {
    await _show(tester, app, TextDirection.ltr, [], control);
    final finger = await tester.startGesture(_middle(tester));
    await finger.moveBy(const Offset(20, 0));
    await _rest(tester);
    final start = await _picture(tester);
    for (var i = 0; ; i++) {
      expect(i, lessThan(4), reason: 'Nothing followed the finger.');
      await finger.moveBy(const Offset(3, 0));
      await tester.pump();
      final now = await _picture(tester);
      await _rest(tester);
      final later = await _picture(tester);
      final moved = _apart(start, later);
      if (moved == 0) continue;
      // A colour may still be on its way, not the thumb.
      expect(
        _apart(now, later),
        lessThan(moved / 2),
        reason: 'The thumb was still on its way to the finger.',
      );
      break;
    }
    await finger.cancel();
    await _rest(tester);
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
  });

  testWidgets('nothing pushes a disabled switch', (tester) async {
    await _show(tester, app, TextDirection.ltr, null, control);
    final before = await _picture(tester);
    final finger = await tester.startGesture(_middle(tester));
    await finger.moveBy(const Offset(20, 0));
    await tester.pump();
    await finger.moveBy(const Offset(20, 0));
    await _rest(tester);
    expect(listEquals(await _picture(tester), before), isTrue);
    await finger.up();
    await _rest(tester);
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
  });
}

/// Tests that a finger pushes the switch at the end of a row, right to left at its other end, and that a tap on the row
/// still turns it.
///
/// [app] puts a home page in the design system's app. [row] builds a row that is a switch, with its switch at the end.
void testSwitchRowDrag({
  required Widget Function(Widget home) app,
  required Widget Function(bool value, ValueChanged<bool>? onChanged) row,
}) {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    testWidgets(
      'a push turns the switch of a row${rtl ? ', right to left' : ''}',
      (tester) async {
        final log = <bool>[];
        await _show(tester, app, direction, log, row, width: 320);
        final it = tester.getRect(find.byKey(_place));
        final at = Offset(rtl ? it.left + 34 : it.right - 34, it.center.dy);
        for (final way in [1, -1]) {
          final dx = rtl ? -way : way;
          final finger = await tester.startGesture(at);
          await finger.moveBy(Offset(20.0 * dx, 0));
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 50));
            await finger.moveBy(Offset(10.0 * dx, 0));
          }
          await tester.pump(const Duration(milliseconds: 200));
          await finger.up();
          await _rest(tester);
        }
        expect(log, [true, false], reason: 'Pushed on and off.');
        await tester.tapAt(at);
        await _rest(tester);
        expect(log, [true, false, true], reason: 'A tap on the switch.');
        await tester.tapAt(Offset(rtl ? it.right - 34 : it.left + 34, at.dy));
        await _rest(tester);
        expect(log, [true, false, true, false], reason: 'A tap on the text.');
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
      },
    );
  }
}

const _place = ValueKey('the switch');

Offset _middle(WidgetTester tester) => tester.getCenter(find.byKey(_place));

// The switch in the middle of a page, its value kept here. Each new value goes to [log]; without one it is disabled.
Future<void> _show(
  WidgetTester tester,
  Widget Function(Widget home) app,
  TextDirection direction,
  List<bool>? log,
  Widget Function(bool value, ValueChanged<bool>? onChanged) control, {
  double? width,
}) async {
  var value = false;
  await tester.pumpWidget(
    app(
      Directionality(
        textDirection: direction,
        child: Center(
          child: RepaintBoundary(
            key: _place,
            child: SizedBox(
              width: width,
              child: StatefulBuilder(
                builder: (context, setState) => control(
                  value,
                  log == null
                      ? null
                      : (next) {
                          log.add(next);
                          setState(() => value = next);
                        },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await _rest(tester);
}

// How far two pictures of one size are apart.
int _apart(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum;
}

Future<Uint8List> _picture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_place),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}
