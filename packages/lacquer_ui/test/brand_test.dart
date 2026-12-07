// A lacquer of an app's own uses the colours it is given: LacquerColors.from
// takes a brand's brass, lacquer and ground as given, carries the cards, the
// dialogs and the hairlines in the ground's hue, and moves the words and the
// status inks with the page in their own hues. Nothing is toned to a number.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'palettes.dart';

const _brands = <String, Color>{
  'navy': Color(0xFF1F3A68),
  'pastel': Color(0xFFF4A7B9),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'white': Color(0xFFFFFFFF),
  'black': Color(0xFF000000),
};

// Grounds by night and by day: dark, coloured, light, the extremes.
const _grounds = <String, (Color, Color)>{
  'navy': (Color(0xFF14213D), Color(0xFFE3E7EE)),
  'oxblood': (Color(0xFF3A0D0A), Color(0xFFF3E1DC)),
  'saturated': (Color(0xFF3B0A6B), Color(0xFFFFD8F0)),
  'extreme': (Color(0xFF000000), Color(0xFFFFFFFF)),
};

void main() {
  for (final b in Brightness.values) {
    for (final MapEntry(key: name, value: brand) in _brands.entries) {
      test('a $name brand by ${b.name} is used as given', () {
        final c = LacquerColors.from(
          brightness: b,
          metal: brand,
          lacquer: brand,
        );
        expect(c.metal, brand);
        expect(c.accent, brand);
        expect(c.lacquer, brand);
        // The words on each fill are one of the look's own light and dark inks.
        expect([
          (b == Brightness.dark ? LacquerColors.dark : LacquerColors.light)
              .onLacquer,
          LacquerColors.light.text,
        ], contains(c.onLacquer));
        expect([
          LacquerColors.dark.onMetal,
          LacquerColors.light.onMetal,
        ], contains(c.onMetal));
      });
    }
  }

  for (final MapEntry(key: name, value: (night, day)) in _grounds.entries) {
    for (final b in Brightness.values) {
      test('a $name ground by ${b.name} carries every role', () {
        final ground = b == Brightness.dark ? night : day;
        final c = LacquerColors.from(brightness: b, background: ground);
        expect(c.background, ground);
        expect(c.brightness, b);
        // The lacquers and the hairlines are the ground's own, each a step
        // from it; at white or black the lacquers above it stay there, and
        // the hairline still shows.
        expect(c.line, isNot(c.background));
        if (name != 'extreme') {
          expect(
            {c.background, c.surface, c.raised, c.sunk, c.line}.length,
            greaterThan(3),
          );
        }
      });
    }
  }

  for (final palette in lacquerPalettes) {
    for (final b in Brightness.values) {
      test(
        "${palette.label} as an app's own palette by ${b.name} is used as given",
        () {
          final c = LacquerThemeData.fromPalette(palette, b).colors;
          final inks = palette.swatchesFor(b);
          expect(c.background, inks[0]);
          if (palette != LacquerThemeData.defaultPalette) {
            expect(c.metal, inks[1]);
            expect(c.lacquer, inks[2]);
          }
        },
      );
    }
  }

  test('no colour given is Laque noire itself', () {
    expect(LacquerColors.from(brightness: Brightness.dark), LacquerColors.dark);
    expect(
      LacquerColors.from(brightness: Brightness.light),
      LacquerColors.light,
    );
    for (final b in Brightness.values) {
      expect(
        LacquerThemeData.fromPalette(LacquerThemeData.defaultPalette, b).colors,
        LacquerThemeData.of(b).colors,
      );
    }
  });
}
