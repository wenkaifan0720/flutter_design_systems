import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final heard = <Object>[];
  setUp(heard.clear);

  Widget region({
    TextDirection direction = TextDirection.ltr,
    bool enabled = true,
    Duration delay = const Duration(milliseconds: 150),
    Widget Function(Widget)? around,
  }) {
    final Widget held = RawHoldRegion(
      enabled: enabled,
      delay: delay,
      onHoldStart: () => heard.add('start'),
      onHoldUpdate: heard.add,
      onHoldEnd: () => heard.add('end'),
      onHoldCancel: () => heard.add('cancel'),
      child: RawButton(
        semanticLabel: 'Record',
        onPressed: () => heard.add('press'),
        builder: (context, states, _) => const SizedBox.square(dimension: 60),
      ),
    );
    return Directionality(
      textDirection: direction,
      child: Center(child: around?.call(held) ?? held),
    );
  }

  Future<TestGesture> hold(WidgetTester tester) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(RawButton)),
    );
    await tester.pump(const Duration(milliseconds: 160));
    return finger;
  }

  testWidgets('a short press is the button\'s own', (tester) async {
    await tester.pumpWidget(region());
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(RawButton)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(heard, ['press']);
  });

  testWidgets('held and let go it starts and ends, and is no press', (
    tester,
  ) async {
    await tester.pumpWidget(region());
    final finger = await hold(tester);
    expect(heard, ['start']);
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(heard, ['start', 'end']);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'it tells how far the finger is towards the end of the line, ${direction.name}',
      (tester) async {
        await tester.pumpWidget(region(direction: direction));
        final finger = await hold(tester);
        await finger.moveBy(const Offset(-80, 6));
        await finger.moveBy(const Offset(-20, 0));
        final sign = direction == TextDirection.ltr ? 1.0 : -1.0;
        expect(heard, ['start', Offset(-80 * sign, 6), Offset(-100 * sign, 6)]);
        await finger.up();
      },
    );
  }

  testWidgets('Escape cancels, and nothing else hears of the key', (
    tester,
  ) async {
    var closed = 0;
    await tester.pumpWidget(
      region(
        around: (child) => CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => closed++,
          },
          child: Focus(autofocus: true, child: child),
        ),
      ),
    );
    await tester.pump();
    final finger = await hold(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, ['start', 'cancel']);
    expect(closed, 0);
    // The finger that is still down has nothing more to say.
    await finger.moveBy(const Offset(10, 0));
    await finger.up();
    expect(heard, ['start', 'cancel']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, 1);
  });

  testWidgets('a finger that the system takes away cancels', (tester) async {
    await tester.pumpWidget(region());
    final finger = await hold(tester);
    await finger.cancel();
    await tester.pump();
    expect(heard, ['start', 'cancel']);
  });

  testWidgets('a page that scrolls first is not held', (tester) async {
    await tester.pumpWidget(
      region(
        around: (child) => ListView(
          children: [
            Center(child: child),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(RawButton)),
    );
    await finger.moveBy(const Offset(0, -40));
    await tester.pump(const Duration(seconds: 1));
    await finger.up();
    expect(heard, isEmpty);
  });

  testWidgets('disabled it is only the button, and cancels what is held', (
    tester,
  ) async {
    await tester.pumpWidget(region());
    final finger = await hold(tester);
    await tester.pumpWidget(region(enabled: false));
    expect(heard, ['start', 'cancel']);
    await finger.up();
    heard.clear();
    final again = await hold(tester);
    await again.up();
    expect(heard, ['press']);
  });

  testWidgets('its delay can change', (tester) async {
    await tester.pumpWidget(region());
    await tester.pumpWidget(region(delay: const Duration(milliseconds: 400)));
    final finger = await hold(tester);
    expect(heard, isEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    expect(heard, ['start']);
    await finger.up();
  });

  testWidgets('a mouse holds too, with its first button only', (tester) async {
    await tester.pumpWidget(region());
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(RawButton)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await tester.pump(const Duration(seconds: 1));
    await mouse.up();
    expect(heard, isEmpty);
    final first = await tester.startGesture(
      tester.getCenter(find.byType(RawButton)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 160));
    await first.up();
    expect(heard, ['start', 'end']);
  });

  testWidgets('a screen reader finds the button and no long press', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(region());
    expect(
      tester.getSemantics(find.byType(RawButton)),
      isSemantics(
        label: 'Record',
        isButton: true,
        hasTapAction: true,
        hasLongPressAction: false,
      ),
    );
    semantics.dispose();
  });
}
