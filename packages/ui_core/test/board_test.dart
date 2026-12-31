// A board: cards dragged by a mouse and a finger, moved with the keyboard, and
// lists the app holds.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late Map<String, List<String>> lists;
  late List<RawBoardMove<String>> moves;
  late Map<String, RawBoardItemDetails> cards;
  late Map<Object, RawBoardColumnDetails<String>> columns;
  // How often each card was built.
  late Set<String> built;
  setUp(() {
    lists = {
      'todo': ['a', 'b', 'c'],
      'doing': ['d', 'e'],
      'done': [],
    };
    moves = [];
    cards = {};
    columns = {};
    built = {};
  });

  void make(RawBoardMove<String> move) {
    lists[move.from.column]!.removeAt(move.from.index);
    lists[move.to.column]!.insert(move.to.index, move.item);
  }

  Widget board({
    bool moves_ = true,
    bool makes = true,
    bool Function(RawBoardMove<String>)? canMove,
    ValueChanged<String>? onActivate,
    TextDirection direction = TextDirection.ltr,
    bool still = false,
    Size size = const Size(800, 400),
    double cardHeight = 40,
    bool reader = false,
    Size? step,
    bool shown = true,
    bool touchDrags = true,
    Map<CustomSemanticsAction, VoidCallback> Function(String)? actionsOf,
  }) => harness(
    textDirection: direction,
    reduceMotion: still,
    Visibility(
      visible: shown,
      maintainState: true,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(
          size: size,
          child: StatefulBuilder(
            builder: (context, setState) => RawBoard<String>(
              columnWidth: 200,
              columnSpacing: 10,
              itemSpacing: 10,
              moveStep: step,
              columns: [
                for (final MapEntry(:key, :value) in lists.entries)
                  RawBoardColumn(id: key, label: key, items: [...value]),
              ],
              labelOf: (item) => item,
              canMove: canMove,
              onActivate: onActivate,
              touchDrags: touchDrags,
              actionsOf: actionsOf,
              onMove: moves_
                  ? (move) {
                      moves.add(move);
                      if (makes) setState(() => make(move));
                    }
                  : null,
              slotBuilder: (context) => const SizedBox(key: ValueKey('slot')),
              columnBuilder: (context, column, cards) {
                columns[column.column.id] = column;
                return Column(
                  children: [
                    SizedBox(
                      height: 20,
                      child: Text('[${column.column.label}]'),
                    ),
                    Expanded(child: cards),
                  ],
                );
              },
              itemBuilder: (context, item, details) {
                built.add(item);
                if (!details.isDragged || details.lift.value == 0) {
                  cards[item] = details;
                }
                return SizedBox(height: cardHeight, child: Text(item));
              },
            ),
          ),
        ),
      ),
    ),
  );

  final slot = find.byKey(const ValueKey('slot'));
  Finder card(String item) =>
      find.ancestor(of: find.text(item), matching: find.byType(RawButton));

  // Drags [item] by [by] in steps, a frame after each.
  Future<TestGesture> drag(
    WidgetTester tester,
    String item,
    Offset by, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(item)),
      kind: kind,
    );
    if (kind == PointerDeviceKind.touch) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(by / 10);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 300));
    return gesture;
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> focus(WidgetTester tester, String item) async {
    tester.widget<RawButton>(card(item)).focusNode!.requestFocus();
    await tester.pumpAndSettle();
  }

  group('a pointer', () {
    testWidgets('moves a card within its column; the others make room', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(0, 55));
      // The slot is between b and c.
      expect(tester.getTopLeft(slot).dy, 20 + 50);
      expect(tester.getTopLeft(card('b')).dy, 20);
      expect(tester.getTopLeft(card('c')).dy, 20 + 100);
      expect(moves, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves, const [
        RawBoardMove(
          item: 'a',
          from: RawBoardPlace('todo', 0),
          to: RawBoardPlace('todo', 1),
        ),
      ]);
      expect(lists['todo'], ['b', 'a', 'c']);
      expect(slot, findsNothing);
      expect(find.text('a'), findsOneWidget);
    });

    testWidgets('moves it to another column, and into an empty one', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      expect(columns['doing']!.isTarget, isTrue);
      expect(columns['doing']!.count, 3);
      expect(columns['todo']!.count, 2);
      await gesture.moveBy(const Offset(210, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(lists, {
        'todo': ['b', 'c'],
        'doing': ['d', 'e'],
        'done': ['a'],
      });
      expect(columns.values.any((c) => c.isTarget), isFalse);
    });

    testWidgets('with touchDrags false a held finger leaves it, and a gesture '
        'of its own picks it up and takes it to another column', (
      tester,
    ) async {
      await tester.pumpWidget(board(touchDrags: false));
      final start = tester.getCenter(find.text('a'));
      final finger = await tester.startGesture(start);
      await tester.pump(const Duration(seconds: 1));
      expect(slot, findsNothing);
      await finger.moveBy(const Offset(4, 3));
      cards['a']!.pickUp!();
      await tester.pump(const Duration(milliseconds: 16));
      expect(slot, findsOneWidget);
      // It stands off its place by as much as the finger has gone on.
      expect(
        tester.getCenter(find.text('a').last),
        offsetMoreOrLessEquals(start + const Offset(4, 3), epsilon: .01),
      );
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(const Offset(21, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(columns['done']!.isTarget, isTrue);
      await finger.up();
      await tester.pumpAndSettle();
      expect(lists['done'], ['a']);
      expect(slot, findsNothing);
      // The mouse is as before, and nothing is left of the finger.
      final mouse = await drag(tester, 'b', const Offset(210, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(lists['doing'], contains('b'));
    });

    testWidgets('picked up so, it goes back as the system takes the finger', (
      tester,
    ) async {
      await tester.pumpWidget(board(touchDrags: false));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('a')),
      );
      cards['a']!.pickUp!();
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(21, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(columns['doing']!.isTarget, isTrue);
      await finger.cancel();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      expect(tester.getTopLeft(card('a')), const Offset(0, 20));
      // With no finger on it there is nothing to pick it up with.
      cards['a']!.pickUp!();
      await tester.pump();
      expect(slot, findsNothing);
    });

    testWidgets('where cards don’t move there is nothing to pick up', (
      tester,
    ) async {
      await tester.pumpWidget(board(moves_: false, touchDrags: false));
      expect(cards['a']!.pickUp, isNull);
    });

    testWidgets('a finger that the system takes away moves nothing', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        final finger = await drag(
          tester,
          'a',
          const Offset(210, 0),
          kind: kind,
        );
        expect(columns['doing']!.isTarget, isTrue);
        await finger.cancel();
        await tester.pumpAndSettle();
        expect(moves, isEmpty);
        expect(tester.getTopLeft(card('a')), const Offset(0, 20));
        expect(columns['doing']!.isTarget, isFalse);
      }
    });

    testWidgets('a screen reader finds a card that glides where it is drawn', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      void compare(String when) {
        for (final item in ['a', 'b', 'c']) {
          final node = tester.getSemantics(card(item));
          final heard = globalRect(node, tester.view.devicePixelRatio).top;
          final drawn = tester.getTopLeft(card(item)).dy;
          expect(heard, closeTo(drawn, .5), reason: '$item, $when');
        }
      }

      await tester.pumpWidget(board());
      compare('at first');
      // The app moves one, and then the keys do.
      lists['todo'] = ['c', 'a', 'b'];
      await tester.pumpWidget(board());
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        compare('frame $i');
      }
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(card('c')).dy, 20);
      compare('there');
      semantics.dispose();
    });

    testWidgets('the copy goes with the pointer and lands on its place', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(30, 55));
      final copy = find.descendant(
        of: find.byType(Transform),
        matching: find.text('a'),
      );
      expect(tester.getTopLeft(copy.last), const Offset(30, 20 + 55));
      await gesture.up();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final onTheWay = tester.getTopLeft(copy.last);
      expect(onTheWay.dx, inExclusiveRange(0, 30));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 70));
    });

    testWidgets('a card glides to its new place', (tester) async {
      await tester.pumpWidget(board());
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('a')),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(0, 49));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));
      // The box has its place, the drawing is on its way there.
      expect(tester.getTopLeft(card('b')).dy, inExclusiveRange(20, 70));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getTopLeft(card('b')).dy, 20);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('on a grid every card moves in whole steps', (tester) async {
      await tester.pumpWidget(board(step: const Size(20, 25)));
      final copy = find.descendant(
        of: find.byType(Transform),
        matching: find.text('a'),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('a')),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(33, 49));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      // On the grid that starts at the board's corner.
      final held = tester.getTopLeft(copy.last);
      expect(held.dx % 20, 0);
      expect(held.dy % 25, 0);
      expect((held - const Offset(33, 75)).distance, lessThan(20));
      // The one that makes room comes in steps from where it was.
      for (var i = 0; i < 6; i++) {
        final left = tester.getTopLeft(card('b')).dy - 20;
        expect(left % 25, 0);
        await tester.pump(const Duration(milliseconds: 30));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      // At rest it is where the list puts it, on the grid or not.
      expect(lists['todo'], ['b', 'a', 'c']);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 70));
    });

    testWidgets('a click that slips a little is a click', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(board(onActivate: opened.add));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('b')),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(3, 2));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(opened, ['b']);
      expect(moves, isEmpty);
    });

    testWidgets('a press alone picks nothing up, and what is in a card keeps '
        'its state in the hand', (tester) async {
      await tester.pumpWidget(board());
      final button = tester.state(card('b'));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('b')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await gesture.moveBy(const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(slot, findsNothing);
      await gesture.moveBy(const Offset(4, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(slot, findsOneWidget);
      expect(tester.state(card('b').first), same(button));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.state(card('b')), same(button));
      expect(moves, isEmpty);
    });

    testWidgets('a finger rests first; a quick one scrolls', (tester) async {
      lists['todo'] = [for (var i = 0; i < 30; i++) 'n$i'];
      await tester.pumpWidget(board());
      await tester.drag(find.text('n4'), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      expect(tester.getTopLeft(find.text('n4')).dy, lessThan(200));
      final gesture = await drag(
        tester,
        'n6',
        const Offset(210, 0),
        kind: PointerDeviceKind.touch,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves.single.to.column, 'doing');
    });

    testWidgets('Escape puts it back', (tester) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      await key(tester, LogicalKeyboardKey.escape);
      expect(slot, findsNothing);
      await gesture.moveBy(const Offset(50, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 20));
    });

    testWidgets('no place opens where a move is refused, and it goes back', (
      tester,
    ) async {
      await tester.pumpWidget(
        board(canMove: (move) => move.to.column != 'doing'),
      );
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      expect(slot, findsNothing);
      expect(columns['doing']!.isTarget, isFalse);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 20));
    });

    testWidgets('a move the app does not make goes back', (tester) async {
      await tester.pumpWidget(board(makes: false));
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves, hasLength(1));
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 20));
      expect(find.text('a'), findsOneWidget);
    });

    testWidgets('a card the app takes away while it is held is gone', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      lists['todo']!.remove('a');
      await tester.pumpWidget(board());
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
    });

    testWidgets('near the edge of a long column it moves on', (tester) async {
      lists['todo'] = [for (var i = 0; i < 40; i++) 'n$i'];
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'n0', const Offset(0, 370));
      final before = moves.length;
      await tester.pump(const Duration(milliseconds: 16));
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(before, 0);
      // Without scrolling the seventh place would be the last in reach.
      expect(moves.single.to.index, greaterThan(12));
    });

    testWidgets('held still it asks for no frames, and goes on as it moves', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(columns['doing']!.isTarget, isTrue);
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(columns['todo']!.isTarget, isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('with Reduce Motion it is there at once', (tester) async {
      await tester.pumpWidget(board(still: true));
      final gesture = await drag(tester, 'a', const Offset(0, 55));
      expect(tester.getTopLeft(card('b')).dy, 20);
      await gesture.up();
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(slot, findsNothing);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 70));
    });

    testWidgets('without onMove nothing is picked up', (tester) async {
      await tester.pumpWidget(board(moves_: false));
      final gesture = await drag(tester, 'a', const Offset(210, 0));
      expect(slot, findsNothing);
      await gesture.up();
      await focus(tester, 'a');
      await key(tester, LogicalKeyboardKey.space);
      expect(cards['a']!.isDragged, isFalse);
    });
  });

  group('the keyboard', () {
    testWidgets('has one stop, and the arrow keys go from card to card', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      String? focused() {
        for (final item in lists.values.expand((l) => l)) {
          if (tester.widget<RawButton>(card(item)).focusNode!.hasFocus) {
            return item;
          }
        }
        return null;
      }

      await key(tester, LogicalKeyboardKey.tab);
      expect(focused(), 'a');
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(), 'c');
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(), 'c');
      // The nearest card of a shorter column; past an empty one there is none.
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(focused(), 'e');
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(focused(), 'e');
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(focused(), 'b');
    });

    testWidgets('a card shows its focus in the column it was moved to', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      await key(tester, LogicalKeyboardKey.tab);
      expect(cards['a']!.states, contains(WidgetState.focused));
      for (final pressed in [
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.space,
      ]) {
        await key(tester, pressed);
        expect(cards['a']!.states, contains(WidgetState.focused));
      }
      expect(lists['doing'], contains('a'));
    });

    testWidgets('Tab goes through one column, then the next', (tester) async {
      final nodes = [
        for (final name in ['todo', 'done']) FocusNode(debugLabel: name),
      ];
      for (final node in nodes) {
        addTearDown(node.dispose);
      }
      await tester.pumpWidget(
        harness(
          SizedBox(
            height: 300,
            child: RawBoard<String>(
              columns: const [
                RawBoardColumn(id: 0, label: 'todo', items: ['a', 'b']),
                RawBoardColumn(id: 1, label: 'done', items: ['c']),
              ],
              labelOf: (item) => item,
              slotBuilder: (context) => const SizedBox(),
              columnBuilder: (context, column, cards) => Column(
                children: [
                  RawButton(
                    focusNode: nodes[column.index],
                    onPressed: () {},
                    semanticLabel: 'Add',
                    builder: (context, _, _) => const Text('+'),
                  ),
                  Expanded(child: cards),
                ],
              ),
              itemBuilder: (context, item, details) => Text(item),
            ),
          ),
        ),
      );
      final card = tester.widget<RawButton>(
        find.ancestor(of: find.text('a'), matching: find.byType(RawButton)),
      );
      for (final node in [nodes[0], card.focusNode!, nodes[1]]) {
        await key(tester, LogicalKeyboardKey.tab);
        expect(node.hasPrimaryFocus, isTrue);
      }
    });

    testWidgets('Tab goes to a card, then to what is in it, also where that '
        'stands before it; the keys there are its own', (tester) async {
      final checks = {
        for (final name in ['a', 'b', 'c']) name: FocusNode(debugLabel: name),
      };
      for (final node in checks.values) {
        addTearDown(node.dispose);
      }
      var pressed = 0;
      final moves = <RawBoardMove<String>>[];
      await tester.pumpWidget(
        harness(
          SizedBox(
            height: 300,
            child: RawBoard<String>(
              columns: const [
                RawBoardColumn(id: 0, label: 'todo', items: ['a', 'b']),
                RawBoardColumn(id: 1, label: 'done', items: ['c']),
              ],
              labelOf: (item) => item,
              onMove: moves.add,
              slotBuilder: (context) => const SizedBox(),
              columnBuilder: (context, column, cards) => cards,
              itemBuilder: (context, item, details) => Row(
                children: [
                  RawButton(
                    focusNode: checks[item],
                    onPressed: () => pressed++,
                    semanticLabel: 'Done',
                    builder: (context, _, _) =>
                        const SizedBox.square(dimension: 40),
                  ),
                  Text(item),
                ],
              ),
            ),
          ),
        ),
      );
      final b = tester
          .widget<RawButton>(
            find
                .ancestor(of: find.text('b'), matching: find.byType(RawButton))
                .first,
          )
          .focusNode!;
      b.requestFocus();
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowUp);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(b.hasPrimaryFocus, isTrue);
      await key(tester, LogicalKeyboardKey.tab);
      expect(checks['b']!.hasPrimaryFocus, isTrue);
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(pressed, 1);
      expect(moves, isEmpty);
      checks['b']!.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(b.hasPrimaryFocus, isTrue);
    });

    testWidgets('Space picks a card up, the arrow keys move it, Space puts it '
        'down', (tester) async {
      await tester.pumpWidget(board());
      await focus(tester, 'a');
      await key(tester, LogicalKeyboardKey.space);
      expect(cards['a']!.isDragged, isTrue);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 70));
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(columns['doing']!.count, 3);
      expect(tester.getTopLeft(find.text('a')).dy, 70);
      expect(moves, isEmpty, reason: 'still held');
      expect(
        tester.widget<RawButton>(card('a')).focusNode!.hasFocus,
        isTrue,
        reason: 'the focus goes with the card',
      );
      await key(tester, LogicalKeyboardKey.space);
      expect(lists['doing'], ['d', 'a', 'e']);
      expect(cards['a']!.isDragged, isFalse);
      expect(tester.widget<RawButton>(card('a')).focusNode!.hasFocus, isTrue);
    });

    testWidgets('Escape puts it back, leaving the field puts it down', (
      tester,
    ) async {
      await tester.pumpWidget(board());
      await focus(tester, 'a');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.escape);
      expect(moves, isEmpty);
      expect(tester.getTopLeft(find.text('a')), const Offset(0, 20));
      expect(tester.widget<RawButton>(card('a')).focusNode!.hasFocus, isTrue);
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowRight);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(lists['doing'], ['a', 'd', 'e']);
    });

    testWidgets('Enter opens a card where the app does that, else it picks it '
        'up', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(board(onActivate: opened.add));
      await focus(tester, 'b');
      await key(tester, LogicalKeyboardKey.enter);
      expect(opened, ['b']);
      expect(cards['b']!.isDragged, isFalse);
      await tester.pumpWidget(board());
      await key(tester, LogicalKeyboardKey.enter);
      expect(cards['b']!.isDragged, isTrue);
      await key(tester, LogicalKeyboardKey.enter);
      expect(cards['b']!.isDragged, isFalse);
    });

    testWidgets('left is on in a right-to-left page', (tester) async {
      await tester.pumpWidget(board(direction: TextDirection.rtl));
      expect(
        tester.getTopLeft(find.text('[todo]')).dx,
        greaterThan(tester.getTopLeft(find.text('[doing]')).dx),
      );
      await focus(tester, 'a');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      await key(tester, LogicalKeyboardKey.space);
      expect(lists['doing'], ['a', 'd', 'e']);
    });

    testWidgets('passes over a column that refuses the card', (tester) async {
      await tester.pumpWidget(
        board(canMove: (move) => move.to.column != 'doing'),
      );
      await focus(tester, 'a');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.space);
      expect(lists['done'], ['a']);
    });

    testWidgets('brings a card far down a long column into view', (
      tester,
    ) async {
      lists['doing'] = [for (var i = 0; i < 60; i++) 'n$i'];
      lists['todo'] = [for (var i = 0; i < 60; i++) 'm$i'];
      await tester.pumpWidget(board());
      await focus(tester, 'm0');
      for (var i = 0; i < 30; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('m30'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('n30'), findsOneWidget);
      expect(tester.widget<RawButton>(card('n30')).focusNode!.hasFocus, isTrue);
    });
  });

  testWidgets('only the cards near the view are built', (tester) async {
    lists['todo'] = [for (var i = 0; i < 1000; i++) 'n$i'];
    await tester.pumpWidget(board());
    expect(built.length, lessThan(30));
  });

  testWidgets('columns share a wide board; on a phone one takes most of it and '
      'the board stops at each', (tester) async {
    await tester.pumpWidget(board());
    double width() => tester
        .getSize(
          find
              .ancestor(of: find.text('[todo]'), matching: find.byType(Column))
              .first,
        )
        .width;
    expect(width(), closeTo((800 - 20) / 3, .1));
    await tester.pumpWidget(board(size: const Size(260, 400)));
    expect(width(), 200);
    await tester.pumpWidget(board(size: const Size(200, 400)));
    expect(width(), closeTo(170, .1));
    await tester.drag(find.text('[todo]'), const Offset(-130, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('[doing]')).dx, closeTo(15, 85));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scroll.position.pixels % 180, closeTo(0, .5));
    expect(scroll.position.pixels, greaterThan(0));
  });

  testWidgets('on a phone a card held at the edge moves the board on, and it '
      'stops at the column the card went to', (tester) async {
    await tester.pumpWidget(board(size: const Size(200, 400)));
    double left(String column) => tester.getCenter(find.text('[$column]')).dx;
    final start = left('todo');
    final gesture = await drag(
      tester,
      'a',
      const Offset(90, 0),
      kind: PointerDeviceKind.touch,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // More than half a column on, and still moving.
    final before = left('todo');
    expect(before, lessThan(start - 90));
    await tester.pump(const Duration(milliseconds: 32));
    expect(left('todo'), lessThan(before));
    expect(columns['doing']!.isTarget, isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(lists['doing'], contains('a'));
    expect(left('doing'), closeTo(start, 1));
  });

  testWidgets('what the app puts at the top of a column comes into view', (
    tester,
  ) async {
    lists['todo'] = [for (var i = 0; i < 20; i++) 'card $i'];
    var adding = false;
    late StateSetter update;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          height: 300,
          child: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return RawBoard<String>(
                columns: [
                  RawBoardColumn(
                    id: 'todo',
                    label: 'To do',
                    items: lists['todo']!,
                    top: adding ? const Text('New card') : null,
                  ),
                ],
                labelOf: (item) => item,
                columnBuilder: (context, column, cards) => cards,
                itemBuilder: (context, item, details) =>
                    SizedBox(height: 40, child: Text(item)),
              );
            },
          ),
        ),
      ),
    );
    await tester.drag(find.text('card 4'), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(find.text('card 0'), findsNothing);
    update(() => adding = true);
    await tester.pumpAndSettle();
    expect(find.text('New card').hitTestable(), findsOneWidget);
  });

  testWidgets('a board with no height says what to do', (tester) async {
    await tester.pumpWidget(
      harness(
        SingleChildScrollView(
          child: RawBoard<String>(
            columns: const [],
            labelOf: (item) => item,
            itemBuilder: (context, item, details) => Text(item),
            columnBuilder: (context, column, cards) => cards,
          ),
        ),
      ),
    );
    expect(
      tester.takeException(),
      isFlutterError.having((e) => '$e', 'message', contains('SizedBox')),
    );
  });

  testWidgets('a screen reader has the app’s own actions beside the moves', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final moves in [true, false]) {
      final done = <String>[];
      await tester.pumpWidget(
        board(
          moves_: moves,
          actionsOf: (item) => {
            const CustomSemanticsAction(label: 'Delete'): () => done.add(item),
          },
        ),
      );
      final node = tester.getSemantics(card('b'));
      final actions = {
        for (final id in node.getSemanticsData().customSemanticsActionIds!)
          CustomSemanticsAction.getAction(id)!.label: id,
      };
      expect(actions.keys, [
        if (moves) ...['Move to doing', 'Move to done'],
        'Delete',
      ]);
      semanticsOwner().performAction(
        node.id,
        SemanticsAction.customAction,
        actions['Delete'],
      );
      expect(done, ['b']);
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });

  testWidgets('a screen reader hears each step and has an action for each '
      'column', (tester) async {
    final semantics = tester.ensureSemantics();
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          final data = event['data']! as Map<Object?, Object?>;
          said.add(data['message']! as String);
        }
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      board(canMove: (move) => move.to.column != 'doing'),
    );
    await focus(tester, 'b');
    await key(tester, LogicalKeyboardKey.space);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.space);
    await key(tester, LogicalKeyboardKey.space);
    await key(tester, LogicalKeyboardKey.escape);
    expect(said, [
      'Picked up, b, todo, 2 of 3',
      'todo, 1 of 3',
      'Put down, todo, 1 of 3',
      'Picked up, b, todo, 1 of 3',
      'Put back',
    ]);
    said.clear();
    final node = tester.getSemantics(card('b'));
    expect(node.value, '1 of 3');
    expect(node.label, 'b');
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.tap),
      isFalse,
      reason: 'a press opens nothing here',
    );
    final actions = {
      for (final id in node.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label: id,
    };
    expect(actions.keys, ['Move to done']);
    semanticsOwner().performAction(
      node.id,
      SemanticsAction.customAction,
      actions['Move to done'],
    );
    await tester.pumpAndSettle();
    expect(lists['done'], ['b']);
    expect(said, ['b, done, 1 of 1']);
    semantics.dispose();
  });

  testWidgets('hidden while a card is held or lands, it leaves none over the '
      'app', (tester) async {
    for (final lands in [false, true]) {
      await tester.pumpWidget(board());
      final gesture = await drag(tester, 'a', const Offset(220, 30));
      if (lands) {
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 16));
      }
      // The one in hand is a copy over the app.
      final cards = find.text('a', skipOffstage: false);
      expect(cards, findsNWidgets(2));
      await tester.pumpWidget(board(shown: false));
      await tester.pumpAndSettle();
      expect(cards, findsOne, reason: 'lands: $lands');
      if (!lands) await gesture.up();
      await tester.pumpWidget(board());
      await tester.pumpAndSettle();
      expect(find.text('a'), findsOne);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
