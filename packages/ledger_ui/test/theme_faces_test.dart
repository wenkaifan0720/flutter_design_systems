// An app's own faces through LedgerThemeData.from and copyWith(typeface:):
// each slot takes the family as the app's pubspec names it (no package on the
// name), the others keep Ledger's, and the night of the same book keeps them
// too.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  LedgerTypeface faces({String? sans, String? serif, String? mono}) =>
      LedgerTypeface.standard.copyWith(
        sans: sans == null
            ? null
            : RawTypeface(family: sans, fallback: const ['Noto Sans']),
        serif: serif == null ? null : RawTypeface(family: serif),
        mono: mono == null ? null : RawTypeface(family: mono),
      );

  LedgerThemeData book({
    String? sans,
    String? serif,
    String? mono,
    Brightness brightness = Brightness.light,
  }) => LedgerThemeData.from(
    paper: const Color(0xFFFBF5F2),
    text: const Color(0xFF2A1420),
    accent: const Color(0xFF8E2A5B),
    brightness: brightness,
    typeface: faces(sans: sans, serif: serif, mono: mono),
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

  test('copyWith(typeface:) sets every style again in the faces given', () {
    final ledger = LedgerThemeData.light();
    final own = ledger.copyWith(typeface: faces(serif: 'BrandSerif'));
    expect(own.typeface.serif.family, 'BrandSerif');
    expect(own.title.fontFamily, 'BrandSerif');
    expect(own.figure.fontFamily, 'BrandSerif');
    expect(own.monogram.fontStyle, FontStyle.italic);
    expect(own.body, ledger.body);
    expect(own.title.fontSize, ledger.title.fontSize);
    expect(own.title.color, ledger.title.color);
    // Back to Ledger's own: the styles as they were.
    final back = own.copyWith(typeface: LedgerTypeface.standard);
    expect(back.title, ledger.title);
    expect(back.figure, ledger.figure);
  });
}
