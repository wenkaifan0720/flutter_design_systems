import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A thing held and carried off, by itself and out of its menu, as on an iPhone (iOS 27.2).
void main() {
  late List<String> told;
  setUp(() => told = []);

  Future<void> pump(WidgetTester t, {required bool menu}) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final thing = GlassDraggable<String>(
      data: 'a thing',
      onDragStarted: () => told.add('started'),
      onDraggableCanceled: (_, _) => told.add('let go'),
      child: const SizedBox(width: 160, height: 60, child: Text('Carry me')),
    );
    await t.pumpWidget(
      GlassApp(
        home: ListView(
          padding: const EdgeInsets.symmetric(vertical: 300),
          children: [
            Center(
              child: menu
                  ? GlassContextMenu(
                      items: [
                        GlassMenuItem(
                          label: 'Copy',
                          onPressed: () => told.add('copy'),
                        ),
                      ],
                      child: thing,
                    )
                  : thing,
            ),
            const SizedBox(height: 120),
            DragTarget<String>(
              onAcceptWithDetails: (it) => told.add('got ${it.data}'),
              builder: (context, _, _) =>
                  const SizedBox(height: 120, child: Text('Drop here')),
            ),
            const SizedBox(height: 900),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<TestGesture> held(WidgetTester t, {int ms = 900}) async {
    final finger = await t.startGesture(t.getCenter(find.text('Carry me')));
    for (var i = 0; i < ms ~/ 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    return finger;
  }

  Future<void> go(WidgetTester t, TestGesture finger, Offset way) async {
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(way / 20);
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  for (final menu in [false, true]) {
    final where = menu ? 'out of its menu' : 'by itself';
    testWidgets('$where it goes with the finger and a target takes it', (
      t,
    ) async {
      await pump(t, menu: menu);
      final from = t.getCenter(find.text('Carry me')),
          to = t.getCenter(find.text('Drop here'));
      final finger = await held(t);
      expect(find.text('Copy'), menu ? findsOneWidget : findsNothing);
      await go(t, finger, to - from);
      expect(told, ['started']);
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Copy'), findsNothing);
      await finger.up();
      expect(told, ['started', 'got a thing']);
      await t.pumpAndSettle();
      expect(find.text('Carry me'), findsOneWidget);
      expect(t.getCenter(find.text('Carry me')), from);
    });

    testWidgets(
      '$where, let go where nothing takes it, it goes back to its place',
      (t) async {
        await pump(t, menu: menu);
        final from = t.getCenter(find.text('Carry me'));
        final finger = await held(t);
        await go(t, finger, const Offset(0, -200));
        await finger.up();
        expect(told, ['started', 'let go']);
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));
        // On its way, a good half of it still to go.
        final now = t.getCenter(find.text('Carry me').last).dy;
        expect(from.dy - now, inInclusiveRange(80, 160));
        await t.pumpAndSettle();
        expect(find.text('Carry me'), findsOneWidget);
        expect(t.getCenter(find.text('Carry me')), from);
      },
    );

    testWidgets('$where a finger that moves at once scrolls the page', (
      t,
    ) async {
      await pump(t, menu: menu);
      final from = t.getCenter(find.text('Carry me'));
      await t.dragFrom(from, const Offset(0, -120));
      await t.pumpAndSettle();
      expect(told, isEmpty);
      expect(t.getCenter(find.text('Carry me')).dy, lessThan(from.dy - 60));
    });

    testWidgets('$where a click that slips by a point or two lifts nothing', (
      t,
    ) async {
      await pump(t, menu: menu);
      final at = t.getCenter(find.text('Carry me')),
          mouse = await t.startGesture(at, kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 700));
      expect(told, isEmpty, reason: 'pressed and still');
      await mouse.moveBy(const Offset(2, 1));
      await t.pump();
      expect(told, isEmpty, reason: 'slipped');
      expect(find.text('Carry me'), findsOne);
      await mouse.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
    });

    testWidgets('$where a mouse carries it off at once', (t) async {
      await pump(t, menu: menu);
      final from = t.getCenter(find.text('Carry me')),
          to = t.getCenter(find.text('Drop here'));
      final mouse = await t.startGesture(from, kind: PointerDeviceKind.mouse);
      await go(t, mouse, to - from);
      await mouse.up();
      await t.pumpAndSettle();
      expect(told, ['started', 'got a thing']);
    });
  }

  testWidgets(
    'a hold that is let go on the spot opens the menu and carries nothing',
    (t) async {
      await pump(t, menu: true);
      final finger = await held(t);
      await finger.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(told, ['copy']);
    },
  );

  testWidgets('its place is empty while the menu closes', (t) async {
    await pump(t, menu: true);
    final finger = await held(t),
        lifted = find.byWidgetPredicate(
          (it) => '${it.runtimeType}' == 'LiftedBox',
        );
    expect(t.renderObject(lifted), isNot(paintsNothing));
    await finger.moveBy(const Offset(0, -20));
    await t.pump(const Duration(milliseconds: 16));
    await finger.moveBy(const Offset(0, -20));
    await t.pump(const Duration(milliseconds: 32));
    expect(lifted, findsOneWidget);
    expect(t.renderObject(lifted), paintsNothing);
    await finger.cancel();
    await t.pumpAndSettle();
    // And there again the next time.
    final again = await held(t);
    expect(t.renderObject(lifted), isNot(paintsNothing));
    await again.up();
    await t.pumpAndSettle();
  });

  testWidgets('it goes back when its finger is lost', (t) async {
    await pump(t, menu: true);
    final finger = await held(t);
    await go(t, finger, const Offset(0, -200));
    await finger.cancel();
    await t.pumpAndSettle();
    expect(told, ['started', 'let go']);
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Carry me'), findsOneWidget);
  });
}
