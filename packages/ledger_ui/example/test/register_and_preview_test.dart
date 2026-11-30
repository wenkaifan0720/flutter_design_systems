// Two faults the release diff against 0.10.0 found in the example: a register row handed `Icon(null)` for a
// purchase drew a blank glyph where its monogram stands, and a phone's preview on a desktop took the platform's
// pointer density where the page round it kept the gallery's.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ledger_ui/ledger_host.dart';
import 'package:ledger_ui_example/kit_gallery/demos/preview.dart';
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

  testWidgets("a phone's preview on a desktop keeps the page's density", (
    t,
  ) async {
    t.view.physicalSize = const Size(1440, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      LedgerApp(
        currency: 'USD',
        theme: LedgerThemeData.light(density: LedgerDensity.standard),
        darkTheme: LedgerThemeData.dark(density: LedgerDensity.standard),
        home: kitPreviewDemo(Brightness.light),
      ),
    );
    await t.pump(const Duration(milliseconds: 500));
    final bars = find.descendant(
      of: find.byType(LedgerPreview),
      matching: find.byType(LedgerTopBar),
      skipOffstage: false,
    );
    expect(bars, findsWidgets);
    for (final bar in bars.evaluate()) {
      expect(LedgerTheme.maybeOf(bar)?.density, LedgerDensity.standard);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
