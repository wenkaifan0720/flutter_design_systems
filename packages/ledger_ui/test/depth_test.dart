// Ledger's shadows: a theme's own are drawn as given, deeper ones too, and a
// theme may soften one or take it away.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  test('a deep shadow given to the theme is drawn as given', () {
    const deep = BoxShadow(
      color: Color(0xFF000000),
      offset: Offset(0, 60),
      blurRadius: 120,
      spreadRadius: 12,
    );
    final five = List.filled(5, const BoxShadow(blurRadius: 200));
    final t = LedgerThemeData.light().copyWith(
      paperShadow: const [deep],
      dialogShadow: five,
    );
    expect(t.paperShadow, const [deep]);
    expect(t.dialogShadow, five);
  });

  test('a theme can drop a shadow', () {
    for (final t in [LedgerThemeData.light(), LedgerThemeData.dark()]) {
      expect(t.copyWith(menuShadow: const []).menuShadow, isEmpty);
    }
  });
}
