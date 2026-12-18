// A popover taller than the room beside its key: its card takes the room
// there is and scrolls what it holds, caret or none.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverSide;

import 'support/host.dart';

void main() {
  for (final side in const [RawPopoverSide.below, RawPopoverSide.end]) {
    testWidgets('a popover ${side.name} its key, taller than its room, '
        'scrolls in its card', (tester) async {
      await pumpCarbon(
        tester,
        CarbonPopover(
          side: side,
          builder: (context, toggle, open) =>
              CarbonButton(onPressed: toggle, child: const Text('Streak')),
          content: (context, close) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (var i = 1; i <= 40; i++) Text('Day $i')],
          ),
        ),
        height: 500,
      );
      await tester.tap(find.byType(CarbonButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'nothing overflows');
      // The nearest scroll round the words: the card's, not the page's.
      final scroll = find
          .ancestor(of: find.text('Day 1'), matching: find.byType(Scrollable))
          .first;
      expect(
        tester.getRect(scroll).height,
        lessThan(
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text('Day 1'),
                      matching: find.byType(Column),
                    )
                    .first,
              )
              .height,
        ),
        reason: 'the card scrolls',
      );
      expect(tester.getRect(scroll).bottom, lessThanOrEqualTo(500));
      await tester.scrollUntilVisible(
        find.text('Day 40'),
        100,
        scrollable: scroll,
      );
      expect(find.text('Day 40').hitTestable(), findsOneWidget);
    });
  }
}
