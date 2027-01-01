import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Several rows chosen by drawing over them: along their handles while the list is edited, or with two fingers.
void main() {
  const high = 40.0;
  late ScrollController scroll;
  late List<int> values;
  late Set<int> chosen;
  late bool editing;
  late List<Object> told;
  late StateSetter change;

  setUp(() {
    scroll = ScrollController();
    values = List.generate(200, (i) => i);
    chosen = {};
    editing = true;
    told = [];
  });
  tearDown(() => scroll.dispose());

  // A screen of 400 by 800, with bars of 100 and 60 over the list. A row has its handle at the start, 64 wide.
  Future<void> list(WidgetTester t, {bool asks = true}) async {
    t.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: StatefulBuilder(
          builder: (context, set) {
            change = set;
            return RawScrollPadding(
              padding: const EdgeInsets.only(top: 100, bottom: 60),
              child: RawListSelection<int>(
                values: values,
                selected: chosen,
                multiple: true,
                editing: editing,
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
                child: ListView.builder(
                  controller: scroll,
                  itemCount: values.length,
                  itemExtent: high,
                  itemBuilder: (context, i) => RawListSelectionItem<int>(
                    value: values[i],
                    builder: (context, row) => RawButton(
                      focusNode: row.focusNode,
                      onPressed: row.press,
                      builder: (context, _, _) => Row(
                        children: [
                          row.handle(
                            SizedBox(
                              width: 64,
                              height: high,
                              child: Text(row.selected ? 'x' : 'o'),
                            ),
                          ),
                          Expanded(child: Text('Row ${values[i]}')),
                        ],
                      ),
                    ),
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

  // The middle of a row, on its handle or on its words.
  Offset on(int row, {bool words = false}) =>
      Offset(words ? 200 : 30, row * high + high / 2 - scroll.offset);
  Set<int> from(int a, int b) => {for (var i = a; i <= b; i++) i};

  Future<void> hold(WidgetTester t, int frames) async {
    for (var i = 0; i < frames; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('a finger along the handles chooses each row it comes to', (
    t,
  ) async {
    await list(t);
    final finger = await t.startGesture(on(4));
    await t.pump(const Duration(seconds: 1));
    expect(told, isEmpty, reason: 'a finger that rests chooses nothing');
    await finger.moveBy(const Offset(0, 4));
    await t.pump();
    expect(chosen, {4}, reason: 'the first as soon as it moves');
    for (var row = 5; row < 9; row++) {
      await finger.moveTo(on(row));
      await t.pump();
      expect(chosen, from(4, row));
    }
    // It may go off the handles.
    await finger.moveTo(on(12, words: true));
    await t.pump();
    expect(chosen, from(4, 12), reason: 'none is left out');
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, from(4, 12));
    expect(scroll.offset, 0);
    expect(editing, isTrue);
  });

  testWidgets('it turns back, and rows it leaves are as they were', (t) async {
    chosen = {1, 6};
    await list(t);
    final finger = await t.startGesture(on(4));
    for (final (row, now) in [
      (8, {1, 4, 5, 6, 7, 8}),
      (5, {1, 4, 5, 6}),
      (4, {1, 4, 6}),
      (2, {1, 2, 3, 4, 6}),
      (1, {1, 2, 3, 4, 6}),
      (3, {1, 3, 4, 6}),
    ]) {
      await finger.moveTo(on(row));
      await t.pump();
      expect(chosen, now, reason: 'at row $row');
    }
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('begun on a chosen row it takes them out', (t) async {
    chosen = {4, 5, 9};
    await list(t);
    final finger = await t.startGesture(on(4));
    await finger.moveTo(on(7));
    await t.pump();
    expect(chosen, {9});
    await finger.moveTo(on(4));
    await t.pump();
    expect(chosen, {5, 9});
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('the app hears of a turn back in the same frame', (t) async {
    await list(t);
    final finger = await t.startGesture(on(4));
    await finger.moveTo(on(5));
    await finger.moveTo(on(9));
    await finger.moveTo(on(4));
    await t.pump();
    expect(chosen, {4});
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'near the foot the list scrolls and rows are chosen that were not '
    'built, and back',
    (t) async {
      await list(t);
      final finger = await t.startGesture(on(5));
      await finger.moveTo(const Offset(30, 690));
      await hold(t, 5);
      expect(chosen, from(5, 17));
      // 41 into the 62 pixels: 1200 * (41 / 62) ^ 1.4.
      await finger.moveTo(const Offset(30, 725));
      await t.pump();
      final then = scroll.offset;
      await hold(t, 60);
      expect(scroll.offset - then, closeTo(672 * .96, 20));
      await finger.moveTo(const Offset(30, 780));
      await hold(t, 180);
      expect(scroll.offset, greaterThan(3500));
      expect(find.text('Row 5'), findsNothing);
      int under(double y) => ((scroll.offset + y) / high).floor();
      expect(chosen, from(5, under(780)));
      await finger.moveTo(const Offset(30, 400));
      await hold(t, 5);
      final rest = scroll.offset;
      expect(chosen, from(5, under(400)));
      await hold(t, 20);
      expect(scroll.offset, rest);
      // Up again, past the row it began with.
      await finger.moveTo(const Offset(30, 60));
      for (var i = 0; i < 400 && scroll.offset > 0; i++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(chosen, from(5, under(60)), reason: 'at ${scroll.offset}');
        if (under(60) <= 5) break;
      }
      await hold(t, 60);
      expect(scroll.offset, 0);
      expect(chosen, from(1, 5));
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, from(1, 5));
    },
  );

  testWidgets('a finger on the words scrolls, a tap turns a row over', (
    t,
  ) async {
    chosen = {3};
    await list(t);
    await t.drag(find.text('Row 9'), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(100));
    expect(told, isEmpty);
    scroll.jumpTo(0);
    await t.pump();
    await t.tapAt(on(5, words: true));
    await t.pump();
    expect(chosen, {3, 5});
    await t.tapAt(on(3));
    await t.pump();
    expect(chosen, {5}, reason: 'on the handle too');
  });

  testWidgets('a mouse draws along the handles as well', (t) async {
    await list(t);
    final mouse = await t.startGesture(on(4), kind: PointerDeviceKind.mouse);
    await mouse.moveTo(on(6));
    await t.pump();
    expect(chosen, {4, 5, 6});
    await mouse.up();
    await t.pumpAndSettle();
    expect(chosen, {4, 5, 6});
    // On from there with the keys.
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.tapAt(on(9), kind: PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pump();
    expect(chosen, from(4, 9));
  });

  testWidgets('while editing the arrows only move, Space and Enter turn over', (
    t,
  ) async {
    chosen = {2};
    await list(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(chosen, {2});
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(chosen, {2, 3});
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(chosen, {3});
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('nothing is drawn while the list is not edited', (t) async {
    editing = false;
    await list(t, asks: false);
    final finger = await t.startGesture(on(12));
    await finger.moveTo(on(9));
    await finger.moveTo(on(6));
    await t.pump();
    expect(scroll.offset, greaterThan(100));
    expect(told, isEmpty);
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('it stops when editing ends and when its first row goes', (
    t,
  ) async {
    await list(t);
    var finger = await t.startGesture(on(4));
    await finger.moveTo(on(6));
    await t.pump();
    change(() => editing = false);
    await t.pump();
    await finger.moveTo(on(9));
    await t.pump();
    expect(chosen, from(4, 6));
    await finger.up();
    change(() {
      editing = true;
      chosen = {};
    });
    await t.pumpAndSettle();
    finger = await t.startGesture(on(4));
    await finger.moveTo(on(6));
    await t.pump();
    change(() => values = [...values]..remove(4));
    await t.pump();
    await finger.moveTo(on(9));
    await t.pump();
    expect(chosen, from(4, 6));
    await finger.up();
    await t.pumpAndSettle();
  });

  group('two fingers', () {
    Future<(TestGesture, TestGesture)> two(
      WidgetTester t,
      int row, {
      double x = 150,
    }) async => (
      await t.startGesture(on(row) + Offset(x, 0), pointer: 7),
      await t.startGesture(on(row) + Offset(x + 60, 0), pointer: 8),
    );

    testWidgets('that tap a row begin to edit with it alone', (t) async {
      editing = false;
      chosen = {1};
      await list(t);
      final (a, b) = await two(t, 5);
      await t.pump(const Duration(milliseconds: 80));
      expect(told, isEmpty);
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(told, [
        true,
        {5},
      ]);
      // Editing, another tap turns a row over.
      final (c, d) = await two(t, 6);
      await d.up();
      await c.up();
      await t.pumpAndSettle();
      expect(chosen, {5, 6});
      expect(editing, isTrue);
    });

    testWidgets('that go down over rows choose them', (t) async {
      editing = false;
      await list(t);
      final (a, b) = await two(t, 5);
      for (final row in [6, 8]) {
        await a.moveTo(on(row) + const Offset(150, 0));
        await b.moveTo(on(row) + const Offset(210, 0));
        await t.pump();
      }
      expect(told.first, true);
      expect(chosen, from(5, 8));
      expect(scroll.offset, 0);
      await a.moveTo(on(6) + const Offset(150, 0));
      await b.moveTo(on(6) + const Offset(210, 0));
      await t.pump();
      expect(chosen, {5, 6});
      await a.up();
      // The other goes on alone, and does nothing.
      await b.moveTo(on(12) + const Offset(210, 0));
      await t.pump();
      expect(chosen, {5, 6});
      expect(scroll.offset, 0);
      await b.up();
      await t.pumpAndSettle();
      // And one finger scrolls again.
      await t.drag(find.text('Row 9'), const Offset(0, -200));
      expect(scroll.offset, greaterThan(100));
      await t.pumpAndSettle();
    });

    testWidgets('near the foot scroll the list and choose on', (t) async {
      editing = false;
      await list(t);
      final (a, b) = await two(t, 5);
      await a.moveTo(const Offset(180, 735));
      await b.moveTo(const Offset(240, 735));
      await hold(t, 120);
      expect(scroll.offset, greaterThan(1000));
      expect(chosen, from(5, ((scroll.offset + 735) / high).floor()));
      await a.up();
      final rest = scroll.offset;
      await hold(t, 30);
      expect(scroll.offset, closeTo(rest, 1));
      await b.up();
      await t.pumpAndSettle();
    });

    testWidgets('of which the first scrolls already choose nothing', (t) async {
      editing = false;
      await list(t);
      final a = await t.startGesture(on(12, words: true), pointer: 7);
      await a.moveBy(const Offset(0, -20));
      await a.moveBy(const Offset(0, -20));
      await t.pump();
      final was = scroll.offset;
      expect(was, greaterThan(0));
      final b = await t.startGesture(
        on(12, words: true) + const Offset(60, 0),
        pointer: 8,
      );
      for (var i = 0; i < 5; i++) {
        await a.moveBy(const Offset(0, -10));
        await b.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scroll.offset, greaterThan(was + 30));
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
      expect(editing, isFalse);
      // The next two do.
      scroll.jumpTo(0);
      await t.pump();
      final (c, d) = await two(t, 5);
      await c.up();
      await d.up();
      await t.pumpAndSettle();
      expect(chosen, {5});
    });

    testWidgets('that spread do nothing', (t) async {
      editing = false;
      await list(t);
      final (a, b) = await two(t, 5);
      for (var i = 0; i < 6; i++) {
        await a.moveBy(const Offset(-4, -4));
        await b.moveBy(const Offset(4, 4));
        await t.pump();
      }
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
      expect(scroll.offset, 0);
    });

    testWidgets('scroll where the app does not ask for them', (t) async {
      editing = false;
      await list(t, asks: false);
      final (a, b) = await two(t, 10);
      for (var i = 0; i < 6; i++) {
        await a.moveBy(const Offset(0, -10));
        await b.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scroll.offset, greaterThan(20));
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
    });

    testWidgets('one alone taps and holds as before', (t) async {
      editing = false;
      await list(t);
      await t.tapAt(on(5, words: true));
      await t.pump();
      expect(chosen, {5});
      expect(editing, isFalse);
    });
  });

  testWidgets('a widget inside a row finds what the row was given', (t) async {
    final seen = <(bool, bool)>[];
    final inside = Builder(
      builder: (context) {
        final row = RawListSelectionItem.maybeOf(context);
        if (row != null) seen.add((row.selected, row.editing));
        return SizedBox(height: 20, child: Text('${row == null}'));
      },
    );
    Widget page({bool editing = false, Set<int> selected = const {}}) =>
        Directionality(
          textDirection: TextDirection.ltr,
          child: RawListSelection<int>(
            values: const [1],
            selected: selected,
            multiple: true,
            editing: editing,
            onChanged: (_) {},
            child: RawListSelectionItem<int>(
              value: 1,
              builder: (context, row) => row.handle(inside),
            ),
          ),
        );
    await t.pumpWidget(page());
    await t.pumpWidget(page());
    await t.pumpWidget(page(editing: true));
    await t.pumpWidget(page(editing: true, selected: {1}));
    expect(seen, [(false, false), (false, true), (true, true)]);
    await t.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: inside),
    );
    expect(find.text('true'), findsOneWidget);
  });

  test('editing one row at a time is a mistake', () {
    expect(
      () => RawListSelection<int>(
        values: const [],
        selected: const {},
        onChanged: null,
        editing: true,
        child: const SizedBox(),
      ),
      throwsAssertionError,
    );
  });
}
