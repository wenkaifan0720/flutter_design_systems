// A fault the release diff against 0.10.0 found in the example: a register row handed `Icon(null)` for a purchase
// drew a blank glyph where its monogram stands.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ledger_ui_example/kit_gallery/demos/register.dart';

void main() {
  testWidgets(
    'a register row leads with its monogram, or with a glyph that draws',
    (t) async {
      t.view.physicalSize = const Size(1440, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(kitRegisterDemo(Brightness.light));
      await t.pump(const Duration(milliseconds: 500));
      final rows = t
          .widgetList<LedgerTransactionRow>(
            find.byType(LedgerTransactionRow, skipOffstage: false),
          )
          .toList();
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final glyph = row.glyph;
        expect(
          glyph == null || glyph is! Icon || glyph.icon != null,
          isTrue,
          reason: '${row.title}: no glyph is null, never Icon(null)',
        );
      }
      expect(find.byType(LedgerMonogram, skipOffstage: false), findsWidgets);
    },
  );
}
