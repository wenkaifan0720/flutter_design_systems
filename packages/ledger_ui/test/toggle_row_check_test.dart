// LedgerToggleRow.check: the switch row's twin for a thing ticked off. It
// stands as tall as the switch row, its title on the same start, and the
// whole row ticks it, heard as one checkbox.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  setUpAll(ledgerLoadFonts);

  testWidgets('a check row is a switch row with a check at its end', (
    tester,
  ) async {
    var done = false;
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setState) => LedgerRows(
                children: [
                  LedgerToggleRow.check(
                    title: const Text('Done'),
                    value: done,
                    onChanged: (v) => setState(() => done = v),
                  ),
                  LedgerToggleRow(
                    title: const Text('Reminder'),
                    value: true,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rows = find.byType(LedgerToggleRow);
    expect(
      tester.getSize(rows.at(0)).height,
      tester.getSize(rows.at(1)).height,
    );
    expect(
      tester.getTopLeft(find.text('Done')).dx,
      tester.getTopLeft(find.text('Reminder')).dx,
    );
    expect(
      find.descendant(of: rows.at(0), matching: find.byType(LedgerCheck)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rows.at(0), matching: find.byType(LedgerSwitch)),
      findsNothing,
    );

    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Done')),
      isSemantics(
        label: 'Done',
        hasCheckedState: true,
        isChecked: false,
        hasToggledState: false,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(
      tester.getSemantics(find.text('Done')),
      isSemantics(label: 'Done', hasCheckedState: true, isChecked: true),
    );
    handle.dispose();
  });
}
