// The sender's name over a run and the time under it stand on one edge,
// the bubble's: the name set in to the text and the time on the edge read
// as two margins.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('name and time share the bubble edge (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          theme: LacquerThemeData.light(),
          brightness: Brightness.light,
          home: Directionality(
            textDirection: direction,
            child: LacquerScreen(
              body: LacquerMessageBubble(
                text: 'It starts at the courtyard door.',
                sender: 'Sam Okafor',
                time: DateTime(2026, 11, 20, 15, 22),
                position: RawChatRunPosition.single,
                alwaysUse24HourFormat: true,
              ),
            ),
          ),
        ),
      );
      final bubble = tester.getRect(
        find
            .ancestor(
              of: find.text('It starts at the courtyard door.'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final name = tester.getRect(find.text('Sam Okafor'));
      final time = tester.getRect(find.text('15:22'));
      if (direction == TextDirection.ltr) {
        expect(name.left, bubble.left);
        expect(time.left, bubble.left);
      } else {
        expect(name.right, bubble.right);
        expect(time.right, bubble.right);
      }
    });
  }
}
