import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;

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
        // There it is one again at once: the page may go on to another.
        await t.pump(const Duration(milliseconds: 500));
        expect(find.text('Carry me'), findsOneWidget);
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

    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      testWidgets('$where Escape gives it up on its way, by ${kind.name}', (
        t,
      ) async {
        await pump(t, menu: menu);
        final from = t.getCenter(find.text('Carry me')),
            to = t.getCenter(find.text('Drop here'));
        final hand = await t.startGesture(from, kind: kind);
        for (var i = 0; i < 18; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await go(t, hand, to - from);
        expect(told, ['started']);
        await t.sendKeyDownEvent(LogicalKeyboardKey.escape);
        expect(told, ['started', 'let go']);
        // Held longer, the key isn't for what is round it.
        expect(await t.sendKeyRepeatEvent(LogicalKeyboardKey.escape), isTrue);
        expect(await t.sendKeyUpEvent(LogicalKeyboardKey.escape), isTrue);
        await go(t, hand, const Offset(0, 20));
        await hand.up();
        await t.pumpAndSettle();
        expect(told, ['started', 'let go']);
        expect(t.getCenter(find.text('Carry me')), from);
        // Nothing is carried any more.
        expect(await t.sendKeyEvent(LogicalKeyboardKey.escape), isFalse);
      });
    }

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

  group('what changes under it', () {
    late StateSetter change;
    var enabled = true, menu = true;

    Future<void> pump(WidgetTester t) async {
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, set) {
              change = set;
              return Center(
                child: GlassContextMenu(
                  items: [
                    if (menu)
                      GlassMenuItem(
                        label: 'Copy',
                        onPressed: () => told.add('copy'),
                      ),
                  ],
                  child: GlassDraggable<String>(
                    data: 'a thing',
                    enabled: enabled,
                    onDragStarted: () => told.add('started'),
                    child: const SizedBox(
                      width: 160,
                      height: 60,
                      child: _Counts(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> pull(WidgetTester t, {PointerDeviceKind? kind}) async {
      final finger = await t.startGesture(
        t.getCenter(find.byType(_Counts)),
        kind: kind ?? PointerDeviceKind.touch,
      );
      if (kind == null) {
        for (var i = 0; i < 18; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }
      await go(t, finger, const Offset(0, -120));
      await finger.up();
      await t.pumpAndSettle();
    }

    testWidgets('it stays where it is while it is not enabled', (t) async {
      (enabled, menu) = (false, false);
      await pump(t);
      _Counts.made = 0;
      await pull(t);
      await pull(t, kind: PointerDeviceKind.mouse);
      expect(told, isEmpty);

      change(() => enabled = true);
      await t.pumpAndSettle();
      await pull(t, kind: PointerDeviceKind.mouse);
      expect(told, ['started']);

      change(() => enabled = false);
      await t.pumpAndSettle();
      _Counts.made = 0;
      await pull(t);
      expect(told, ['started']);
      expect(_Counts.made, 0, reason: 'the child is the same one');
    });

    testWidgets('a menu that got its rows later carries it off, too', (
      t,
    ) async {
      (enabled, menu) = (true, false);
      await pump(t);
      change(() => menu = true);
      await t.pumpAndSettle();
      final finger = await t.startGesture(t.getCenter(find.byType(_Counts)));
      for (var i = 0; i < 18; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Copy'), findsOneWidget);
      expect(told, isEmpty, reason: 'the hold is the menu alone');
      await go(t, finger, const Offset(0, -120));
      expect(told, ['started']);
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
    });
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

  group('near the edge of a list', () {
    late ScrollController page;
    setUp(() => page = ScrollController());
    tearDown(() => page.dispose());

    // Rows of 60 built as they come into sight; the third can be carried, one far down takes it.
    Future<void> list(
      WidgetTester t, {
      bool lazy = true,
      bool bar = false,
    }) async {
      t.view
        ..physicalSize = const Size(402, 874)
        ..padding = const FakeViewPadding(top: 62, bottom: 34)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Widget row(int i) => SizedBox(
        height: 60,
        child: switch (i) {
          3 => GlassDraggable<String>(
            data: 'a thing',
            onDraggableCanceled: (_, _) => told.add('let go'),
            child: const Center(child: Text('Carry me')),
          ),
          52 => DragTarget<String>(
            onWillAcceptWithDetails: (_) {
              told.add('over');
              return true;
            },
            onAcceptWithDetails: (it) => told.add('got ${it.data}'),
            builder: (_, _, _) => const Text('Drop here'),
          ),
          _ => Text('Row $i'),
        },
      );
      await t.pumpWidget(
        GlassApp(
          home: bar
              ? GlassBarRoom(
                  bar: GlassNavigationBar(
                    title: const Text('A page'),
                    controller: page,
                  ),
                  builder: (_, top) => ListView.builder(
                    controller: page,
                    padding: EdgeInsets.only(top: top),
                    itemCount: 60,
                    itemBuilder: (_, i) => row(i),
                  ),
                )
              : lazy
              ? ListView.builder(
                  controller: page,
                  itemCount: 60,
                  itemBuilder: (_, i) => row(i),
                )
              : SingleChildScrollView(
                  controller: page,
                  child: Column(
                    children: [for (var i = 0; i < 60; i++) row(i)],
                  ),
                ),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<TestGesture> carry(WidgetTester t, double y) async {
      final finger = await held(t, ms: 600);
      final from = t.getCenter(find.text('Carry me').first);
      await go(t, finger, Offset(0, y - from.dy));
      return finger;
    }

    Future<double> scrolled(WidgetTester t, {int frames = 60}) async {
      final there = page.offset;
      for (var i = 0; i < frames; i++) {
        await t.pump(const Duration(microseconds: 16667));
      }
      return page.offset - there;
    }

    testWidgets('it goes back at the top, from 49 points under the bar on', (
      t,
    ) async {
      await list(t, bar: true);
      final finger = await carry(t, 860);
      await scrolled(t, frames: 90);
      await finger.moveTo(const Offset(201, 150));
      await t.pump();
      expect(await scrolled(t), closeTo(-283, 20));
      await finger.moveTo(const Offset(201, 180));
      await t.pump();
      expect(await scrolled(t), 0);
      await finger.cancel();
      await t.pumpAndSettle();
    });

    // Apple's, by the finger's place on a screen 874 high.
    for (final (y, speed) in [(860, 1200), (830, 758), (800, 180), (770, 0)]) {
      testWidgets('at $y the list goes on by $speed points a second', (
        t,
      ) async {
        await list(t);
        final finger = await carry(t, y.toDouble());
        expect(await scrolled(t), closeTo(speed, 30));
        await finger.cancel();
        await t.pumpAndSettle();
      });
    }

    for (final lazy in [true, false]) {
      testWidgets(
        'it stops at the end, and what comes under a finger at rest takes it (${lazy ? 'lazily built' : 'all built'})',
        (t) async {
          await list(t, lazy: lazy);
          final finger = await carry(t, 860);
          await scrolled(t, frames: 300);
          expect(page.offset, page.position.maxScrollExtent);
          expect(told, ['over']);
          await go(
            t,
            finger,
            t.getCenter(find.text('Drop here')) - const Offset(201, 860),
          );
          await finger.up();
          expect(told.last, 'got a thing');
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        },
      );
    }

    testWidgets('let go far from its place it fades where it is', (t) async {
      await list(t);
      final finger = await carry(t, 860);
      await scrolled(t, frames: 90);
      await finger.moveTo(const Offset(201, 300));
      await t.pump();
      final there = page.offset;
      expect(there, greaterThan(900));
      expect(await scrolled(t, frames: 10), 0);
      await finger.up();
      await t.pump();
      final at = t.getRect(find.text('Carry me'));
      await t.pump(const Duration(milliseconds: 150));
      final then = t.getRect(find.text('Carry me'));
      expect(then.center.dy, closeTo(at.center.dy, .5));
      expect(then.width / at.width, closeTo(1.28, .05));
      expect(
        t
            .widget<Strength>(
              find
                  .ancestor(
                    of: find.text('Carry me'),
                    matching: find.byType(Strength),
                  )
                  .first,
            )
            .strength,
        closeTo(.59, .06),
      );
      await t.pumpAndSettle();
      expect(told, ['let go']);
      page.jumpTo(0);
      await t.pumpAndSettle();
      expect(find.text('Carry me'), findsOneWidget);
    });
  });
}

class _Counts extends StatefulWidget {
  const _Counts();
  static int made = 0;
  @override
  State<_Counts> createState() => _CountsState();
}

class _CountsState extends State<_Counts> {
  @override
  void initState() {
    super.initState();
    _Counts.made++;
  }

  @override
  Widget build(BuildContext context) => const Text('Carry me');
}
