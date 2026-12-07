// The presets: one list, each a value, each appearance a designed mode.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/src/neumorphism/theme.dart';

import 'palettes.dart';

// A hue that is on purpose the same in every preset, and why. This look has none.
const _oneLight = <String>{};

void main() {
  test('six presets, the default first', () {
    expect(neumorphicPalettes.map((p) => p.id), [
      'porcelain',
      'pompeii',
      'verona',
      'siena',
      'tyrian',
      'capri',
    ]);
  });

  test('a stored palette this version does not offer gives the first', () {
    // An app's stored choice (a palette since retired) never stops the app.
    for (final b in Brightness.values) {
      expect(
        neumorphicPaletteTheme('nope', b),
        same(neumorphicPaletteTheme(neumorphicPalettes.first.id, b)),
      );
    }
  });

  for (final id in neumorphicPalettes.map((p) => p.id)) {
    for (final b in Brightness.values) {
      final name = '$id ${b.name}';
      final t = neumorphicPaletteTheme(id, b);
      final c = t.colors;
      test('$name builds its own appearance, the same value each time', () {
        expect(t.id, id);
        expect(t.dark, b == Brightness.dark);
        expect(identical(t, neumorphicPaletteTheme(id, b)), isTrue);
      });

      test('$name is a designed mode, the pigment and the wall together', () {
        final other = neumorphicPaletteTheme(
          id,
          b == Brightness.dark ? Brightness.light : Brightness.dark,
        ).colors;
        expect(c.pigment, isNot(other.pigment));
        expect(c.background, isNot(other.background));
        // Mud: a well inside a dark slab is darker than the wall, and a catch-light carries the edge.
        expect(
          c.wellEnd.computeLuminance(),
          lessThan(c.surfaceStart.computeLuminance()),
        );
      });
    }
  }

  test('the presets are designed apart: wall and pigment change together', () {
    final grounds = <int>{}, pigments = <int>{};
    for (final id in neumorphicPalettes.map((p) => p.id)) {
      for (final b in Brightness.values) {
        final c = neumorphicPaletteTheme(id, b).colors;
        expect(
          grounds.add(c.background.toARGB32()),
          isTrue,
          reason: '$id ${b.name}',
        );
        expect(
          pigments.add(c.pigment.toARGB32()),
          isTrue,
          reason: '$id ${b.name}',
        );
      }
    }
    final seen = <String>{};
    for (final id in neumorphicPalettes.map((p) => p.id)) {
      final c = neumorphicPaletteTheme(id, Brightness.light).colors;
      expect(
        seen.add('${c.background.toARGB32()}-${c.pigment.toARGB32()}'),
        isTrue,
        reason: id,
      );
    }
  });

  test(
    'a colour with a hue lives in the theme, or a preset wears another\'s',
    () {
      final literal = RegExp(
        r'Color\(0x[0-9A-Fa-f]{2}([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})\)',
      );
      final found = <String>[];
      for (final dir in ['lib/src/neumorphism', 'test/pages']) {
        for (final f in Directory(
          dir,
        ).listSync(recursive: true).whereType<File>()) {
          if (!f.path.endsWith('.dart') || f.path.endsWith('/theme.dart')) {
            continue;
          }
          for (final m in literal.allMatches(f.readAsStringSync())) {
            final rgb = '${m[1]}${m[2]}${m[3]}'.toUpperCase();
            if (m[1] != m[2] || m[2] != m[3]) {
              if (!_oneLight.contains(rgb)) found.add('${f.path}: ${m[0]}');
            }
          }
        }
      }
      expect(found, isEmpty);
    },
  );
}
