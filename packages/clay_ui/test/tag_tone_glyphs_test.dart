// A status tag in the key's own hue family carries its glyph. A tag's tones
// stand ΔE00 15 apart (tag_tones_apart_test.dart), but where the key and a
// status share a hue (Mint's mint key and its green success, Clay's coral key
// and its rose danger) most of that difference is how deep the fill is, and
// the two read as one colour at two depths. The law: where the accent's fill
// and a status's fill stand less than 30° apart in hue (CIELAB LCh), that
// status's tag shows a glyph before its word (a check for success, an alert
// for danger), which a screen reader does not hear; any other tag shows none
// unless it is given one.
import 'dart:math' as math;

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ciede2000.dart';

const _family = 30.0;

double _hue(Color c) {
  final (_, a, b) = labOf(c);
  return (math.atan2(b, a) * 180 / math.pi + 360) % 360;
}

double _hueGap(Color p, Color q) {
  final d = (_hue(p) - _hue(q)).abs() % 360;
  return d > 180 ? 360 - d : d;
}

Future<void> _tags(WidgetTester tester, ClayThemeData theme) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ClayTheme(
          data: theme,
          child: Column(
            children: [
              for (final tone in ClayTagTone.values)
                ClayTag(tone.name, tone: tone),
            ],
          ),
        ),
      ),
    );

Finder _in(ClayTagTone tone, Finder matching) => find.descendant(
  of: find.widgetWithText(ClayTag, tone.name),
  matching: matching,
);

Color _fill(WidgetTester tester, ClayTagTone tone) => tester
    .widget<ClaySurface>(_in(tone, find.byType(ClaySurface)).first)
    .face
    .color;

IconData? _glyph(WidgetTester tester, ClayTagTone tone) {
  final icons = _in(tone, find.byType(Icon));
  return icons.evaluate().isEmpty ? null : tester.widget<Icon>(icons).icon;
}

void main() {
  for (final palette in ClayThemeData.palettes) {
    for (final brightness in Brightness.values) {
      testWidgets('${palette.label} ${brightness.name}: a status in the '
          "key's hue family carries its glyph", (tester) async {
        await _tags(tester, ClayThemeData.fromPalette(palette, brightness));
        final accent = _fill(tester, ClayTagTone.accent);
        for (final (tone, glyph) in [
          (ClayTagTone.success, LucideIcons.circleCheck),
          (ClayTagTone.danger, LucideIcons.circleAlert),
        ]) {
          final shares = _hueGap(_fill(tester, tone), accent) < _family;
          expect(
            _glyph(tester, tone),
            shares ? glyph : isNull,
            reason:
                '${tone.name}, ${_hueGap(_fill(tester, tone), accent).toStringAsFixed(1)}° from the accent',
          );
        }
        expect(_glyph(tester, ClayTagTone.neutral), isNull);
        expect(_glyph(tester, ClayTagTone.accent), isNull);
      });
    }
  }

  testWidgets("Mint's success and Clay's danger carry their glyphs, by day "
      'and by night; no other palette needs one', (tester) async {
    final carried = <String>[];
    for (final palette in ClayThemeData.palettes) {
      for (final brightness in Brightness.values) {
        await _tags(tester, ClayThemeData.fromPalette(palette, brightness));
        for (final tone in [ClayTagTone.success, ClayTagTone.danger]) {
          if (_glyph(tester, tone) != null) {
            carried.add('${palette.id} ${brightness.name} ${tone.name}');
          }
        }
      }
    }
    expect(carried, [
      'clay dark danger',
      'clay light danger',
      'mint dark success',
      'mint light success',
    ]);
  });

  testWidgets('a key of your own: a green key gives success its glyph', (
    tester,
  ) async {
    await _tags(
      tester,
      ClayThemeData.from(
        accent: const Color(0xFF2E9E4F),
        brightness: Brightness.light,
      ),
    );
    expect(_glyph(tester, ClayTagTone.success), LucideIcons.circleCheck);
    expect(_glyph(tester, ClayTagTone.danger), isNull);
  });

  testWidgets("a tag's own icon stands in for the glyph", (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ClayTheme(
          data: ClayThemeData.clay(Brightness.light),
          child: const ClayTag(
            'Overdue',
            tone: ClayTagTone.danger,
            icon: LucideIcons.clock,
          ),
        ),
      ),
    );
    expect(tester.widgetList<Icon>(find.byType(Icon)).map((i) => i.icon), [
      LucideIcons.clock,
    ]);
  });

  testWidgets('a screen reader hears the word alone', (tester) async {
    final handle = tester.ensureSemantics();
    await _tags(tester, ClayThemeData.clay(Brightness.light));
    expect(_glyph(tester, ClayTagTone.danger), isNotNull);
    expect(find.bySemanticsLabel('danger'), findsOneWidget);
    handle.dispose();
  });
}
