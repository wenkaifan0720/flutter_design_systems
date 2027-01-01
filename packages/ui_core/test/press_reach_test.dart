import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  late List<bool> pressed;
  late int presses, longPresses;
  setUp(() {
    pressed = [];
    presses = 0;
    longPresses = 0;
  });

  // A button 40 by 20 (or [face] inside [least]) with its left top at 100, 100.
  Widget stage({
    RawPressReach? scope,
    RawPressReach? own,
    Size face = const Size(40, 20),
    Size least = Size.zero,
    bool longPress = false,
    Widget Function(Widget button)? round,
  }) {
    final button = RawButton(
      onPressed: () => presses++,
      onLongPress: longPress ? () => longPresses++ : null,
      reach: own,
      minimumSize: least,
      builder: (_, states, _) {
        pressed.add(states.contains(WidgetState.pressed));
        return SizedBox.fromSize(size: face);
      },
    );
    Widget page = Stack(
      children: [
        Positioned(left: 100, top: 100, child: round?.call(button) ?? button),
      ],
    );
    if (scope != null) page = RawPressReachScope(reach: scope, child: page);
    return MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(textDirection: TextDirection.ltr, child: page),
    );
  }

  bool isPressed() => pressed.last;

  // Down at [from], on in steps of 2 to each of [stops] in turn.
  Future<TestGesture> slide(
    WidgetTester tester,
    Offset from,
    List<Offset> stops, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    final finger = await tester.startGesture(from, kind: kind);
    await tester.pump(const Duration(milliseconds: 150));
    var at = from;
    for (final stop in stops) {
      final way = stop - at;
      final steps = (way.distance / 2).ceil();
      for (var i = 1; i <= steps; i++) {
        await finger.moveTo(at + way * (i / steps));
        await tester.pump(const Duration(milliseconds: 8));
      }
      at = stop;
    }
    return finger;
  }

  const middle = Offset(120, 110); // of the 40 by 20 button
  const apple = RawPressReach.beyondEdge(70);

  testWidgets('by default a press is let go 18 from where it came down, even '
      'on the button, and stays let go', (tester) async {
    await tester.pumpWidget(stage(face: const Size(100, 20)));
    // 19 to the right: still on the 100 wide button.
    final finger = await slide(tester, const Offset(150, 110), [
      const Offset(169, 110),
    ]);
    expect(isPressed(), isFalse);
    await finger.moveTo(const Offset(150, 110));
    await tester.pump();
    expect(isPressed(), isFalse, reason: 'it does not come back');
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 0);
  });

  testWidgets('from the edge, a finger keeps the press to the reach past the '
      'box; lifted within it acts, beyond it does nothing', (tester) async {
    for (final (past, acts) in const [
      (Offset(69, 0), true),
      (Offset(0, 69), true),
      (Offset(-69, -69), true),
      (Offset(71, 0), false),
      (Offset(0, 71), false),
    ]) {
      presses = 0;
      await tester.pumpWidget(stage(scope: apple));
      // From the middle to [past] beyond the nearest edge (or corner).
      final to = Offset(
        past.dx > 0
            ? 140 + past.dx
            : past.dx < 0
            ? 100 + past.dx
            : 120,
        past.dy > 0
            ? 120 + past.dy
            : past.dy < 0
            ? 100 + past.dy
            : 110,
      );
      final finger = await slide(tester, middle, [to]);
      expect(isPressed(), acts, reason: 'held $past past the edge');
      await finger.up();
      await tester.pumpAndSettle();
      expect(presses, acts ? 1 : 0, reason: 'lifted $past past the edge');
      expect(isPressed(), isFalse);
    }
  });

  testWidgets('from the edge, the press comes back with the finger, and '
      'lifted there it acts', (tester) async {
    await tester.pumpWidget(stage(scope: apple));
    final finger = await slide(tester, middle, [
      const Offset(240, 110),
      const Offset(200, 110),
    ]);
    expect(isPressed(), isTrue, reason: 'back within 70 of the edge');
    final seen = List.of(pressed);
    expect(seen.contains(false), isTrue, reason: 'let go on the way out');
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('a mouse is let go as it leaves the box and pressed again as it '
      'comes back, as a desktop control tracks it', (tester) async {
    await tester.pumpWidget(stage(scope: apple));
    final mouse = await slide(tester, middle, [
      const Offset(142, 110),
    ], kind: PointerDeviceKind.mouse);
    expect(isPressed(), isFalse, reason: '2 past the edge');
    await mouse.moveTo(const Offset(138, 110));
    await tester.pump();
    expect(isPressed(), isTrue, reason: 'back on it');
    await mouse.moveTo(const Offset(150, 110));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(presses, 0, reason: 'lifted outside the box');
    final again = await slide(tester, middle, [
      const Offset(150, 110),
      const Offset(130, 110),
    ], kind: PointerDeviceKind.mouse);
    await again.up();
    await tester.pumpAndSettle();
    expect(presses, 1, reason: 'lifted back on it');
  });

  testWidgets('a press right after a tap is let go outside too', (
    tester,
  ) async {
    await tester.pumpWidget(stage(scope: apple));
    for (final (kind, outside) in const [
      (PointerDeviceKind.mouse, Offset(150, 110)),
      (PointerDeviceKind.touch, Offset(215, 110)),
    ]) {
      presses = 0;
      await tester.tapAt(middle, kind: kind);
      await tester.pump(const Duration(milliseconds: 40));
      expect(isPressed(), isTrue, reason: 'the tap shows its least time');
      final again = await tester.startGesture(middle, kind: kind);
      await tester.pump();
      await again.moveTo(outside);
      await tester.pump();
      expect(isPressed(), isFalse);
      await again.up();
      await tester.pumpAndSettle();
      expect(presses, 1, reason: '$kind');
    }
  });

  testWidgets('quick taps act each, and a list still takes the next press', (
    tester,
  ) async {
    await tester.pumpWidget(
      stage(
        scope: apple,
        round: (button) => SizedBox(
          width: 40,
          height: 100,
          child: ListView(children: [button, const SizedBox(height: 400)]),
        ),
      ),
    );
    for (final kind in const [
      PointerDeviceKind.mouse,
      PointerDeviceKind.touch,
    ]) {
      presses = 0;
      for (var i = 0; i < 3; i++) {
        await tester.tapAt(middle, kind: kind);
        await tester.pump(const Duration(milliseconds: 40));
        expect(isPressed(), isTrue);
      }
      await tester.pumpAndSettle();
      expect(presses, 3, reason: '$kind');
      expect(isPressed(), isFalse);
    }
    await tester.tapAt(middle);
    await tester.pump(const Duration(milliseconds: 40));
    final finger = await tester.startGesture(middle);
    await finger.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(isPressed(), isFalse, reason: 'the list scrolls');
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 4);
  });

  testWidgets('the reach counts from the box that takes the taps, not from '
      'the face drawn in it', (tester) async {
    // A face 20 by 20 in a box 44 by 44 that takes the taps: its left top at
    // 100, 100, its middle at 122, 122.
    await tester.pumpWidget(
      stage(scope: apple, face: const Size(20, 20), least: const Size(44, 44)),
    );
    // 80 past the face's edge (132), 68 past the box's (144).
    final finger = await slide(tester, const Offset(122, 122), [
      const Offset(212, 122),
    ]);
    expect(isPressed(), isTrue);
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('a button of its own reach wins over the scope', (tester) async {
    await tester.pumpWidget(
      stage(scope: apple, own: const RawPressReach.beyondEdge(0)),
    );
    final finger = await slide(tester, middle, [const Offset(150, 110)]);
    expect(isPressed(), isFalse, reason: '10 past its edge');
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 0);
  });

  testWidgets('in a list the list takes the finger at its own slop, whatever '
      'the reach, and the press is let go as it does', (tester) async {
    await tester.pumpWidget(
      stage(
        scope: apple,
        round: (button) => SizedBox(
          width: 200,
          height: 300,
          child: ListView(
            children: [
              Align(alignment: Alignment.topLeft, child: button),
              const SizedBox(height: 900),
            ],
          ),
        ),
      ),
    );
    final finger = await slide(tester, middle, [const Offset(120, 150)]);
    expect(isPressed(), isFalse, reason: 'the list scrolls');
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 0);
    // Sideways in a list that scrolls down: let go at the slop, as before,
    // and lifted it does nothing.
    final aside = await slide(tester, middle, [const Offset(150, 110)]);
    expect(isPressed(), isFalse);
    await aside.up();
    await tester.pumpAndSettle();
    expect(presses, 0);
  });

  testWidgets('a pull that takes the pointer from the button, as a sheet\'s '
      'does, lets the press go when it takes it', (tester) async {
    var pulled = 0.0;
    await tester.pumpWidget(
      stage(
        scope: apple,
        round: (button) => GestureDetector(
          onVerticalDragUpdate: (d) => pulled += d.delta.dy,
          child: button,
        ),
      ),
    );
    final finger = await slide(tester, middle, [const Offset(120, 140)]);
    expect(pulled, greaterThan(0), reason: 'the pull has the pointer');
    expect(isPressed(), isFalse);
    await finger.up();
    await tester.pumpAndSettle();
    expect(presses, 0, reason: 'lifted 20 past the edge, within the reach');
  });

  testWidgets('a long press under a reach still wins, and the press stays '
      'until the finger lifts', (tester) async {
    await tester.pumpWidget(stage(scope: apple, longPress: true));
    final finger = await tester.startGesture(middle);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    expect(longPresses, 1);
    await tester.pump();
    expect(isPressed(), isTrue);
    await finger.up();
    await tester.pumpAndSettle();
    expect(isPressed(), isFalse);
    expect(presses, 0);
  });

  test('a reach is a value, with its diagnostics', () {
    expect(RawPressReach.fallback.distance, kTouchSlop);
    expect(RawPressReach.fallback.fromEdge, isFalse);
    expect(apple, const RawPressReach.beyondEdge(70));
    expect(apple.pointer, 0);
    expect(apple == const RawPressReach.beyondEdge(70, pointer: 4), isFalse);
    expect(apple.distanceFor(PointerDeviceKind.touch), 70);
    expect(apple.distanceFor(PointerDeviceKind.stylus), 70);
    expect(apple.distanceFor(PointerDeviceKind.mouse), 0);
    expect(RawPressReach.fallback.distanceFor(PointerDeviceKind.mouse), 18);
    final lines = apple
        .toDiagnosticsNode()
        .getProperties()
        .map((p) => p.toString())
        .toList();
    expect(lines, containsAll(['distance: 70.0', 'pointer: 0.0', 'from edge']));
  });
  testWidgets(
    'a held button taken out of the tree lets the press go, and a finger moving on does nothing',
    (tester) async {
      var shown = true;
      var pressed = 0;
      late StateSetter setShown;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RawPressReachScope(
            reach: const RawPressReach.beyondEdge(70),
            child: StatefulBuilder(
              builder: (context, set) {
                setShown = set;
                return Center(
                  child: shown
                      ? RawButton(
                          onPressed: () => pressed++,
                          builder: (context, states, child) =>
                              const SizedBox(width: 100, height: 44),
                        )
                      : const SizedBox(width: 100, height: 44),
                );
              },
            ),
          ),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(RawButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      setShown(() => shown = false);
      await tester.pump();
      await finger.moveBy(const Offset(-6, 0));
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(pressed, 0);
    },
  );
}
