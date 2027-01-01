// Dragging with MinimalTreeView, MinimalReorderableListView and MinimalBoard: an item
// of the tree to another place, and rows and cards into the tree.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import 'support/page_host.dart';

class _Page extends StatefulWidget {
  const _Page({this.isInArea = true, this.chosen = const {}, this.card});

  final bool isInArea;
  final Set<int> chosen;
  final String? card;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  // The app keeps its lists and changes them in place.
  final top = ['Home', 'Work', 'Bin'];
  final under = {
    'Work': ['Plans'],
  };
  final tasks = [1, 2, 3, 4];
  final filed = <String, List<Object>>{};
  final moves = <RawTreeMove<String>>[];
  int reorders = 0;

  @override
  Widget build(BuildContext context) {
    final page = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 260,
          child: MinimalTreeView<String>(
            roots: top,
            childrenOf: (node) => under[node] ?? const [],
            labelOf: (node) => node,
            canMove: (move) => move.parent != 'Bin',
            onMove: (move) => setState(() {
              moves.add(move);
              List<String> of(String? parent) =>
                  parent == null ? top : under.putIfAbsent(parent, () => []);
              of(move.fromParent).removeAt(move.fromIndex);
              of(move.parent).insert(move.index, move.node);
            }),
            onWillAccept: (node, drag) => node != 'Home',
            onAccept: !widget.isInArea
                ? null
                : (node, drag) => setState(() {
                    filed[node] = drag.items;
                    tasks.removeWhere(drag.items.contains);
                  }),
          ),
        ),
        Expanded(
          child: MinimalReorderableListView<int>(
            items: tasks,
            labelOf: (task) => 'Task $task',
            dragWithMouse: true,
            feedbackBuilder: switch (widget.card) {
              final card? => (context, drag) => Text(card),
              null => null,
            },
            onReorder: (from, to) => setState(() {
              reorders++;
              tasks.insert(to, tasks.removeAt(from));
            }),
            itemBuilder: (context, task) => Text('Row $task'),
          ),
        ),
      ],
    );
    return widget.isInArea
        ? RawDragArea(selected: widget.chosen, child: page)
        : page;
  }
}

// A board beside a tree.
class _Cards extends StatefulWidget {
  const _Cards({this.chosen = const {}, this.card});

  final Set<String> chosen;
  final String? card;

  @override
  State<_Cards> createState() => _CardsState();
}

class _CardsState extends State<_Cards> {
  final columns = {
    'Open': ['Map', 'Signs', 'Prints'],
    'Done': ['Route'],
  };
  final filed = <String, List<Object>>{};

  @override
  Widget build(BuildContext context) => RawDragArea(
    selected: widget.chosen,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 200,
          child: MinimalTreeView<String>(
            roots: const ['Home', 'Bin'],
            childrenOf: (node) => const [],
            labelOf: (node) => node,
            onAccept: (node, drag) => setState(() {
              filed[node] = drag.items;
              for (final cards in columns.values) {
                cards.removeWhere(drag.items.contains);
              }
            }),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 400,
            child: MinimalBoard<String>(
              columns: [
                for (final MapEntry(:key, :value) in columns.entries)
                  RawBoardColumn(id: key, label: key, items: value),
              ],
              labelOf: (card) => 'Card $card',
              itemBuilder: (context, card) => Text(card),
              feedbackBuilder: switch (widget.card) {
                final card? => (context, drag) => Text(card),
                null => null,
              },
              onMove: (move) => setState(() {
                columns[move.from.column]!.remove(move.item);
                columns[move.to.column]!.insert(move.to.index, move.item);
              }),
            ),
          ),
        ),
      ],
    ),
  );
}

Future<_CardsState> _openCards(WidgetTester tester, _Cards page) async {
  await tester.pumpWidget(pageApp(page, width: 900));
  return tester.state(find.byType(_Cards));
}

Future<_PageState> _open(WidgetTester tester, _Page page) async {
  await tester.pumpWidget(pageApp(page, width: 700));
  return tester.state(find.byType(_Page));
}

Future<TestGesture> _take(WidgetTester tester, String text) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.text(text)),
    kind: PointerDeviceKind.mouse,
  );
  await pointer.moveBy(const Offset(-10, 0));
  await tester.pump();
  return pointer;
}

Future<void> _to(WidgetTester tester, TestGesture pointer, Offset at) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

// What the row with [text] is filled with.
Color? _fill(WidgetTester tester, String text) {
  final row = tester.widget<Container>(
    find.ancestor(of: find.text(text), matching: find.byType(Container)).first,
  );
  return switch (row.decoration) {
    RawBoxDecoration(:final color) => color,
    ShapeDecoration(:final color) => color,
    _ => null,
  };
}

