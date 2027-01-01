import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Cards of a grid, chosen by a frame that a mouse draws round them and by the arrow keys.
void main() {
  const frame = ValueKey('frame');
  late ScrollController scroll;
  late List<int> values;
  late Set<int> chosen;
  late List<Set<int>> told;
  late bool editing, framed;
  late StateSetter change;
  late int taps;

  setUp(() {
    scroll = ScrollController();
    values = List.generate(202, (i) => i);
    chosen = {};
    told = [];
    editing = false;
    framed = true;
    taps = 0;
  });
  tearDown(() => scroll.dispose());

  // A screen of 800 by 600 with a bar of 60 at its foot. Four cards of 160 by 120 in a row, 40 apart and 20 from the page's sides.
  Future<void> grid(
    WidgetTester t, {
    Widget Function(Widget list)? around,
    Widget Function(Widget Function(int i) card)? cards,
    TextDirection direction = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget card(int i) => RawListSelectionItem<int>(
      key: ValueKey(values[i]),
      value: values[i],
      builder: (context, card) => RawButton(
        focusNode: card.focusNode,
        onPressed: card.press,
        builder: (context, _, _) => ColoredBox(
          color: const Color(0xFF808080),
          child: SizedBox(
            width: 160,
            height: 120,
            child: Text(card.selected ? 'x${values[i]}' : '${values[i]}'),
          ),
        ),
      ),
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Directionality(
          textDirection: direction,
          child: StatefulBuilder(
            builder: (context, set) {
              change = set;
              final list = RawListSelection<int>(
                values: values,
                selected: chosen,
                multiple: true,
                editing: editing,
                grid: true,
                frameBuilder: framed
                    ? (context) =>
                          const ColoredBox(key: frame, color: Color(0x1A000000))
                    : null,
                onChanged: (now) => set(() {
                  told.add(now);
                  chosen = now;
                }),
                child: cards != null
                    ? cards(card)
                    : GridView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.all(20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 40,
                              crossAxisSpacing: 40,
                              mainAxisExtent: 120,
                            ),
                        itemCount: values.length,
                        itemBuilder: (context, i) => card(i),
                      ),
              );
              return RawScrollPadding(
                padding: const EdgeInsets.only(bottom: 60),
                child: around == null ? list : around(list),
              );
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // The gap before the card in [column] and over the one in [row].
  Offset gap(int column, int row) => Offset(200.0 * column, 160.0 * row);
  Future<TestGesture> press(WidgetTester t, Offset at) =>
      t.startGesture(at, kind: PointerDeviceKind.mouse);

  testWidgets('each card is chosen as the frame touches it, and as it was '
      'before once the frame leaves it', (t) async {
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await t.pump();
    expect(find.byKey(frame), findsNothing);
    // To 1 before the card 5, then 1 over it.
    await mouse.moveTo(const Offset(219, 179));
    await t.pump();
    expect(chosen, isEmpty);
    expect(
      t.getRect(find.byKey(frame)),
      const Rect.fromLTRB(200, 160, 219, 179),
    );
    await mouse.moveTo(const Offset(221, 181));
    await t.pump();
    expect(chosen, {5});
    await mouse.moveTo(const Offset(430, 400));
    await t.pump();
    expect(chosen, {5, 6, 9, 10});
    await mouse.moveTo(const Offset(430, 181));
    await t.pump();
    expect(chosen, {5, 6});
    // Over to the other side of where it began.
    await mouse.moveTo(const Offset(150, 130));
    await t.pump();
    expect(chosen, {0});
    expect(
      t.getRect(find.byKey(frame)),
      const Rect.fromLTRB(150, 130, 200, 160),
    );
    await mouse.moveTo(const Offset(190, 150));
    await t.pump();
    expect(chosen, isEmpty);
    await mouse.moveTo(const Offset(221, 181));
    await mouse.up();
    await t.pumpAndSettle();
    expect(chosen, {5});
    expect(find.byKey(frame), findsNothing);
  });

  testWidgets('a press on the background lets go of what was chosen', (
    t,
  ) async {
    chosen = {1, 2};
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await t.pump();
    expect(chosen, isEmpty);
    await mouse.up();
    await t.pump();
    expect(told, hasLength(1));
    await t.tapAt(gap(1, 1), kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(told, hasLength(1), reason: 'nothing was chosen any more');
  });

  testWidgets(
    'with Shift, or Cmd or Ctrl, it turns each card over',
    (t) async {
      final apple = defaultTargetPlatform == TargetPlatform.macOS;
      for (final key in [
        LogicalKeyboardKey.shiftLeft,
        if (apple)
          LogicalKeyboardKey.metaLeft
        else
          LogicalKeyboardKey.controlLeft,
      ]) {
        chosen = {0, 5, 11};
        await grid(t);
        await t.sendKeyDownEvent(key);
        final mouse = await press(t, gap(1, 1));
        await t.pump();
        expect(chosen, {0, 5, 11});
        await mouse.moveTo(const Offset(430, 300));
        await t.sendKeyUpEvent(key);
        await mouse.moveTo(const Offset(430, 310));
        await t.pump();
        expect(chosen, {0, 6, 11}, reason: 'the key counts as it begins');
        await mouse.moveTo(const Offset(210, 310));
        await t.pump();
        expect(chosen, {0, 5, 11});
        await mouse.up();
        await t.pumpAndSettle();
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets(
    'on an iPad it adds the cards with Shift, and turns them over with Cmd',
    (t) async {
      for (final (key, after) in [
        (LogicalKeyboardKey.shiftLeft, {0, 5, 6, 11}),
        (LogicalKeyboardKey.metaLeft, {0, 6, 11}),
      ]) {
        chosen = {0, 5, 11};
        await grid(t);
        await t.sendKeyDownEvent(key);
        final mouse = await press(t, gap(1, 1));
        await mouse.moveTo(const Offset(430, 310));
        await t.pump();
        expect(chosen, after, reason: key.debugName);
        await mouse.up();
        await t.sendKeyUpEvent(key);
        await t.pumpAndSettle();
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('while the cards are edited it turns them over too', (t) async {
    chosen = {5};
    editing = true;
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await mouse.moveTo(const Offset(430, 300));
    await t.pump();
    expect(chosen, {6});
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('a finger, the right button and a click with Control draw none', (
    t,
  ) async {
    chosen = {1};
    await grid(t);
    final finger = await t.startGesture(gap(1, 2));
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(10, -30));
      await t.pump();
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(50));
    scroll.jumpTo(0);
    await t.pump();
    final right = await t.startGesture(
      gap(1, 1),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await right.moveBy(const Offset(200, 200));
    await right.up();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.tapAt(gap(1, 1), kind: PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pump();
    expect(told, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a press on a card or on a button between them draws none', (
    t,
  ) async {
    await grid(
      t,
      cards: (card) => ListView(
        controller: scroll,
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => taps++,
                  child: const SizedBox(
                    width: 90,
                    height: 60,
                    child: ColoredBox(color: Color(0xFF000000)),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < 3; i++)
            Align(alignment: Alignment.centerLeft, child: card(i)),
        ],
      ),
    );
    // On a card, then on the button.
    for (final at in [const Offset(50, 100), const Offset(50, 30)]) {
      final mouse = await press(t, at);
      await mouse.moveBy(const Offset(0, 5));
      await mouse.moveBy(const Offset(200, 200));
      await t.pump();
      expect(find.byKey(frame), findsNothing);
      await mouse.up();
      await t.pumpAndSettle();
    }
    expect(told, isEmpty);
    await t.tapAt(const Offset(50, 30), kind: PointerDeviceKind.mouse);
    expect(taps, 1);
    final mouse = await press(t, const Offset(400, 30));
    await mouse.moveTo(const Offset(100, 200));
    await t.pump();
    expect(chosen, {0, 1});
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('the thumb of a scrollbar scrolls and draws none', (t) async {
    await grid(
      t,
      around: (list) => RawScrollbar(
        controller: scroll,
        thumbVisibility: true,
        thickness: 16,
        interactive: true,
        child: list,
      ),
    );
    final mouse = await press(t, const Offset(792, 4));
    await mouse.moveBy(const Offset(-5, 20));
    await mouse.moveBy(const Offset(-100, 100));
    await t.pump();
    expect(scroll.offset, greaterThan(200));
    expect(find.byKey(frame), findsNothing);
    await mouse.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
  });

  testWidgets('a click on the background is still one for the page', (t) async {
    await grid(
      t,
      around: (list) => GestureDetector(onTap: () => taps++, child: list),
    );
    await t.tapAt(gap(1, 1), kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(taps, 1);
    final mouse = await press(t, gap(1, 1));
    await mouse.moveTo(const Offset(210, 190));
    await mouse.moveTo(const Offset(230, 190));
    await t.pump();
    expect(chosen, {5});
    await mouse.up();
    await t.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('near an edge the page scrolls, faster the nearer, and past it '
      'faster the farther', (t) async {
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    Future<double> pace(double y) async {
      await mouse.moveTo(Offset(430, y));
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      final then = scroll.offset;
      for (var i = 0; i < 25; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      return (scroll.offset - then) / .4;
    }

    // The bar begins at 540.
    expect(await pace(485), 0);
    expect(await pace(500), closeTo(80, 1));
    expect(await pace(540), closeTo(400, 1));
    expect(await pace(550), closeTo(400, 1));
    expect(await pace(590), closeTo(1000, 1));
    final gone = scroll.offset;
    expect(
      t.getRect(find.byKey(frame)),
      // Cut off by the list, not by the frame: it began above the page.
      Rect.fromLTRB(200, 160 - gone.roundToDouble(), 430, 590),
    );
    final rows = ((gone + 590 - 20) / 160).floor();
    final all = {
      for (var row = 1; row <= rows; row++) ...{row * 4 + 1, row * 4 + 2},
    };
    expect(chosen, all);
    expect(find.byKey(const ValueKey(5)), findsNothing);
    // Back to where it began.
    await mouse.moveTo(const Offset(430, -40));
    for (var i = 0; i < 200 && scroll.offset > 0; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await mouse.moveTo(const Offset(210, 150));
    await t.pump();
    expect(scroll.offset, 0);
    expect(chosen, isEmpty);
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('a wheel scrolls the page under the frame', (t) async {
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await mouse.moveTo(const Offset(390, 300));
    await t.pump();
    expect(chosen, {5});
    await t.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(390, 300),
        scrollDelta: Offset(0, 160),
      ),
    );
    await t.pump();
    expect(scroll.offset, 160);
    expect(t.getRect(find.byKey(frame)), const Rect.fromLTRB(200, 0, 390, 300));
    await t.pump();
    expect(chosen, {5, 9});
    // So far that rows are passed without being built.
    scroll.jumpTo(160 * 20);
    await t.pump();
    await t.pump();
    expect(chosen, {for (var row = 1; row <= 21; row++) row * 4 + 1});
    scroll.jumpTo(0);
    await t.pump();
    await t.pump();
    expect(chosen, {5});
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('cards that lie in a page which scrolls', (t) async {
    await grid(
      t,
      around: (list) => SingleChildScrollView(
        controller: scroll,
        child: Padding(padding: const EdgeInsets.only(top: 40), child: list),
      ),
      cards: (card) => Wrap(
        spacing: 40,
        runSpacing: 40,
        children: [for (var i = 0; i < 60; i++) card(i)],
      ),
    );
    // Cards at 0, 200, 400 and 600, rows at 40, 200, 360.
    final mouse = await press(t, const Offset(180, 180));
    await mouse.moveTo(const Offset(210, 210));
    await t.pump();
    expect(chosen, {5});
    await t.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(210, 210),
        scrollDelta: Offset(0, 160),
      ),
    );
    await t.pump();
    expect(
      t.getRect(find.byKey(frame)),
      const Rect.fromLTRB(180, 20, 210, 210),
    );
    await t.pump();
    expect(chosen, {5, 9});
    await mouse.moveTo(const Offset(210, 590));
    for (var i = 0; i < 200; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.offset, scroll.position.maxScrollExtent);
    expect(chosen, {for (var row = 1; row < 15; row++) row * 4 + 1});
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('cards that go while the frame is drawn go from it', (t) async {
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await mouse.moveTo(const Offset(390, 400));
    await t.pump();
    expect(chosen, {5, 9});
    change(() => values = [...values]..remove(9));
    await t.pump();
    await mouse.moveTo(const Offset(391, 400));
    await t.pump();
    expect(chosen, {5, 10}, reason: '10 stands where 9 was');
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('the page stays where it is when the frame comes and goes', (
    t,
  ) async {
    framed = false;
    await grid(t);
    scroll.jumpTo(320);
    await t.pump();
    final mouse = await press(t, const Offset(200, 160));
    await mouse.moveTo(const Offset(390, 400));
    await mouse.up();
    expect(told, isEmpty);
    change(() => framed = true);
    await t.pump();
    expect(scroll.offset, 320);
    final other = await press(t, const Offset(200, 160));
    await other.moveTo(const Offset(390, 300));
    await t.pump();
    expect(find.byKey(frame), findsOneWidget);
    change(() => framed = false);
    await t.pump();
    expect(find.byKey(frame), findsNothing);
    expect(scroll.offset, 320);
    final now = chosen;
    await other.moveTo(const Offset(600, 500));
    await other.up();
    await t.pumpAndSettle();
    expect(chosen, now);
  });

  testWidgets('the keys go on from the frame', (t) async {
    await grid(t);
    final mouse = await press(t, gap(1, 1));
    await mouse.moveTo(const Offset(430, 400));
    await mouse.up();
    await t.pumpAndSettle();
    expect(chosen, {5, 6, 9, 10});
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(chosen, {10});
    // After a click on the background nothing is chosen, and the keys are still the list's.
    await t.tapAt(gap(1, 1), kind: PointerDeviceKind.mouse);
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyA);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await t.pump();
    expect(chosen, hasLength(202));
    await t.tapAt(gap(1, 1), kind: PointerDeviceKind.mouse);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(chosen, {0});
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('after a frame Left and Up go on from its first card, Right and '
      'Down from its last row', (t) async {
    await grid(t);
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowLeft, 4),
      (LogicalKeyboardKey.arrowUp, 1),
      (LogicalKeyboardKey.arrowRight, 10),
      (LogicalKeyboardKey.arrowDown, 13),
    ]) {
      final mouse = await press(t, gap(1, 1));
      await mouse.moveTo(const Offset(430, 400));
      await mouse.up();
      await t.pumpAndSettle();
      expect(chosen, {5, 6, 9, 10});
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
      expect(chosen, {to}, reason: key.debugName);
    }
  });

  testWidgets('where a mouse drags the page, it scrolls and draws no frame', (
    t,
  ) async {
    await grid(
      t,
      around: (list) => ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        child: list,
      ),
    );
    final mouse = await press(t, gap(1, 2));
    await mouse.moveBy(const Offset(0, -20));
    await mouse.moveBy(const Offset(100, -100));
    await t.pump();
    expect(find.byKey(frame), findsNothing);
    expect(chosen, isEmpty);
    expect(scroll.offset, greaterThan(90));
    await mouse.up();
    await t.pumpAndSettle();
  });

  group('the arrow keys', () {
    Future<void> go(
      WidgetTester t,
      int from,
      List<(LogicalKeyboardKey, int)> keys,
    ) async {
      await t.tap(find.byKey(ValueKey(from)), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      for (final (key, to) in keys) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(chosen, {to}, reason: '${key.debugName} to $to');
      }
    }

    const up = LogicalKeyboardKey.arrowUp,
        down = LogicalKeyboardKey.arrowDown,
        left = LogicalKeyboardKey.arrowLeft,
        right = LogicalKeyboardKey.arrowRight;

    testWidgets('go to the card beside, above and below', (t) async {
      await grid(t);
      await go(t, 5, [
        (right, 6),
        (right, 7),
        (right, 7),
        (down, 11),
        (left, 10),
        (up, 6),
        (up, 2),
        (up, 2),
      ]);
      await go(t, 5, [(left, 4), (left, 4)]);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('right to left as well', (t) async {
      await grid(t, direction: TextDirection.rtl);
      await go(t, 5, [
        (right, 4),
        (right, 4),
        (left, 5),
        (left, 6),
        (down, 10),
      ]);
    });

    testWidgets('go on through rows that are not built, to a short last one', (
      t,
    ) async {
      await grid(t);
      await go(t, 3, [
        for (var row = 1; row < 50; row++) (down, row * 4 + 3),
        (down, 201),
        (down, 201),
        (right, 201),
        (up, 197),
      ]);
      expect(
        t.getRect(find.byKey(const ValueKey(197))).top,
        greaterThanOrEqualTo(0),
      );
    });

    testWidgets('from a card that was scrolled away', (t) async {
      await grid(t);
      await go(t, 5, []);
      scroll.jumpTo(4000);
      await t.pumpAndSettle();
      await t.sendKeyEvent(down);
      await t.pumpAndSettle();
      expect(chosen, {9});
      expect(
        t.getRect(find.byKey(const ValueKey(9))).top,
        inInclusiveRange(0, 480),
      );
    });

    testWidgets('with Shift choose all between', (t) async {
      await grid(t);
      await go(t, 5, []);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      for (final (key, to) in [(down, 9), (right, 10), (up, 6), (up, 2)]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(chosen, {
          for (var i = to < 5 ? to : 5; i <= (to < 5 ? 5 : to); i++) i,
        });
      }
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    });
  });
}
