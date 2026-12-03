// The web page stands on Fluent's untinted neutral layer, as Fluent React's apps do: neutralBackground3 by day,
// neutralBackground2 by night, in every preset. The parts lay Fluent's own tokens on it: a well is neutralBackground3
// and its hover and pressed steps, a filled-darker field neutralBackground3, a disabled fill
// neutralBackgroundDisabled, a rail neutralBackground6, the brand's tint brandBackground2 and its steps, a grey token
// itself. Windows keeps Mica's fallback ground.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/well.dart';

import 'palette_fixtures.dart';

void main() {
  for (final palette in testPalettes) {
    for (final brightness in Brightness.values) {
      final name = '${palette.id}, ${brightness.name}';
      final t = testTheme(palette.id, brightness);
      final c = t.colors;
      final dark = brightness == Brightness.dark;

      test("$name: the page's ground is Fluent's neutral layer", () {
        expect(
          t.background,
          dark ? c.neutralBackground2 : c.neutralBackground3,
        );
      });

      test("$name: the parts lay Fluent's own tokens", () {
        expect(fluent2Well(t), c.neutralBackground3);
        expect(fluent2Well(t, Fluent2Press.hover), c.neutralBackground3Hover);
        expect(
          fluent2Well(t, Fluent2Press.pressed),
          c.neutralBackground3Pressed,
        );
        expect(fluent2FieldWell(t), c.neutralBackground3);
        expect(fluent2WellDisabled(t), c.neutralBackgroundDisabled);
        expect(fluent2Rail(t), c.neutralBackground6);
        expect(fluent2BrandWell(t), c.brandBackground2);
        expect(
          fluent2BrandWell(t, Fluent2Press.hover),
          c.brandBackground2Hover,
        );
        expect(fluent2Step(t, c.neutralStroke2), c.neutralStroke2);
        expect(t.tone(Fluent2Tone.informative).tint, c.neutralBackground3);
      });
    }
  }

  test("Windows keeps Mica's fallback ground", () {
    expect(
      testTheme('lapis', Brightness.light, Fluent2Flavor.windows).background,
      const Color(0xFFF3F3F3),
    );
    expect(
      testTheme('lapis', Brightness.dark, Fluent2Flavor.windows).background,
      const Color(0xFF202020),
    );
  });
}
