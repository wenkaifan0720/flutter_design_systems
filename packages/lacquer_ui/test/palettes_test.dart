// Palettes keep the material. In each of the six, by
// night and by day, the line is a warm brass and the choice a red lacquer;
// no two grounds of one light are near-twins; eggshell and ebony follow the
// palette (a cool pearl in Lapis). By day a chosen row steps below the
// ground, so its eggshell monogram reads on it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';

void main() {
  setUpAll(loadLacquerFonts);

  test('still six palettes', () => expect(LacquerThemeData.presets.length, 6));

  for (final (p, b) in everyLacquer) {
    test('$p by ${b.name}: brass line, red lacquer', () {
      final c = LacquerColors.preset(p, b);
      expect(
        isBrass(c.metal),
        isTrue,
        reason: 'the line ${c.metal} is warm brass (${hsl(c.metal)})',
      );
      expect(
        isRed(c.lacquer),
        isTrue,
        reason: 'the choice ${c.lacquer} is red lacquer (${hsl(c.lacquer)})',
      );
    });
  }

  for (final b in Brightness.values) {
    test('no near-twin grounds by ${b.name}', () {
      final names = LacquerThemeData.presets;
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          final a = LacquerColors.preset(names[i], b),
              z = LacquerColors.preset(names[j], b);
          expect(
            deltaE(a.ground, z.ground),
            greaterThanOrEqualTo(10),
            reason: '${names[i]} and ${names[j]} by ${b.name}',
          );
        }
      }
    });

    test('eggshell and ebony follow the palette by ${b.name}', () {
      final eggs = {
        for (final p in LacquerThemeData.presets)
          LacquerColors.preset(p, b).eggshell,
      };
      final ebonies = {
        for (final p in LacquerThemeData.presets)
          LacquerColors.preset(p, b).ebony,
      };
      expect(eggs.length, greaterThan(3), reason: 'eggshells differ');
      expect(ebonies.length, greaterThan(3), reason: 'ebonies differ');
      final pearl = LacquerColors.preset('lapis', b).eggshell;
      expect(
        pearl.b,
        greaterThan(pearl.r),
        reason: 'Lapis\'s eggshell is a cool pearl ($pearl)',
      );
    });
  }

  for (final p in LacquerThemeData.presets) {
    testWidgets('by day a chosen row stands below the ground in $p', (
      tester,
    ) async {
      window(tester, 390, 200);
      final theme = LacquerThemeData.preset(p, Brightness.light);
      await tester.pumpWidget(
        host(
          theme,
          Center(
            child: LacquerListTile(
              title: 'The Great Gatsby',
              leading: const LacquerMonogram('Great Gatsby', size: 44),
              selected: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await settle(tester);
      final shot = await shoot(tester);
      final row = rectOf(tester, find.byType(LacquerListTile));
      final fill = shot.at((row.right - 20).floor(), row.center.dy.floor());
      final c = theme.colors;
      expect(
        fill.computeLuminance(),
        lessThan(c.ground.computeLuminance()),
        reason: 'the chosen row ($fill) is deeper than the ground',
      );
      expect(
        deltaE(fill, c.eggshell),
        greaterThanOrEqualTo(8),
        reason: 'its eggshell monogram reads on it',
      );
    });
  }
}
