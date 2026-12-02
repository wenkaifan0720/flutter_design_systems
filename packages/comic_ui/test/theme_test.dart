// The presets: one list, each a value, each built the same each time and designed apart. Readability is judged by eye in
// review, as for every look in 2.0: no contrast number here, and an app's own colours print as given.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'palettes.dart';

// A hue that is on purpose the same in every preset. Comic has none.
const _oneLight = <String>{};

final _custom = <String, ComicThemeData Function(Brightness)>{
  'custom-plum': (b) => ComicThemeData.from(
    primary: const Color(0xff802651),
    caption: const Color(0xffeed36a),
    shade: const Color(0xff276c99),
    brightness: b,
  ),
  'custom-pale': (b) => ComicThemeData.from(
    primary: const Color(0xffeeeeee),
    caption: Colors.white,
    shade: const Color(0xffdddddd),
    background: Colors.white,
    brightness: b,
  ),
  'custom-dark': (b) => ComicThemeData.from(
    primary: const Color(0xff170e29),
    caption: const Color(0xff271933),
    shade: const Color(0xff121212),
    background: Colors.black,
    brightness: b,
  ),
  'custom-grey': (b) => ComicThemeData.from(
    primary: const Color(0xff777777),
    caption: const Color(0xff777777),
    shade: const Color(0xff777777),
    background: const Color(0xff777777),
    brightness: b,
  ),
};

void main() {
  test('six presets, the default first', () {
    expect(printRunIds, [
      'offset',
      'reprint',
      'newsstand',
      'pulp',
      'sunday',
      'cosmic',
    ]);
  });

  test('an unknown preset is an error, not a silent default', () {
    expect(() => printRunTheme('nope', Brightness.light), throwsArgumentError);
  });

  for (final id in [...printRunIds, ..._custom.keys]) {
    for (final b in Brightness.values) {
      final name = '$id ${b.name}';
      final t = _custom[id]?.call(b) ?? printRunTheme(id, b);

      test('$name builds its own appearance, the same value each time', () {
        expect(t.id, _custom.containsKey(id) ? 'custom' : id);
        expect(t.brightness, b);
        if (_custom.containsKey(id)) {
          expect(t, _custom[id]!(b));
        } else {
          expect(identical(t, printRunTheme(id, b)), isTrue);
        }
      });
    }
  }

  test(
    'the presets are designed apart: no two share a light ground and a card',
    () {
      final seen = <String>{};
      for (final id in printRunIds) {
        final c = printRunTheme(id, Brightness.light).colors;
        expect(
          seen.add('${c.background.toARGB32()}-${c.primary.toARGB32()}'),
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
      for (final dir in ['lib/src/', 'test/pages']) {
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
