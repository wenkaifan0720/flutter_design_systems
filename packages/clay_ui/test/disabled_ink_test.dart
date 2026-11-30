// A part turned off still reads: its words stand 2.6:1 on the ground, the
// clay and the well (as Material's turned-off words do on its surfaces) in
// Clay's palette, the five beside it and a key of an app's own, by day and
// by night, and stay quieter than the secondary words.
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
    test('$name: turned-off words read, quieter than the secondary', () {
      final c = theme.colors;
      for (final (ground, on) in [
        ('ground', c.ground),
        ('clay', c.clay),
        ('well', c.well),
      ]) {
        expect(
          clayContrast(c.inkDisabled, on),
          greaterThanOrEqualTo(2.6),
          reason: ground,
        );
        expect(
          clayContrast(c.inkDisabled, on),
          lessThan(clayContrast(c.inkSecondary, on)),
          reason: ground,
        );
      }
    });
  }
}
