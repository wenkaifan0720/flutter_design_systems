// A finger that rests on a tooltip in something it can drag: it is taken, and the
// tooltip is for a mouse and the keyboard.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _tipped(String name, {Widget? child}) => RawTooltip(
  semanticsTooltip: 'About $name',
  tooltipBuilder: (context, animation) => Text('about $name'),
  child: child ?? SizedBox(width: 120, height: 40, child: Text(name)),
);

Widget _list({
  required ValueChanged<(int, int)> onReorder,
  bool hasHandle = false,
}) => RawReorderableList<String>(
  items: const ['one', 'two', 'three'],
  labelOf: (item) => item,
  longPressToDrag: !hasHandle,
  onReorder: (from, to) => onReorder((from, to)),
  itemBuilder: (context, item, reorder) => hasHandle
      ? Row(
          children: [
            reorder.handle(_tipped(item)),
            SizedBox(width: 100, height: 40, child: Text('$item row')),
          ],
        )
      : _tipped(item),
);

void main() {
  // What is dragged by 'one', and what says that it was.
  final things = <String, Widget Function(List<Object> said)>{
    'a RawDraggable': (said) => RawDragArea(
      child: Column(
        children: [
          RawDraggable<String>(
            data: 'one',
            label: 'one',
            builder: (context, states) => _tipped('one'),
          ),
          const SizedBox(height: 20),
          RawDragTarget<String>(
            label: 'Bin',
            onAccept: (drag) => said.add(drag.taken),
            builder: (context, drag) => const SizedBox(width: 120, height: 200),
          ),
        ],
      ),
    ),
    'a tab of a RawTabStrip': (said) => RawTabStrip<String>(
      tabs: const ['one', 'two', 'three'],
      selected: 'two',
      labelOf: (tab) => tab,
      onChanged: (_) {},
      onReorder: (from, to) => said.add((from, to)),
      tabBuilder: (context, tab, details) =>
          details.isFeedback ? const SizedBox() : _tipped(tab),
    ),
    'an item of a RawReorderableList': (said) => _list(onReorder: said.add),
    'the handle of a RawReorderableList': (said) =>
        _list(onReorder: said.add, hasHandle: true),
    'a node of a RawTree': (said) => RawTree<String>(
      controller: _nodes(),
      labelOf: (node) => node,
      onMove: (move) => said.add(move),
      lineBuilder: (context, depth) => const SizedBox(height: 2),
      rowBuilder: (context, item) => _tipped(item.row.node),
    ),
    'a card of a RawBoard': (said) => SizedBox(
      height: 400,
      child: RawBoard<String>(
        columns: const [
          RawBoardColumn(id: 'a', label: 'A', items: ['one', 'two', 'three']),
        ],
        labelOf: (item) => item,
        itemBuilder: (context, item, details) => _tipped(item),
        columnBuilder: (context, column, cards) => cards,
        onMove: said.add,
      ),
    ),
  };
  for (final MapEntry(key: name, value: build) in things.entries) {
    testWidgets('$name is taken by a finger that rests on a tooltip', (
      tester,
    ) async {
      final said = <Object>[];
      await tester.pumpWidget(harness(build(said)));
      await tester.pump();
      final finger = await tester.startGesture(
        tester.getCenter(find.text('one')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('about one'), findsNothing);
      final isRow = name.contains('TabStrip');
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(isRow ? const Offset(40, 0) : const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(said, hasLength(1));
      expect(find.text('about one'), findsNothing);

      // A mouse opens it.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(790, 590));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('one')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('about one'), findsOneWidget);
    });
  }

  testWidgets('a finger opens one where nothing is dragged', (tester) async {
    await tester.pumpWidget(
      harness(
        RawTabStrip<String>(
          tabs: const ['one', 'two'],
          selected: 'two',
          labelOf: (tab) => tab,
          onChanged: (_) {},
          tabBuilder: (context, tab, details) => _tipped(tab),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('one')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('about one'), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('beside the tooltip a hold is as it was', (tester) async {
    var menus = 0;
    await tester.pumpWidget(
      harness(
        RawDragArea(
          child: RawDraggable<String>(
            data: 'one',
            label: 'one',
            builder: (context, states) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _tipped('one'),
                GestureDetector(
                  onLongPress: () => menus++,
                  child: const SizedBox(
                    width: 120,
                    height: 40,
                    child: Text('menu'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.longPress(find.text('menu'));
    await tester.pumpAndSettle();
    expect(menus, 1);
  });
}

RawTreeController<String> _nodes() {
  final nodes = RawTreeController<String>(
    roots: const ['one', 'two', 'three', 'four'],
    childrenOf: (_) => const [],
  );
  addTearDown(nodes.dispose);
  return nodes;
}
