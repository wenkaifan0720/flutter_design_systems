// A swipe row in a loose box (a page's, a preview's) stands at its row's
// height, and a swipe uncovers an action as tall as the row: the row filled
// all the room it was given, so a swipe slid in a page-tall action.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<void> _show(
  WidgetTester tester,
  Widget part,
  TextDirection direction,
) async {
  tester.view
    ..physicalSize = const Size(900, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      home: Directionality(
        textDirection: direction,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: part,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a swipe row in a loose box stands at its row\'s height '
        '(${direction.name})', (tester) async {
      await _show(
        tester,
        LedgerRow(
          title: const Text('Route note'),
          subtitle: const Text('Unread'),
          onTap: () {},
        ),
        direction,
      );
      final tile = tester.getSize(find.byType(LedgerRow));
      expect(tile.height, lessThan(120));
      await _show(
        tester,
        LedgerSwipeActions(
          trailing: [LedgerSwipeAction('Archive', onPressed: () {})],
          child: LedgerRow(
            title: const Text('Route note'),
            subtitle: const Text('Unread'),
            onTap: () {},
          ),
        ),
        direction,
      );
      expect(
        tester.getSize(find.byType(LedgerSwipeActions)).height,
        tile.height,
      );
      // Swiped from its end, the action it uncovers is as tall as the row.
      await tester.drag(
        find.byType(LedgerRow),
        Offset(direction == TextDirection.ltr ? -200 : 200, 0),
      );
      await tester.pumpAndSettle();
      final row = tester.getRect(find.byType(LedgerSwipeActions));
      expect(row.height, tile.height);
      final action = tester.getRect(find.text('ARCHIVE'));
      expect(row.contains(action.center), isTrue, reason: '$action in $row');
    });
  }
}
