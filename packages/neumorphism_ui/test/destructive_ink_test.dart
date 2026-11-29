// A destructive act is marked in the material's own language: its words and its warning glyph in the danger ink, at
// 4.5:1 or more on its face, by day and by night, in every palette, on the plain moulded key (no pigment, no ring); the
// key beside it keeps the ink, and out of use it goes quiet as any key does.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show neumorphicApp;

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _ratio(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

Color? _wordsColour(WidgetTester t, String words) => t
    .widget<RichText>(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == words,
      ),
    )
    .text
    .style
    ?.color;

void main() {
  for (final palette in NeumorphicThemeData.palettes) {
    for (final dark in [false, true]) {
      testWidgets(
        'Delete beside Keep: the danger ink on the plain key (${palette.id}, ${dark ? 'night' : 'day'})',
        (t) async {
          final colours = NeumorphicThemeData.preset(
            palette.id,
            dark ? Brightness.dark : Brightness.light,
          ).colors;
          await t.pumpWidget(
            neumorphicApp(
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NeumorphicButton('Keep', onPressed: () {}),
                    const SizedBox(width: 12),
                    NeumorphicButton.filled(
                      'Delete',
                      isDestructiveAction: true,
                      onPressed: () {},
                    ),
                    const SizedBox(width: 12),
                    const NeumorphicButton.text(
                      'Remove',
                      isDestructiveAction: true,
                    ),
                  ],
                ),
              ),
              preset: palette.id,
              dark: dark,
            ),
          );
          await t.pumpAndSettle();
          expect(_wordsColour(t, 'Delete'), colours.danger);
          final glyphs = t
              .widgetList<Icon>(find.byIcon(NeumorphicGlyphs.triangleAlert))
              .toList();
          expect(glyphs.first.color, colours.danger);
          expect(_wordsColour(t, 'Keep'), isNot(colours.danger));
          // Out of use, it is as quiet as any key.
          expect(_wordsColour(t, 'Remove'), isNot(colours.danger));
          for (final face in [
            colours.ground,
            colours.faceStart,
            colours.faceEnd,
            colours.wellStart,
            colours.wellEnd,
          ]) {
            expect(
              _ratio(colours.danger, face),
              greaterThanOrEqualTo(4.5),
              reason: '$face',
            );
          }
        },
      );
    }
  }
}
