// An app's own faces through LedgerThemeData.from: each slot takes the
// family as the app's pubspec names it (no package on the name), the others
// keep Ledger's, and the night of the same book keeps them too.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  LedgerThemeData book({
    String? sans,
    String? serif,
    String? mono,
    Brightness brightness = Brightness.light,
  }) => LedgerThemeData.from(
    paper: const Color(0xFFFBF5F2),
    ink: const Color(0xFF2A1420),
    accent: const Color(0xFF8E2A5B),
    brightness: brightness,
    fontFamily: sans,
    serifFamily: serif,
    monoFamily: mono,
    fontFamilyFallback: sans == null ? null : const ['Noto Sans'],
  );

  test('the words, the heads and the amounts each take their own family', () {
    final ledger = book();
    final own = book(sans: 'BrandSans', serif: 'BrandSerif', mono: 'BrandMono');
    expect(own.body.fontFamily, 'BrandSans');
    expect(own.rowTitle.fontFamily, 'BrandSans');
    expect(own.body.fontFamilyFallback, ['Noto Sans']);
    expect(own.title.fontFamily, 'BrandSerif');
    expect(own.figure.fontFamily, 'BrandSerif');
    expect(own.amount.fontFamily, 'BrandMono');
    // Sizes, weights and tracking stay Ledger's.
    expect(own.body.fontSize, ledger.body.fontSize);
    expect(own.title.fontWeight, ledger.title.fontWeight);
    expect(own.amount.letterSpacing, ledger.amount.letterSpacing);
  });

  test('a slot left out keeps Ledger\'s face, by day and by night', () {
    final ledger = book();
    for (final b in Brightness.values) {
      final own = book(sans: 'BrandSans', brightness: b);
      expect(own.body.fontFamily, 'BrandSans');
      expect(own.title.fontFamily, ledger.title.fontFamily);
      expect(own.amount.fontFamily, ledger.amount.fontFamily);
    }
  });
}
