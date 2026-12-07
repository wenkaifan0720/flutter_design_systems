// A part turned off reads quieter than the secondary words, on the ground,
// the clay and the well, in Clay's palette, the five beside it and a key of
// an app's own, by day and by night.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

void main() {
  final themes = <String, ClayThemeData>{
    for (final b in Brightness.values) ...{
      for (final p in clayPalettes) '${p.id} ${b.name}': p.theme(b),
      for (final accent in const [Color(0xFF1F3A68), Color(0xFFC9A227)])
        'from ${accent.toARGB32().toRadixString(16)} ${b.name}':
            ClayThemeData.from(accent: accent, brightness: b),
    },
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test('$name: turned-off words are quieter than the secondary', () {
      final c = theme.colors;
      for (final (ground, on) in [
        ('ground', c.background),
        ('clay', c.clay),
        ('well', c.well),
      ]) {
        expect(
          RawPalette.contrastRatio(c.textDisabled, on),
          lessThan(RawPalette.contrastRatio(c.textSecondary, on)),
          reason: ground,
        );
      }
    });
  }
}
