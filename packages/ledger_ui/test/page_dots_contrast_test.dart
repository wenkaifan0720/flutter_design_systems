// A page not shown is a mark at 3:1 at least on the paper and on a sheet,
// day and night.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

void main() {
  for (final b in Brightness.values) {
    testWidgets('the marks are found at a glance, ${b.name}', (tester) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          debugShowCheckedModeBanner: false,
          brightness: b,
          home: const Center(child: LedgerPageDots(pageCount: 5, page: 1)),
        ),
      );
      await tester.pumpAndSettle();
      final t = LedgerTheme.of(tester.element(find.byType(LedgerPageDots)));
      expect(t.brightness, b);
      final fills = [
        for (final box in tester.widgetList<Container>(
          find.descendant(
            of: find.byType(LedgerPageDots),
            matching: find.byType(Container),
          ),
        ))
          (box.decoration! as BoxDecoration).color!,
      ];
      expect(fills, hasLength(5));
      final rest = {
        for (var i = 0; i < 5; i++)
          if (i != 1) fills[i],
      };
      expect(rest, hasLength(1));
      for (final ground in [t.background, t.surface, t.surfaceAlt]) {
        expect(
          RawPalette.contrastRatio(rest.single, ground),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
