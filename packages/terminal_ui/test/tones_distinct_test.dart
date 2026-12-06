// Terminal's status tones stay apart in each palette that draws them in
// colour, by day and by night. The three one-ink palettes (mono, phosphor,
// amber) draw every tone in the words' ink, as a monochrome terminal does: a
// state there reads by its glyph (✓ ✗ ! i), never by its colour.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'palettes.dart';

void main() {
  test('the tones stay apart in the colour palettes', () {
    const DesignToneCheck(label: 'Terminal').check([
      for (final id in ['standard', 'harbor', 'dusk'])
        for (final b in Brightness.values)
          DesignToneSet(
            palette: id,
            brightness: b,
            tones: {
              'info': termPreset(id, b).info,
              'success': termPreset(id, b).success,
              'warning': termPreset(id, b).warning,
              'danger': termPreset(id, b).danger,
            },
          ),
    ]).verify();
  });

  test('the one-ink palettes draw every tone in the words\' ink', () {
    for (final id in ['mono', 'phosphor', 'amber']) {
      for (final b in Brightness.values) {
        final t = termPreset(id, b);
        for (final tone in [t.info, t.success, t.warning, t.danger]) {
          expect(tone, t.foreground, reason: '\$id ${b.name}');
        }
      }
    }
  });
}
