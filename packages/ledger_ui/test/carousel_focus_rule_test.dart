// A focused carousel takes the accountant's double rule beneath its slide,
// as every other part does (5.2.0): no frame is drawn round it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

void main() {
  setUpAll(ledgerLoadFonts);

  testWidgets('focus rules the double rule under the slide, with no frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 320,
            child: LedgerCarousel(
              itemCount: 3,
              semanticLabel: 'Featured',
              height: 120,
              itemBuilder: (context, i) => Center(child: Text('Slide $i')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final carousel = find.byType(LedgerCarousel);
    LedgerFocusRing rule() => tester.widget<LedgerFocusRing>(
      find
          .descendant(of: carousel, matching: find.byType(LedgerFocusRing))
          .first,
    );
    Iterable<BoxBorder?> frames() => tester
        .widgetList<DecoratedBox>(
          find.descendant(of: carousel, matching: find.byType(DecoratedBox)),
        )
        .where((b) => b.position == DecorationPosition.foreground)
        .map((b) => (b.decoration as BoxDecoration).border);
    expect(rule().shown, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(rule().shown, isTrue);
    expect(frames(), everyElement(isNull));
  });
}
