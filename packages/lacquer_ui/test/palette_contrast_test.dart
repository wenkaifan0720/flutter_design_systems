// Every lacquer keeps its words at 4.5:1 and its marks at 3:1, by night and
// by day: the words on each ground, the plaque and the main action's words
// on lacquer, the brass line on the grounds it is drawn on, the shagreen of
// a switch turned on, and a monogram's letter on its tile at rest and
// chosen.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  test('six lacquers, each by night and by day', () {
    expect(LacquerThemeData.presets, [
      'noire',
      'rouge',
      'coquille',
      'galuchat',
      'macassar',
      'lapis',
    ]);
  });

  for (final name in LacquerThemeData.presets) {
    for (final b in Brightness.values) {
      final c = LacquerColors.preset(name, b);
      final grounds = {
        'ground': c.ground,
        'surface': c.surface,
        'raised': c.raised,
      };

      void atLeast(String what, Color a, Color on, double floor) => expect(
        _contrast(a, on),
        greaterThanOrEqualTo(floor),
        reason: '$name by ${b.name}: $what',
      );

      test('words read 4.5:1 in $name by ${b.name}', () {
        for (final MapEntry(key: g, value: on) in grounds.entries) {
          atLeast('ink on $g', c.ink, on, 4.5);
          atLeast('muted ink on $g', c.inkMuted, on, 4.5);
          atLeast('brass words on $g', c.accent, on, 4.5);
        }
        for (final g in ['ground', 'surface']) {
          atLeast('danger on $g', c.danger, grounds[g]!, 4.5);
        }
        atLeast('words on lacquer', c.onLacquer, c.lacquer, 4.5);
        final (fill, ink) = c.dangerFill;
        atLeast('words on the danger fill', ink, fill, 4.5);
        atLeast(
          'a monogram at rest',
          LacquerMonogram.inkOf(c),
          LacquerMonogram.faceOf(c),
          4.5,
        );
        atLeast('a chosen monogram', c.ebony, c.eggshell, 4.5);
      });

      test('marks read 3:1 in $name by ${b.name}', () {
        for (final g in ['ground', 'surface']) {
          atLeast('brass line on $g', c.metal, grounds[g]!, 3);
          atLeast('the lacquer plaque on $g', c.lacquer, grounds[g]!, 3);
          atLeast('shagreen on $g', c.shagreen, grounds[g]!, 3);
        }
        atLeast(
          'a monogram rim at rest',
          c.metal,
          LacquerMonogram.faceOf(c),
          3,
        );
      });
    }
  }
}
