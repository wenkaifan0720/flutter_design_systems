// Ledger's depth band: a theme's shadows are held to Ledger's own deepest,
// so paper never stands higher off the page than Ledger draws it, while a
// theme may still soften a shadow or take it away.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  test('a deep shadow given to the theme is held to the band', () {
    final t = LedgerThemeData.light().copyWith(
      paperShadow: const [
        BoxShadow(
          color: Color(0xFF000000),
          offset: Offset(0, 60),
          blurRadius: 120,
          spreadRadius: 12,
        ),
      ],
      dialogShadow: List.filled(5, const BoxShadow(blurRadius: 200)),
    );
    final paper = t.paperShadow.single;
    expect(paper.offset.dy, LedgerDepth.onPage.offset);
    expect(paper.blurRadius, LedgerDepth.onPage.blur);
    expect(paper.spreadRadius, LedgerDepth.onPage.spread);
    expect(paper.color.a, closeTo(LedgerDepth.onPage.alpha, 1e-6));
    expect(t.dialogShadow, hasLength(3));
    expect(t.dialogShadow.first.blurRadius, LedgerDepth.overPage.blur);
  });

  test(
    "Ledger's own shadows pass the band as they are, and a theme can drop one",
    () {
      for (final t in [LedgerThemeData.light(), LedgerThemeData.dark()]) {
        for (final (name, own, band) in [
          ('paper', t.paperShadow, LedgerDepth.onPage),
          ('sheet', t.sheetShadow, LedgerDepth.overPage),
          ('dialog', t.dialogShadow, LedgerDepth.overPage),
          ('menu', t.menuShadow, LedgerDepth.overPage),
          ('toast', t.toastShadow, LedgerDepth.overPage),
        ]) {
          expect(band.hold(own), own, reason: '${t.brightness} $name');
        }
        expect(t.copyWith(menuShadow: const []).menuShadow, isEmpty);
      }
    },
  );
}
