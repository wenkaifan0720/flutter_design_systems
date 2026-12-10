// A swipe row in a loose box (a page's, a preview's) stands at its row's
// height, and a swipe uncovers an action as tall as the row: the row filled
// all the room it was given, so a swipe slid in a page-tall action.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/plain_page.dart';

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
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: lacquerPages,
      home: LacquerTheme(
        data: LacquerThemeData.light(),
        child: Directionality(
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
        const LacquerListTile(
          title: Text('Route note'),
          subtitle: Text('Unread'),
        ),
        direction,
      );
      final tile = tester.getSize(find.byType(LacquerListTile));
      expect(tile.height, lessThan(120));
      await _show(
        tester,
        LacquerSwipeRow(
          endActions: [
            LacquerSwipeAction(label: const Text('Archive'), onPressed: () {}),
          ],
          child: const LacquerListTile(
            title: Text('Route note'),
            subtitle: Text('Unread'),
          ),
        ),
        direction,
      );
      expect(tester.getSize(find.byType(LacquerSwipeRow)).height, tile.height);
      // Swiped from its end, the action it uncovers is as tall as the row.
      await tester.drag(
        find.byType(LacquerListTile),
        Offset(direction == TextDirection.ltr ? -200 : 200, 0),
      );
      await tester.pumpAndSettle();
      final row = tester.getRect(find.byType(LacquerSwipeRow));
      expect(row.height, tile.height);
      final action = tester.getRect(find.text('Archive'));
      expect(row.contains(action.center), isTrue, reason: '$action in $row');
    });
  }
}
