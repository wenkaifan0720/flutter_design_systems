// A success tag is jade in every palette, by day and by night, or leaf where
// the gel is itself near jade: a pale plate with its green's words on it at
// 4.5:1 or more, never the gel's plate, and never the plain grey one.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:gloss_ui/src/gloss/display.dart'
    show glossAccentPlate, glossSuccessPlate;

import 'palette_fixtures.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

double _hueGap(Color a, Color b) {
  final gap = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return gap > 180 ? 360 - gap : gap;
}

void main() {
  for (final palette in testPalettes) {
    for (final brightness in Brightness.values) {
      testWidgets('a success tag is its green, ${palette.id}, '
          '${brightness.name}', (tester) async {
        final theme = testTheme(palette.id, brightness);
        final c = theme.colors;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: GlossTheme(
              data: theme,
              child: const Center(
                child: GlossTag('Finished', tone: GlossTagTone.success),
              ),
            ),
          ),
        );
        final face = tester
            .widget<GlossSurface>(
              find.descendant(
                of: find.byType(GlossTag),
                matching: find.byType(GlossSurface),
              ),
            )
            .face;
        final plate = glossSuccessPlate(c);
        final jade = brightness == Brightness.light
            ? const GlossColors.light().jade
            : const GlossColors.dark().jade;
        // Leaf, a yellower green, where the gel is near jade.
        final green = _hueGap(c.jade, jade) < 40
            ? const Color(0xFF5B8C16)
            : jade;
        final ink = face.foreground;
        expect(_contrast(ink, plate), greaterThanOrEqualTo(4.5));
        expect(_hueGap(plate, green), lessThan(12), reason: 'its green plate');
        expect(_hueGap(ink, green), lessThan(12), reason: "its green's words");
        expect(
          face.middle,
          isNot(GlossFace.pearl(c).middle),
          reason: 'glazed, not a pearl',
        );
        expect(
          _hueGap(plate, glossAccentPlate(c)),
          greaterThanOrEqualTo(30),
          reason: "never the gel's plate",
        );
      });
    }
  }
}
