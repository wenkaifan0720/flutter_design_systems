// A lacquer of an app's own holds the laws whatever its colours:
// LacquerColors.from tones a brand's brass until it reads 3:1 as a mark on
// the lacquer and 4.5:1 under its own words, and derives a brass ink 4.5:1 on
// the ground; a ground of the app's own carries the cards, the dialogs and
// the hairlines in its hue, and the words, the status inks and the lacquer
// fill step until they read. A navy brand by night drew a disclosure's
// chevron at 1.74:1, a pastel one by day at 1.51:1 (the contrast sweep's five
// briefs).
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';
import 'palettes.dart';

const _brands = <String, Color>{
  'navy': Color(0xFF1F3A68),
  'pastel': Color(0xFFF4A7B9),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'green': Color(0xFF2E7D32),
  'white': Color(0xFFFFFFFF),
  'black': Color(0xFF000000),
};

// Grounds by night and by day: dark, coloured, light, the extremes.
const _grounds = <String, (Color, Color)>{
  'navy': (Color(0xFF14213D), Color(0xFFE3E7EE)),
  'oxblood': (Color(0xFF3A0D0A), Color(0xFFF3E1DC)),
  'jade': (Color(0xFF0E2A22), Color(0xFFDDEBE4)),
  'saturated': (Color(0xFF3B0A6B), Color(0xFFFFD8F0)),
  'extreme': (Color(0xFF000000), Color(0xFFFFFFFF)),
};

// Every law a lacquer's colours keep.
void _holds(LacquerColors c) {
  final grounds = [
    ('ground', c.ground),
    ('surface', c.surface),
    ('raised', c.raised),
  ];
  for (final (what, ground) in grounds) {
    expect(
      contrast(c.metal, ground),
      greaterThanOrEqualTo(3),
      reason: 'brass as a mark on the $what',
    );
    expect(
      contrast(c.lineStrong, ground),
      greaterThanOrEqualTo(3),
      reason: 'an empty control\'s rim on the $what',
    );
    for (final (ink, colour) in [
      ('ink', c.ink),
      ('inkMuted', c.inkMuted),
      ('accent', c.accent),
      ('info', c.info),
      ('success', c.success),
      ('warning', c.warning),
      ('danger', c.danger),
    ]) {
      expect(
        contrast(colour, ground),
        greaterThanOrEqualTo(4.5),
        reason: '$ink on the $what',
      );
    }
  }
  expect(
    contrast(c.onMetal, c.metal),
    greaterThanOrEqualTo(4.5),
    reason: 'words on a brass fill',
  );
  expect(
    contrast(c.onLacquer, c.lacquer),
    greaterThanOrEqualTo(4.5),
    reason: 'words on the red lacquer',
  );
  expect(
    contrast(c.onDanger, c.danger),
    greaterThanOrEqualTo(4.5),
    reason: 'words on a danger fill',
  );
}

void main() {
  for (final base in lacquerPresets) {
    for (final b in Brightness.values) {
      for (final MapEntry(key: name, value: brand) in _brands.entries) {
        test('a $name brand on $base by ${b.name} holds brass to the laws', () {
          final c = LacquerColors.from(
            brightness: b,
            metal: brand,
            ground: lacquerColors(base, b).ground,
          );
          _holds(c);
        });
      }
    }
  }

  for (final MapEntry(key: name, value: (night, day)) in _grounds.entries) {
    for (final b in Brightness.values) {
      test('a $name ground by ${b.name} carries every role and reads', () {
        final ground = b == Brightness.dark ? night : day;
        final c = LacquerColors.from(brightness: b, ground: ground);
        expect(c.ground, ground);
        expect(c.brightness, b);
        // The lacquers and the hairlines are the ground's own, each a step
        // from it; at white or black the lacquers above it stay there, and
        // the hairline still shows.
        expect(c.line, isNot(c.ground));
        if (name != 'extreme') {
          expect(
            {c.ground, c.surface, c.raised, c.sunk, c.line}.length,
            greaterThan(3),
          );
        }
        _holds(c);
        for (final brand in _brands.values) {
          _holds(
            LacquerColors.from(
              brightness: b,
              ground: ground,
              metal: brand,
              lacquer: brand,
            ),
          );
        }
      });
    }
  }

  for (final palette in lacquerPalettes) {
    for (final b in Brightness.values) {
      test('${palette.label} as an app\'s own palette by ${b.name} holds', () {
        final c = LacquerThemeData.fromPalette(palette, b).colors;
        final inks = palette.swatchesFor(b);
        expect(c.ground, inks[0]);
        _holds(c);
      });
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

  test('a brand that already holds keeps its colour', () {
    const brass = Color(0xFFC9A44C);
    expect(
      LacquerColors.from(brightness: Brightness.dark, metal: brass).metal,
      brass,
    );
  });
}
