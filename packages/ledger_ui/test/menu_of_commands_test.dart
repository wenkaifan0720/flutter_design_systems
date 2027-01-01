// The items of a menu in which one is chosen say so to a screen reader. Those of a menu of commands, in which none is,
// were read out as choices that aren't checked.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  for (final (value, first, second) in [
    (null, Tristate.none, Tristate.none),
    (1, Tristate.isFalse, Tristate.isTrue),
    (7, Tristate.isFalse, Tristate.isFalse),
  ]) {
    testWidgets('the items of a menu whose value is $value', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: LedgerMenu<int>(
            semanticLabel: 'Task',
            items: const [
              LedgerMenuItem(value: 0, label: 'Pause'),
              LedgerMenuItem(value: 1, label: 'Hide'),
            ],
            value: value,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      Tristate chosen(String label) => tester
          .getSemantics(find.bySemanticsLabel(label))
          .flagsCollection
          .isSelected;
      expect(chosen('Pause'), first);
      expect(chosen('Hide'), second);
      semantics.dispose();
    });
  }
}
