// A chat bubble's sender name and its time stand on one edge, the bubble
// text's: set 6 in, they lined up with neither the bubble nor its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('name and time on the text\'s edge (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Directionality(
            textDirection: direction,
            child: SizedBox(
              width: 360,
              child: PolariscopeChatBubble(
                side: PolariscopeChatSide.incoming,
                text: 'It starts at the courtyard door.',
                sender: 'Sam Okafor',
                time: DateTime(2026, 11, 20, 15, 22),
                alwaysUse24HourFormat: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final name = tester.getRect(find.text('Sam Okafor'));
      final time = tester.getRect(find.text('15:22'));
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