void main() {
  final lit = MinimalThemeData.standard(Brightness.light).primarySubtle;

  testWidgets('a row goes into a folder, which is lit', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Row 2');
    expect(find.text('Task 2'), findsOneWidget);
    final words = tester.getRect(find.text('Bin'));
    await _to(tester, pointer, words.center);
    expect(_fill(tester, 'Bin'), lit);
    expect(tester.getRect(find.text('Bin')), words);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.filed, {
      'Bin': [2],
    });
    expect(page.tasks, [1, 3, 4]);
    expect(find.text('Task 2'), findsNothing);
    expect(_fill(tester, 'Bin'), isNull);
    expect(page.moves, isEmpty);
  });

  testWidgets('the selected rows go together, with their number', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(chosen: {1, 3, 4}));
    final pointer = await _take(tester, 'Row 3');
    expect(
      find.descendant(of: find.byType(MinimalBadge), matching: find.text('3')),
      findsOneWidget,
    );
    await _to(tester, pointer, tester.getCenter(find.text('Work')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.filed['Work'], [1, 3, 4]);
    expect(page.tasks, [2]);
  });

  testWidgets('a folder that takes nothing is not lit, and the row goes back', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Row 2');
    await _to(tester, pointer, tester.getCenter(find.text('Home')));
    expect(_fill(tester, 'Home'), isNull);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.filed, isEmpty);
    expect(page.tasks, [1, 2, 3, 4]);
  });

  testWidgets('a closed folder opens as a row rests on it', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Row 2');
    await _to(tester, pointer, tester.getCenter(find.text('Work')));
    expect(find.text('Plans'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await _to(tester, pointer, tester.getCenter(find.text('Plans')));
    expect(_fill(tester, 'Plans'), lit);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.filed['Plans'], [2]);
  });

  for (final isInArea in [true, false]) {
    testWidgets('a folder goes into another, in an area: $isInArea', (
      tester,
    ) async {
      final page = await _open(tester, _Page(isInArea: isInArea));
      final pointer = await _take(tester, 'Home');
      // The card, and the row that it left.
      expect(find.text('Home'), findsNWidgets(2));
      await _to(tester, pointer, tester.getCenter(find.text('Work')));
      expect(_fill(tester, 'Work'), lit);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.top, ['Work', 'Bin']);
      expect(page.under['Work'], contains('Home'));
      expect(page.filed, isEmpty);
      // The tree has read the lists again.
      expect(tester.getTopLeft(find.text('Work')).dy, lessThan(20));
    });
  }

  testWidgets('a folder goes between two others, where a line stands', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Home');
    final work = tester.getRect(
      find
          .ancestor(of: find.text('Work'), matching: find.byType(Container))
          .first,
    );
    await _to(tester, pointer, work.bottomCenter - const Offset(0, 2));
    expect(_fill(tester, 'Work'), isNull);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.top, ['Work', 'Home', 'Bin']);
  });

  testWidgets('a folder that may not go there stays', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Home');
    await _to(tester, pointer, tester.getCenter(find.text('Bin')));
    expect(_fill(tester, 'Bin'), isNull);
    await pointer.moveTo(const Offset(600, 500));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.moves, isEmpty);
  });

  testWidgets('a row goes into a folder with the keyboard', (tester) async {
    final page = await _open(tester, const _Page());
    for (final key in [
      // The tree, then the grip of the first row.
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.space,
      // Home doesn't take it.
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.enter,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(page.filed['Work'], [1]);
  });

  testWidgets('in a list on its own the row itself goes along', (tester) async {
    final page = await _open(tester, const _Page(isInArea: false));
    final pointer = await _take(tester, 'Row 1');
    expect(find.text('Task 1'), findsNothing);
    await _to(tester, pointer, tester.getCenter(find.text('Row 3')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.reorders, 1);
    expect(page.tasks, isNot([1, 2, 3, 4]));
  });

  testWidgets('a card of its own goes along', (tester) async {
    await _open(tester, const _Page(card: 'My card'));
    final pointer = await _take(tester, 'Row 1');
    expect(find.text('My card'), findsOneWidget);
    expect(find.text('Task 1'), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  group('a board', () {
    testWidgets('gives a card to a folder, and the card itself goes along', (
      tester,
    ) async {
      final page = await _openCards(tester, const _Cards());
      final pointer = await _take(tester, 'Signs');
      await _to(tester, pointer, tester.getCenter(find.text('Bin')));
      expect(find.text('Card Signs'), findsNothing);
      expect(_fill(tester, 'Bin'), lit);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.filed, {
        'Bin': ['Signs'],
      });
      expect(page.columns['Open'], ['Map', 'Prints']);
    });

    testWidgets('gives the selected cards together, with their number', (
      tester,
    ) async {
      final page = await _openCards(
        tester,
        const _Cards(chosen: {'Map', 'Route'}),
      );
      final pointer = await _take(tester, 'Map');
      await _to(tester, pointer, tester.getCenter(find.text('Bin')));
      expect(find.text('Card Map'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MinimalBadge),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.filed['Bin'], unorderedEquals(['Map', 'Route']));
      expect(find.text('Card Map'), findsNothing);
    });

    testWidgets('shows what the app builds', (tester) async {
      await _openCards(tester, const _Cards(card: 'My card'));
      final pointer = await _take(tester, 'Map');
      await _to(tester, pointer, tester.getCenter(find.text('Bin')));
      expect(find.text('My card'), findsOneWidget);
      await pointer.up();
      await tester.pumpAndSettle();
    });
  });
}
