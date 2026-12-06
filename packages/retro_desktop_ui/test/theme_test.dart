// The palettes: the package's own and the five of test/palettes.dart, each a value. Readability is judged by eye in
// review; no test holds a colour to a contrast number.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart';

// A hue that is on purpose the same in every preset. The look has none.
const _oneLight = <String>{};

void main() {
  test("one palette ships, Retro Desktop's own; five more are an app's own (test/palettes.dart)", () {
    expect(paletteIds, [
      'classic',
      'lagoon',
      'berry',
      'marmalade',
      'slate',
      'lime',
    ]);
    expect(RetroDesktopThemeData.defaultPalette.id, 'classic');
    for (final brightness in Brightness.values) {
      final classic = RetroDesktopThemeData.classic(brightness);
      expect(
        identical(classic, RetroDesktopThemeData.classic(brightness)),
        isTrue,
      );
      expect(
        identical(
          RetroDesktopThemeData.fromPalette(
            RetroDesktopThemeData.defaultPalette,
            brightness,
          ),
          classic,
        ),
        isTrue,
      );
      expect(RetroDesktopThemeData.defaultPalette.swatchesFor(brightness), [
        classic.colors.desktop,
        classic.colors.highlight,
        classic.colors.platinum,
      ]);
    }
  });

  test("an app's own palette builds from its highlight and its platinum", () {
    for (final p in palettes.skip(1)) {
      // The app's own id: the catalog keeps the five under theirs.
      final own = RawNamedPalette(
        id: 'own ${p.id}',
        label: p.named.label,
        swatches: p.named.swatches,
        darkSwatches: p.named.darkSwatches,
      );
      for (final brightness in Brightness.values) {
        final [_, highlight, platinum] = own.swatchesFor(brightness);
        final built = RetroDesktopThemeData.fromPalette(own, brightness);
        expect(built.id, 'custom');
        expect(built.brightness, brightness);
        expect(
          built.colors,
          RetroDesktopThemeData.from(
            primary: highlight,
            surface: platinum,
            brightness: brightness,
          ).colors,
        );
      }
    }
  });

  for (final id in paletteIds) {
    for (final b in Brightness.values) {
      final name = '$id ${b.name}';
      final t = paletteTheme(id, b);
      test('$name builds its own appearance, the same value each time', () {
        expect(t.id, id == 'classic' ? 'classic' : 'custom');
        expect(t.brightness, b);
        expect(paletteTheme(id, b), t);
      });
    }
  }

  test(
    'the presets are designed apart: no two share a desk and a highlight',
    () {
      final seen = <String>{};
      for (final id in paletteIds) {
        final c = paletteTheme(id, Brightness.light).colors;
        expect(
          seen.add('${c.desktop.toARGB32()}-${c.highlight.toARGB32()}'),
          isTrue,
          reason: id,
        );
      }
    },
  );

  test(
    'a colour with a hue lives in the theme, or a preset wears another\'s',
    () {
      final literal = RegExp(
        r'Color\(0x[0-9A-Fa-f]{2}([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})\)',
      );
      final found = <String>[];
      for (final dir in ['lib/src/retro_desktop', 'test/pages']) {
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
