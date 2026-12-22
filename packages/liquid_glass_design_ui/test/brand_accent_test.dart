// GlassAccent.from builds an app's accent from one colour: as given by day and by night, and for more contrast its own hue at the tone
// nearest it that holds 4.5:1 on the rows under it. The page wears it as it wears the system's blue: by brightness, by contrast, and under
// white words the day's tone for more contrast by night too.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawHct, RawPalette;

import 'scene.dart';

const _briefs = {
  'navy': Color(0xFF1F3A68),
  'green': Color(0xFF2E7D32),
  'gold': Color(0xFFC9A227),
  'plum': Color(0xFF6D28D9),
  'sky': Color(0xFF5AC8FA),
  'coral': Color(0xFFFF7A5C),
  'brick': Color(0xFFD9534F),
};

double _hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  SceneBinding.instance;

  for (final MapEntry(key: name, value: color) in _briefs.entries) {
    final accent = GlassAccent.from(color);

    test('$name: as given by day and by night', () {
      expect(accent.light, color);
      expect(accent.dark, color);
    });

    test('$name: for more contrast its own hue at 4.5:1 on the rows', () {
      expect(
        RawPalette.contrastRatio(
          accent.highContrastLight,
          const Color(0xFFFFFFFF),
        ),
        greaterThanOrEqualTo(4.5),
      );
      for (final row in const [Color(0xFF000000), Color(0xFF1C1C1E)]) {
        expect(
          RawPalette.contrastRatio(accent.highContrastDark, row),
          greaterThanOrEqualTo(4.5),
          reason: 'on $row',
        );
      }
      expect(_hueApart(accent.highContrastLight, color), lessThan(3));
      expect(_hueApart(accent.highContrastDark, color), lessThan(3));
    });
  }

  test('a colour that already reads is kept for more contrast', () {
    final navy = GlassAccent.from(_briefs['navy']!),
        sky = GlassAccent.from(_briefs['sky']!);
    expect(navy.highContrastLight, _briefs['navy']);
    expect(sky.highContrastDark, _briefs['sky']);
    expect(navy.highContrastDark, isNot(_briefs['navy']));
    expect(sky.highContrastLight, isNot(_briefs['sky']));
  });

  test("the system's blue is the default's four tones, and accents are equal by their tones", () {
    expect(GlassAccent.blue.light, const Color(0xFF0088FF));
    expect(GlassAccent.blue.dark, const Color(0xFF0091FF));
    expect(GlassAccent.blue.highContrastLight, const Color(0xFF1E6EF4));
    expect(GlassAccent.blue.highContrastDark, const Color(0xFF5CB8FF));
    expect(
      GlassAccent.from(_briefs['plum']!),
      GlassAccent.from(_briefs['plum']!),
    );
    expect(
      GlassAccent.from(_briefs['plum']!).hashCode,
      GlassAccent.from(_briefs['plum']!).hashCode,
    );
    expect(
      GlassAccent.from(_briefs['plum']!),
      isNot(GlassAccent.from(_briefs['coral']!)),
    );
  });

  for (final (name, accent) in [
    ('the default', null),
    ('an app\'s own', GlassAccent.from(_briefs['plum']!)),
  ]) {
    final tones = accent ?? GlassAccent.blue;
    for (final brightness in Brightness.values) {
      for (final more in [false, true]) {
        testWidgets(
          '$name, ${brightness.name}${more ? ', more contrast' : ''}: the page wears its tone',
          (t) async {
            late Color seen;
            await t.pumpWidget(
              stage(
                Builder(
                  builder: (context) {
                    seen = GlassScope.accentOf(context);
                    return const SizedBox.square(dimension: 20);
                  },
                ),
                brightness: brightness,
                contrast: more,
                accent: accent,
              ),
            );
            final dark = brightness == Brightness.dark;
            expect(
              seen,
              more
                  ? (dark ? tones.highContrastDark : tones.highContrastLight)
                  : (dark ? tones.dark : tones.light),
            );
          },
        );
      }
    }
  }

  testWidgets(
    'a page inside another takes its own accent, or the one around it',
    (t) async {
      final plum = GlassAccent.from(_briefs['plum']!),
          coral = GlassAccent.from(_briefs['coral']!);
      final seen = <String, Color>{};
      Widget probe(String name) => Builder(
        builder: (context) {
          seen[name] = GlassScope.accentOf(context);
          return const SizedBox.square(dimension: 20);
        },
      );
      await t.pumpWidget(
        stage(
          Column(
            children: [
              probe('outer'),
              GlassScope(child: probe('inherits')),
              GlassScope(accent: coral, child: probe('own')),
            ],
          ),
          accent: plum,
        ),
      );
      expect(seen, {
        'outer': plum.light,
        'inherits': plum.light,
        'own': coral.light,
      });
    },
  );
}
