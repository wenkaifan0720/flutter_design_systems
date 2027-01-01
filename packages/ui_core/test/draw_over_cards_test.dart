import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Cards of a grid that a finger goes over while they are edited: sideways it chooses, up and down the page scrolls.
void main() {
  late ScrollController scroll;
  late List<int> values;
  late Set<int> chosen;
  late List<Object> told;
  late bool editing, framed;
  late StateSetter change;
  late int taps;

  setUp(() {
    scroll = ScrollController();
    values = List.generate(200, (i) => i);
    chosen = {};
    told = [];
    editing = true;
    framed = false;
    taps = 0;
  });
  tearDown(() => scroll.dispose());

  Widget card(int i, {bool handle = false}) => RawListSelectionItem<int>(
    key: ValueKey(values[i]),
    value: values[i],
    builder: (context, card) {
      final words = Text(card.selected ? 'x${values[i]}' : '${values[i]}');
      return RawButton(
        focusNode: card.focusNode,
        onPressed: card.press,
        builder: (context, _, _) =>
            SizedBox.expand(child: handle ? card.handle(words) : words),
      );
    },
  );

  // A screen of 400 by 800, with bars of 100 and 60 over the page. Three cards of 110 in a row, 15 apart and 20 from the page's sides.
  Widget cards({Axis axis = Axis.vertical, bool handle = false}) =>
      GridView.builder(
        controller: scroll,
        scrollDirection: axis,
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
        ),
        itemCount: values.length,
        itemBuilder: (context, i) => card(i, handle: handle),
      );

  Future<void> grid(
    WidgetTester t, {
    Widget Function()? child,
    Widget Function(Widget list)? around,
    bool asks = false,
    TextDirection direction = TextDirection.ltr,
    bool pushed = false,
  }) async {
    t.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget page(BuildContext context) => StatefulBuilder(
      builder: (context, set) {
        change = set;
        final list = RawScrollPadding(
          padding: const EdgeInsets.only(top: 100, bottom: 60),
          child: RawListSelection<int>(
            values: values,
            selected: chosen,
            multiple: true,
            grid: true,
            editing: editing,
            frameBuilder: framed
                ? (context) => const ColoredBox(color: Color(0x1A000000))
                : null,
            onEditingChanged: asks
                ? (on) => set(() {
                    told.add(on);
                    editing = on;
                  })
                : null,
            onChanged: (now) => set(() {
              told.add(now);
              chosen = now;
            }),
            child: (child ?? cards)(),
          ),
        );
        return around?.call(list) ?? list;
      },
    );
    final navigator = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        navigatorKey: navigator,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: pushed ? const Text('First') : Builder(builder: page),
      ),
    );
    if (pushed) {
      final it = RawPage<void>(
        transitionsBuilder: const SwipeBackPageTransitionsBuilder(_Plain()),
        child: Builder(builder: page),
      );
      navigator.currentState!
          .push(it.createRoute(navigator.currentContext!))
          .ignore();
    }
    await t.pumpAndSettle();
  }

  // The middle of a card, from left to right.
  Offset on(int card) => Offset(
    75 + card % 3 * 125,
    75 + card ~/ 3 * 125 - (scroll.hasClients ? scroll.offset : 0),
  );
  Set<int> from(int a, int b) => {for (var i = a; i <= b; i++) i};

  // A finger does not jump: 10 pixels at a time.
  Future<void> go(
    WidgetTester t,
    TestGesture finger,
    Offset a,
    Offset b,
  ) async {
    final steps = ((b - a).distance / 10).ceil();
    for (var i = 1; i <= steps; i++) {
      await finger.moveTo(Offset.lerp(a, b, i / steps)!);
      await t.pump(const Duration(milliseconds: 8));
    }
  }

  Future<void> hold(WidgetTester t, int frames) async {
    for (var i = 0; i < frames; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('a finger along a row chooses each card it comes to', (t) async {
    await grid(t);
    final finger = await t.startGesture(on(6));
    await finger.moveBy(const Offset(5, 0));
    await t.pump();
    expect(told, isEmpty, reason: 'it may be a tap yet');
    await finger.moveBy(const Offset(1, 0));
    await t.pump();
    expect(chosen, {6});
    await go(t, finger, on(6), on(7));
    expect(chosen, {6, 7});
    await go(t, finger, on(7), on(8));
    expect(chosen, {6, 7, 8});
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, {6, 7, 8});
    expect(scroll.offset, 0);
  });

  testWidgets('it chooses in order, not all in a rectangle', (t) async {
    await grid(t);
    final finger = await t.startGesture(on(8));
    await go(t, finger, on(8), on(7));
    expect(chosen, {7, 8});
    await go(t, finger, on(7), on(10));
    expect(chosen, {8, 9, 10});
    await go(t, finger, on(10), on(9));
    expect(chosen, {8, 9});
    // Once it chooses it goes any way, and the page stays.
    await go(t, finger, on(9), on(13));
    expect(chosen, from(8, 13));
    expect(scroll.offset, 0);
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('it turns back, and cards it leaves are as they were', (t) async {
    chosen = {2, 5, 10};
    await grid(t);
    final finger = await t.startGesture(on(7));
    var at = 7;
    for (final (card, now) in [
      (8, {2, 5, 7, 8, 10}),
      (11, {2, 5, 7, 8, 9, 10, 11}),
      (8, {2, 5, 7, 8, 10}),
      (7, {2, 5, 7, 10}),
      (4, {2, 4, 5, 6, 7, 10}),
      (7, {2, 5, 7, 10}),
    ]) {
      await go(t, finger, on(at), on(card));
      expect(chosen, now, reason: 'at card $card');
      at = card;
    }
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('begun on a chosen card it takes them out', (t) async {
    chosen = {3, 4, 5, 10};
    await grid(t);
    final finger = await t.startGesture(on(4));
    await go(t, finger, on(4), on(5));
    expect(chosen, {3, 10});
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'up and down a finger scrolls the page, and sideways it does not',
    (t) async {
      await grid(t);
      await t.dragFrom(on(13), const Offset(0, -300));
      await t.pumpAndSettle();
      expect(scroll.offset, greaterThan(250));
      final low = scroll.offset;
      await t.dragFrom(const Offset(200, 300), const Offset(0, 100));
      await t.pumpAndSettle();
      expect(scroll.offset, lessThan(low - 50));
      // More down than aside, also if it goes aside later, and after a rest.
      for (final rest in [Duration.zero, const Duration(milliseconds: 300)]) {
        final then = scroll.offset;
        final finger = await t.startGesture(const Offset(200, 500));
        await t.pump(rest);
        await go(t, finger, const Offset(200, 500), const Offset(150, 413));
        await go(t, finger, const Offset(150, 413), const Offset(350, 413));
        await finger.up();
        await t.pumpAndSettle();
        expect(scroll.offset, greaterThan(then + 50), reason: 'after $rest');
      }
      expect(told, isEmpty);
      // As much aside as down.
      final then = scroll.offset;
      final finger = await t.startGesture(const Offset(200, 400));
      await go(t, finger, const Offset(200, 400), const Offset(271, 471));
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, isNotEmpty);
      expect(scroll.offset, then);
    },
  );

  testWidgets(
    'near its foot and its top the page scrolls under the finger, and '
    'cards are chosen that were not built',
    (t) async {
      await grid(t);
      final finger = await t.startGesture(on(12));
      await go(t, finger, on(12), on(13));
      await go(t, finger, on(13), const Offset(200, 680));
      await hold(t, 10);
      expect(scroll.offset, 0, reason: 'the last 56 pixels over the bar');
      // 26 into the 62 pixels: 1200 * (26 / 62) ^ 1.4.
      await finger.moveTo(const Offset(200, 710));
      await t.pump();
      var then = scroll.offset;
      await hold(t, 60);
      expect(scroll.offset - then, closeTo(355 * .96, 15));
      await finger.moveTo(const Offset(200, 790));
      await hold(t, 180);
      expect(scroll.offset, greaterThan(3000));
      expect(find.text('x12'), findsNothing);
      int under(double y) => ((scroll.offset + y - 20) / 125).floor() * 3 + 1;
      await finger.moveTo(const Offset(200, 400));
      await hold(t, 5);
      then = scroll.offset;
      expect(chosen, anyOf(from(12, under(400)), from(12, under(400) - 3)));
      await hold(t, 20);
      expect(scroll.offset, then, reason: 'it rests away from the ends');
      // And back, past the first.
      await finger.moveTo(const Offset(200, 105));
      await hold(t, 320);
      expect(scroll.offset, 0);
      expect(chosen, from(1, 12));
      await finger.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets('right to left', (t) async {
    await grid(t, direction: TextDirection.rtl);
    // Card 6 is the one at the right.
    Offset at(int card) => on(card ~/ 3 * 3 + 2 - card % 3);
    final finger = await t.startGesture(at(6));
    await go(t, finger, at(6), at(7));
    expect(chosen, {6, 7});
    await go(t, finger, at(7), at(8));
    expect(chosen, {6, 7, 8});
    await go(t, finger, at(8), at(11));
    expect(chosen, from(6, 11));
    await go(t, finger, at(11), at(9));
    expect(chosen, from(6, 9));
    await finger.up();
    await t.pumpAndSettle();
    expect(t.getCenter(find.text('x6')).dx, greaterThan(250));
  });

  testWidgets('begun between the cards it takes the first it comes to', (
    t,
  ) async {
    await grid(t);
    const gap = Offset(137, 325);
    final finger = await t.startGesture(gap);
    await go(t, finger, gap, on(7));
    expect(chosen, {7});
    await go(t, finger, on(7), on(8));
    expect(chosen, {7, 8});
    await finger.up();
    await t.pumpAndSettle();
    // Where it meets none it does nothing.
    told.clear();
    final beside = await t.startGesture(const Offset(5, 262));
    await go(t, beside, const Offset(5, 262), const Offset(390, 262));
    await beside.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
  });

  testWidgets('a tap turns a card over, also one that slips', (t) async {
    await grid(t);
    await t.tapAt(on(4));
    await t.pumpAndSettle();
    expect(chosen, {4});
    final finger = await t.startGesture(on(4));
    await finger.moveBy(const Offset(4, 3));
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, isEmpty);
    await t.tapAt(on(4));
    await t.pump();
    await t.tapAt(on(5));
    await t.pumpAndSettle();
    expect(chosen, {4, 5});
  });

  testWidgets('a finger chooses nothing while the cards are not edited, and '
      'stops as editing ends', (t) async {
    editing = false;
    await grid(t);
    var finger = await t.startGesture(on(6));
    await go(t, finger, on(6), on(8));
    await finger.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    change(() => editing = true);
    await t.pumpAndSettle();
    finger = await t.startGesture(on(6));
    await go(t, finger, on(6), on(7));
    expect(chosen, {6, 7});
    change(() => editing = false);
    await t.pump();
    await go(t, finger, on(7), on(11));
    expect(chosen, {6, 7});
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('a mouse draws its frame and no finger\'s way', (t) async {
    framed = true;
    await grid(t);
    final mouse = await t.startGesture(on(6), kind: PointerDeviceKind.mouse);
    await go(t, mouse, on(6), on(8));
    await mouse.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    const gap = Offset(137, 325);
    final frame = await t.startGesture(gap, kind: PointerDeviceKind.mouse);
    await go(t, frame, gap, const Offset(300, 460));
    expect(chosen, {7, 8, 10, 11});
    await frame.up();
    await t.pumpAndSettle();
    // A finger goes over the same cards in order.
    final finger = await t.startGesture(on(6));
    await go(t, finger, on(6), on(7));
    expect(chosen, {6, 8, 10, 11}.union({7}));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('a handle in a card changes nothing', (t) async {
    await grid(t, child: () => cards(handle: true));
    final finger = await t.startGesture(on(6) - const Offset(40, 40));
    await go(
      t,
      finger,
      on(6) - const Offset(40, 40),
      on(3) - const Offset(40, 90),
    );
    await finger.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
  });

  testWidgets('a grid that scrolls sideways has it the other way round', (
    t,
  ) async {
    await grid(
      t,
      child: () => SizedBox(height: 400, child: cards(axis: Axis.horizontal)),
      around: (list) => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(height: 400, child: list),
      ),
    );
    final a = t.getCenter(find.text('3')), b = t.getCenter(find.text('5'));
    final finger = await t.startGesture(a);
    await go(t, finger, a, b);
    expect(chosen, {3, 4, 5});
    await finger.up();
    await t.pumpAndSettle();
    expect(scroll.offset, 0);
    await t.dragFrom(a, const Offset(-150, 0));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(100));
    expect(chosen, {3, 4, 5});
  });

  testWidgets('cards in a page that scrolls, with a button beside them', (
    t,
  ) async {
    await grid(
      t,
      child: () => Column(
        children: [
          SizedBox(
            height: 125,
            child: RawButton(
              onPressed: () => taps++,
              builder: (context, _, _) =>
                  const SizedBox.expand(child: Text('Beside')),
            ),
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            children: [for (var i = 0; i < 60; i++) card(i)],
          ),
        ],
      ),
      around: (list) => SingleChildScrollView(controller: scroll, child: list),
    );
    // The first row lies where the second would.
    Offset there(int card) => on(card + 3) - const Offset(0, 20);
    final beside = await t.startGesture(const Offset(50, 50));
    await go(t, beside, const Offset(50, 50), const Offset(300, 50));
    await beside.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    final finger = await t.startGesture(there(0));
    await go(t, finger, there(0), there(1));
    expect(chosen, {0, 1});
    await go(t, finger, there(1), const Offset(200, 780));
    await hold(t, 60);
    expect(scroll.offset, greaterThan(300));
    expect(chosen.length, greaterThan(18));
    await finger.up();
    await t.pumpAndSettle();
    final then = scroll.offset;
    await t.dragFrom(const Offset(200, 400), const Offset(0, 200));
    await t.pumpAndSettle();
    expect(scroll.offset, lessThan(then));
  });

  testWidgets('the strip at the leading edge swipes the page back', (t) async {
    for (final direction in TextDirection.values) {
      final ltr = direction == TextDirection.ltr;
      Offset there(double x) => Offset(ltr ? x : 400 - x, 325);
      told.clear();
      chosen = {};
      await grid(
        t,
        direction: direction,
        child: () => GridView.count(
          controller: scroll,
          crossAxisCount: 3,
          children: [for (var i = 0; i < 60; i++) card(i)],
        ),
        pushed: true,
      );
      // Beside it the cards have the finger, though the page could go.
      final finger = await t.startGesture(there(40));
      await go(t, finger, there(40), there(200));
      expect(chosen, {6, 7}, reason: '$direction');
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('First'), findsNothing);
      told.clear();
      final back = await t.startGesture(there(10));
      await go(t, back, there(10), there(330));
      await back.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
      expect(find.text('First'), findsOneWidget, reason: '$direction');
    }
  });

  testWidgets('two fingers begin to edit and choose the card under them', (
    t,
  ) async {
    editing = false;
    await grid(t, asks: true);
    final one = await t.startGesture(on(7) - const Offset(20, 0), pointer: 11),
        two = await t.startGesture(on(7) + const Offset(20, 0), pointer: 12);
    for (var i = 0; i < 13; i++) {
      await one.moveBy(const Offset(10, 0));
      await two.moveBy(const Offset(10, 0));
      await t.pump();
    }
    expect(told.first, true);
    expect(chosen, {7, 8});
    await one.up();
    await two.up();
    await t.pumpAndSettle();
    expect(editing, isTrue);
  });

  testWidgets('the keys go on as before', (t) async {
    await grid(t);
    final finger = await t.startGesture(on(6));
    await go(t, finger, on(6), on(8));
    await finger.up();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(chosen, {6, 7, 8}, reason: 'while editing they only move');
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(chosen.length, 4);
  });
}

// A page that comes and goes without a movement of its own.
class _Plain extends PageTransitionsBuilder {
  const _Plain();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
