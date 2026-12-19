// On a card, a summary list's hairlines run from the words' start to the
// card's end edge, as a list group's do, so two cards on a page rule alike.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a summary card rules to its end edge, ${direction.name}', (
      tester,
    ) async {
      // A phone: an app's summary list stands its own card.
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CivicApp(
          home: Directionality(
            textDirection: direction,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topCenter,
                child: CivicSummaryList(
                  rows: [
                    CivicSummaryRow(label: 'Created by', value: Text('Noor')),
                    CivicSummaryRow(label: 'Created', value: Text('Nov 17')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final list = find.byType(CivicSummaryList);
      final card = tester.getRect(list);
      final ruled = find.descendant(
        of: list,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null,
        ),
      );
      // Two rows: the last stands on the card's edge, with no rule.
      expect(ruled, findsOneWidget);
      final rule = tester.getRect(ruled);
      final words = tester.getRect(find.text('Noor'));
      if (direction == TextDirection.ltr) {
        expect(rule.left - card.left, 16);
        expect(rule.right, card.right);
        expect(words.left - card.left, greaterThanOrEqualTo(16));
      } else {
        expect(card.right - rule.right, 16);
        expect(rule.left, card.left);
        expect(card.right - words.right, greaterThanOrEqualTo(16));
      }
    });
  }
}
