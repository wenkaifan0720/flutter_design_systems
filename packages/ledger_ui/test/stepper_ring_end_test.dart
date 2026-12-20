// A field stepper's rings end on the line's end, as a field's acts do:
// centred in its target, the "+" ring fell 4 to 6 short of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the + ring ends on the line\'s end (${direction.name})', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: ledgerPages,
          debugShowCheckedModeBanner: false,
          builder: (context, page) => LedgerHost(
            currency: 'USD',
            brightness: Brightness.light,
            child: Directionality(textDirection: direction, child: page!),
          ),
          home: plainPage(
            Padding(
              padding: const EdgeInsets.all(24),
              child: LedgerStepper(
                size: LedgerStepperSize.field,
                labelText: 'Estimate',
                value: 30,
                min: 5,
                max: 480,
                step: 5,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final line = tester.getRect(find.byType(LedgerStepper));
      // The rings: the stepper's circles; the "+" is the one nearer the end.
      final rings = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(LedgerStepper),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).shape == BoxShape.circle,
              ),
            ),
          )
          .map((w) => tester.getRect(find.byWidget(w)))
          .toList();
      expect(rings, hasLength(2));
      final plus = direction == TextDirection.ltr
          ? (rings..sort((a, b) => a.right.compareTo(b.right))).last
          : (rings..sort((a, b) => a.left.compareTo(b.left))).first;
      if (direction == TextDirection.ltr) {
        expect(plus.right, line.right);
      } else {
        expect(plus.left, line.left);
      }
    });
  }
}
