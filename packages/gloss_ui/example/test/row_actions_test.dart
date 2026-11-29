// The example's book rows give their actions to every hand: from the rail's
// width up each row's "…" menu holds Delete for a pointer and the keys (beside
// the open book, that book's top bar holds it), a
// swipe is touch's shortcut, the arrow toward the row's start shows the same
// from the keys, and each asks first.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:gloss_ui_example/main.dart';

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(GlossSwipeRow));

Future<void> _open(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ShelfApp());
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester, String title) async {
  expect(find.text('Delete "$title"?'), findsOneWidget, reason: 'it asks');
  await tester.tap(
    find.descendant(
      of: find.byType(GlossDialog),
      matching: find.text('Delete'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text(title), findsNothing, reason: 'the book is gone');
  expect(find.text('Deleted "$title"'), findsOneWidget, reason: 'a toast');
}

void main() {
  Finder more(String title) =>
      find.descendant(of: _row(title), matching: find.byType(GlossIconButton));

  testWidgets('desk: the open book\'s "…" menu deletes it, after asking', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900));
    expect(
      more('Middlemarch'),
      findsNothing,
      reason: 'the row keeps to its tag',
    );
    // A row opens its book beside the list.
    await tester.tap(find.text('Middlemarch'));
    await tester.pumpAndSettle();
    final menu = find.byWidgetPredicate(
      (w) => w is GlossIconButton && w.tooltip == 'More',
    );
    expect(menu, findsOneWidget, reason: 'the open book shows its menu key');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(menu));
    addTearDown(mouse.removePointer);
    await mouse.down(tester.getCenter(menu));
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await _confirm(tester, 'Middlemarch');
  });

  for (final (name, size) in [('tablet', const Size(700, 900))]) {
    testWidgets('$name: a row\'s "…" menu deletes, after asking', (
      tester,
    ) async {
      await _open(tester, size);
      final more = find.descendant(
        of: _row('Middlemarch'),
        matching: find.byType(GlossIconButton),
      );
      expect(more, findsOneWidget, reason: 'each row shows its menu key');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(more));
      addTearDown(mouse.removePointer);
      await mouse.down(tester.getCenter(more));
      await mouse.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      await _confirm(tester, 'Middlemarch');
    });
  }

  testWidgets('on a phone the row keeps to its tag; a swipe shows Delete, '
      'which asks first', (tester) async {
    await _open(tester, const Size(390, 844));
    expect(more('Pachinko'), findsNothing, reason: 'no menu key on a phone');
    await tester.drag(find.text('Pachinko'), const Offset(-160, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: _row('Pachinko'), matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();
    await _confirm(tester, 'Pachinko');
  });

  testWidgets('from the keys: the arrow toward the start shows Delete', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900));
    // Tab to the first row, then the arrow toward its start.
    for (var i = 0; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus?.context;
      if (focus != null &&
          find
              .ancestor(
                of: find.byElementPredicate((e) => e == focus),
                matching: _row('Stoner'),
              )
              .evaluate()
              .isNotEmpty) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await _confirm(tester, 'Stoner');
  });
}
