// A chat bubble's sender name and its time stand on one edge, the bubble
// text's: set 12 in, they stood
// 4 short of its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('name and time on one edge (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        GlossApp(
          theme: GlossThemeData.jade(Brightness.light),
          home: Center(
            child: Directionality(
              textDirection: direction,
              child: SizedBox(
                width: 360,
                child: GlossMessageBubble(
                  side: RawChatSide.incoming,
                  text: 'It starts at the courtyard door.',
                  sender: 'Sam Okafor',
                  time: DateTime(2026, 11, 20, 15, 22),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final name = tester.getRect(find.text('Sam Okafor'));
      final time = tester.getRect(find.textContaining('22').first);
      final words = tester.getRect(
        find.textContaining('courtyard door', findRichText: true).first,
      );
      if (direction == TextDirection.ltr) {
        expect(name.left, closeTo(words.left, 0.5));
        expect(time.left, closeTo(words.left, 0.5));
      } else {
        expect(name.right, closeTo(words.right, 0.5));
        expect(time.right, closeTo(words.right, 0.5));
      }
    });
  }
}
