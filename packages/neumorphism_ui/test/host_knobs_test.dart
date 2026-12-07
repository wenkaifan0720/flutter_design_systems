// NeumorphicHost takes a density and a shape scheme next to its themes and brightness, and they stand over the theme
// by day and by night: an app's palette and a depth from its settings go together without building both themes.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'palettes.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('density and depth stand over the ${brightness.name} theme', (
      tester,
    ) async {
      late NeumorphicThemeData seen;
      final palette = neumorphicPalettes[2];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: NeumorphicHost(
            theme: neumorphicPaletteTheme(palette.id, Brightness.light),
            darkTheme: neumorphicPaletteTheme(palette.id, Brightness.dark),
            brightness: brightness,
            density: NeumorphicDensity.compact,
            shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
              depth: 1.25,
            ),
            child: Builder(
              builder: (context) {
                seen = NeumorphicTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.density, NeumorphicDensity.compact);
      expect(seen.shapeScheme.depth, 1.25);
      expect(
        seen.colors.background,
        neumorphicPaletteTheme(palette.id, brightness).colors.background,
      );
    });
  }
}
