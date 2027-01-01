// What picks up a thing and carries it (internal/dragging.dart), as a board uses
// it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  Widget page(Widget child) {
    final entry = OverlayEntry(builder: (context) => child);
    addTearDown(
      () => entry
        ..remove()
        ..dispose(),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: Overlay(initialEntries: [entry]),
      ),
    );
  }

  Widget board(ValueChanged<RawBoardMove<String>> onMove) => RawBoard<String>(
    columns: const [
      RawBoardColumn(id: 'todo', label: 'To do', items: ['Paper', 'Ink']),
      RawBoardColumn(id: 'done', label: 'Done', items: []),
    ],
    labelOf: (item) => item,
    itemBuilder: (context, item, details) => SizedBox(
      height: 40,
      child: Text(details.isDragged ? '$item held' : item),
    ),
    columnBuilder: (context, column, cards) => cards,
    onMove: onMove,
  );

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a board that goes away under a held card throws nothing '
        '(${kind.name})', (tester) async {
      final moves = <RawBoardMove<String>>[];
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        page(
          ValueListenableBuilder(
            valueListenable: shown,
            builder: (context, isShown, _) =>
                isShown ? board(moves.add) : const SizedBox.expand(),
          ),
        ),
      );
      final pointer = await tester.startGesture(
        tester.getCenter(find.text('Paper')),
        kind: kind,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await pointer.moveBy(const Offset(20, 20));
      await tester.pump();
      await pointer.moveBy(const Offset(300, 0));
      await tester.pump();
      // Under the pointer, and unseen in its column.
      expect(find.text('Paper held'), findsNWidgets(2));
      shown.value = false;
      await tester.pump();
      expect(find.text('Paper held'), findsNothing);
      await pointer.moveBy(const Offset(20, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Escape puts a held card back, and nothing else hears it', (
    tester,
  ) async {
    final heard = <KeyEvent>[], moves = <RawBoardMove<String>>[];
    await tester.pumpWidget(
      page(
        Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            heard.add(event);
            return KeyEventResult.ignored;
          },
          child: board(moves.add),
        ),
      ),
    );
    await tester.pump();
    final pointer = await tester.startGesture(
      tester.getCenter(find.text('Paper')),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(400, 0));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(moves, isEmpty);
    expect(heard, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, hasLength(2));
  });

  testWidgets('a card flicked in one move and let go of before a frame', (
    tester,
  ) async {
    final moves = <RawBoardMove<String>>[];
    await tester.pumpWidget(page(board(moves.add)));
    final from = tester.getCenter(find.text('Paper'));
    final pointer = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveTo(from + const Offset(400, 0));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(moves.single.item, 'Paper');
    expect(moves.single.to.column, 'done');
  });
}
