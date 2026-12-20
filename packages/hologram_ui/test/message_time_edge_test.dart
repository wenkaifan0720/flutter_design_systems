// A message's time stands on its bubble's edge: under the bubble's start for
// one received, its end for one sent. Set 4 pt in, it lined up with neither
// the bubble nor the sender's name over it.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

// The bubble round [words]: the child of the column it shares with [time].
Rect _bubble(WidgetTester tester, String words, Finder time) {
  final over = <Element>{};
  time.evaluate().single.visitAncestorElements((e) {
    over.add(e);
    return true;
  });
  Element? child;
  find.text(words).evaluate().single.visitAncestorElements((e) {
    if (e.widget is Column && over.contains(e)) return false;
    child = e;
    return true;
  });
  return tester.getRect(find.byElementPredicate((e) => identical(e, child)));
}

void main() {
  final at = DateTime(2026, 12, 10, 9, 41);
  for (final direction in TextDirection.values) {
    testWidgets('a time on its bubble\'s edge, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 440,
            child: Column(
              children: [
                HologramChatBubble(
                  side: HologramChatSide.incoming,
                  text: 'On my way',
                  sender: 'Ana',
                  time: at,
                ),
                HologramChatBubble(
                  side: HologramChatSide.outgoing,
                  text: 'See you there',
                  time: at,
                ),
              ],
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final times = find.textContaining('9:41');
      expect(times, findsNWidgets(2));
      final ltr = direction == TextDirection.ltr;
      final got = tester.getRect(times.at(0));
      final received = _bubble(tester, 'On my way', times.at(0));
      expect(
        ltr ? got.left : got.right,
        moreOrLessEquals(ltr ? received.left : received.right, epsilon: .5),
        reason: 'received: time $got, bubble $received',
      );
      final sentAt = tester.getRect(times.at(1));
      final sent = _bubble(tester, 'See you there', times.at(1));
      expect(
        ltr ? sentAt.right : sentAt.left,
        moreOrLessEquals(ltr ? sent.right : sent.left, epsilon: .5),
        reason: 'sent: time $sentAt, bubble $sent',
      );
    });
  }
}
