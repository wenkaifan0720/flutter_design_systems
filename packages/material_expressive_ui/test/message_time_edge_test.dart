// A message's time stands on its bubble's edge: under the bubble's start for
// one received, its end for one sent. Set 4 pt in, it lined up with neither
// the bubble nor the sender's name over it.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/plain_page.dart';
import 'palette_fixtures.dart';

final ExpressiveThemeData bloom = testTheme('bloom', Brightness.light);

Widget host(
  WidgetBuilder builder, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) =>
      ExpressiveHost(theme: bloom, brightness: Brightness.light, child: app!),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: direction,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 300, child: builder(context)),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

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
  for (final direction in TextDirection.values) {
    testWidgets('a time on its bubble\'s edge, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          (context) => const Column(
            children: [
              ExpressiveMessageBubble(
                text: Text('On my way'),
                side: ExpressiveMessageSide.incoming,
                author: Text('Ana'),
                timestamp: Text('9:41'),
              ),
              ExpressiveMessageBubble(
                text: Text('See you there'),
                side: ExpressiveMessageSide.outgoing,
                timestamp: Text('9:41'),
              ),
            ],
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
