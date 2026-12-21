// A disclosure the page holds: it opens and folds as the page says, and a
// press only tells the page, so a pick inside it can fold it when done.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('a disclosure the page holds opens and folds as it says', (
    tester,
  ) async {
    var open = false;
    final told = <bool>[];
    StateSetter? set;
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Align(
              alignment: Alignment.topCenter,
              child: LedgerDisclosure(
                title: const Text('Dates'),
                note: const Text('Sep 7 – Dec 18'),
                open: open,
                onChanged: (next) => setState(() {
                  told.add(next);
                  open = next;
                }),
                child: const Text('The calendar'),
              ),
            );
          },
        ),
      ),
    );
    expect(find.text('The calendar'), findsNothing);

    await tester.tap(find.text('Dates'));
    await tester.pumpAndSettle();
    expect(told, [true]);
    expect(find.text('The calendar'), findsOneWidget);

    // The page folds it: a pick inside it is done.
    set!(() => open = false);
    await tester.pumpAndSettle();
    expect(find.text('The calendar'), findsNothing);
    expect(told, [true], reason: 'the page folded it, no press');
  });

  testWidgets('a press on a held disclosure only tells the page', (
    tester,
  ) async {
    final told = <bool>[];
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        home: Align(
          alignment: Alignment.topCenter,
          child: LedgerDisclosure(
            title: const Text('Dates'),
            open: false,
            onChanged: told.add,
            child: const Text('The calendar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Dates'));
    await tester.pumpAndSettle();
    expect(told, [true]);
    expect(find.text('The calendar'), findsNothing);
  });
}
