// A message's name and its time stand on the bubble's line, where its fill
// starts and ends, not half a cell past it at the box's edge.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _bubble({
  required bool outgoing,
  TextDirection dir = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: dir,
    child: TermTheme(
      data: TermThemeData.light(),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 360,
          child: TermMessageBubble(
            text: 'the map goes out tomorrow',
            outgoing: outgoing,
            sender: 'Noor Haddad',
            time: DateTime(2026, 11, 17, 15, 41),
            status: outgoing ? RawChatStatus.read : null,
            alwaysUse24HourFormat: true,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFaces);

  for (final dir in TextDirection.values) {
    testWidgets('a sent message\'s read mark ends on its fill (${dir.name})', (
      tester,
    ) async {
      await tester.pumpWidget(_bubble(outgoing: true, dir: dir));
      final context = tester.element(find.byType(TermPane));
      final theme = TermTheme.of(context);
      final half = TermGrid.of(context, theme.grid).cellWidth / 2;
      final pane = tester.getRect(find.byType(TermPane));
      final mark = tester.getRect(find.text(theme.glyphs.check));
      if (dir == TextDirection.ltr) {
        expect(mark.right, closeTo(pane.right - half, 0.5));
      } else {
        expect(mark.left, closeTo(pane.left + half, 0.5));
      }
    });

    testWidgets('a received message\'s name starts on its fill (${dir.name})', (
      tester,
    ) async {
      await tester.pumpWidget(_bubble(outgoing: false, dir: dir));
      final context = tester.element(find.byType(TermPane));
      final theme = TermTheme.of(context);
      final half = TermGrid.of(context, theme.grid).cellWidth / 2;
      final pane = tester.getRect(find.byType(TermPane));
      final name = tester.getRect(find.text('Noor Haddad'));
      if (dir == TextDirection.ltr) {
        expect(name.left, closeTo(pane.left + half, 0.5));
      } else {
        expect(name.right, closeTo(pane.right - half, 0.5));
      }
    });
  }
}
