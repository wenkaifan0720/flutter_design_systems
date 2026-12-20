// A field stepper's two rings stand apart on any tap floor: on a pointer's,
// smaller than a ring, they met.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets("a field stepper's rings stand 8 apart on a small floor", (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: ledgerPages,
        builder: (context, page) => LedgerHost(
          currency: 'USD',
          brightness: Brightness.light,
          child: page!,
        ),
        home: RawTapTargetScope(
          targets: const RawTapTargets(touch: Size.square(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LedgerStepper(
                  size: LedgerStepperSize.field,
                  labelText: 'Estimate',
                  value: 45,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final rings = find.descendant(
      of: find.byType(LedgerStepper),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(rings, findsNWidgets(2));
    final lower = t.getRect(rings.first), raise = t.getRect(rings.last);
    expect(raise.left - lower.right, greaterThanOrEqualTo(8));
  });
}
