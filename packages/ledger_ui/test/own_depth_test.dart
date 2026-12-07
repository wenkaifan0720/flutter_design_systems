// Ledger's own shadows keep the depths it has always drawn (a slip's drop on
// the page, a dialog's fall over it), by day and by night, where the night
// doubles a shade's strength; a theme given its own shadows draws them as
// given.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

void main() {
  void within(List<BoxShadow> shadows, double reach, double blur, double a) {
    expect(shadows.length, lessThanOrEqualTo(3));
    for (final s in shadows) {
      expect(s.color.a, lessThanOrEqualTo(a + 1e-9));
      expect(s.offset.dx.abs(), lessThanOrEqualTo(reach));
      expect(s.offset.dy.abs(), lessThanOrEqualTo(reach));
      expect(s.blurRadius, lessThanOrEqualTo(blur));
      expect(s.spreadRadius, lessThanOrEqualTo(1));
    }
  }

  final themes = {
    'light': LedgerThemeData.light(),
    'dark': LedgerThemeData.dark(),
    'from by night': LedgerThemeData.from(
      paper: const Color(0xFFF4EFE4),
      text: const Color(0xFF1C1B17),
      accent: const Color(0xFF2F6B4F),
      brightness: Brightness.dark,
    ),
  };
  for (final MapEntry(key: name, value: t) in themes.entries) {
    test('$name: on the page a slip\'s drop at most', () {
      within(t.paperShadow, 18, 30.32, .22);
      within(t.primaryShadow, 18, 30.32, .22);
      within(t.discShadow, 18, 30.32, .22);
    });
    test('$name: over the page a dialog\'s fall at most', () {
      for (final s in [
        t.sheetShadow,
        t.dialogShadow,
        t.menuShadow,
        t.toastShadow,
      ]) {
        within(s, 40, 68.42, .55);
      }
    });
  }

  test('a theme given its own shadows draws them as given', () {
    const deep = [
      BoxShadow(
        color: Color(0xE6000000),
        offset: Offset(0, 60),
        blurRadius: 120,
      ),
      BoxShadow(color: Color(0x80000000), blurRadius: 4),
      BoxShadow(color: Color(0x40000000), spreadRadius: 6),
      BoxShadow(color: Color(0x20000000), offset: Offset(0, 2)),
    ];
    final t = LedgerThemeData.dark().copyWith(
      dialogShadow: deep,
      paperShadow: deep,
    );
    expect(t.dialogShadow, deep);
    expect(t.paperShadow, deep);
  });
}
