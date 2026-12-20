// A chat bubble's sender name and its time stand on one edge, the bubble's: the name stood 12
// in, the time on the edge.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/plain_page.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('name and time on one edge (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: keycapPages,
          home: KeycapTheme(
            data: KeycapThemeData.of(Brightness.light),
            child: Center(
              child: Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 360,
                  child: KeycapMessageBubble(
                    text: 'It starts at the courtyard door.',
                    sender: 'Sam Okafor',
                    time: DateTime(2026, 11, 20, 15, 22),
                    alwaysUse24HourFormat: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final name = tester.getRect(find.text('Sam Okafor'));
      final time = tester.getRect(find.textContaining('22').first);
      if (direction == TextDirection.ltr) {
        expect(name.left, closeTo(time.left, 0.5));
      } else {
        expect(name.right, closeTo(time.right, 0.5));
      }
    });
  }
}
