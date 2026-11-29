// Words on brass keep 4.5:1 in every lacquer, by night and by day, across
// the middle of the fill where words stand.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
// ignore: implementation_imports
import 'package:lacquer_ui/src/lacquer/internal/paint.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

Color _at(LacquerColors c, double t) {
  final s = brassStops(c);
  if (t <= s[1]) {
    return Color.lerp(c.metalLight, c.metal, (t - s[0]) / (s[1] - s[0]))!;
  }
  return Color.lerp(c.metal, c.metalDark, (t - s[1]) / (s[2] - s[1]))!;
}

void main() {
  for (final name in LacquerThemeData.presets) {
    for (final b in Brightness.values) {
      test('words on brass in $name by ${b.name}', () {
        final c = LacquerColors.preset(name, b);
        for (final t in [0.3, 0.4, 0.5, 0.6, 0.7]) {
          expect(
            _contrast(c.onMetal, _at(c, t)),
            greaterThanOrEqualTo(4.5),
            reason: '$name ${b.name} at $t of the fill',
          );
        }
      });
    }
  }
}
