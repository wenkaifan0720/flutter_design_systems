// The system's blue and the five accents an app builds on the public API (test/palettes.dart), each by day and by night, with and without
// more contrast, as the parts draw them: words in the accent (a link) on the page, the grouped page and a row; white words on it (a chosen
// row of a table); the keyboard's ring against the page. Each holds 3:1, as the system's blue does (words on the grouped page at 3.15:1),
// and with more contrast 4.5:1 for words, on the rows under them.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'palettes.dart';
import 'scene.dart';

const _white = Color(0xFFFFFFFF),
    _grouped = Color(0xFFF2F2F7),
    _black = Color(0xFF000000),
    _row = Color(0xFF1C1C1E);

void main() {
  SceneBinding.instance;

  test('six accents, the system\'s blue first, each plainly its own colour by day and by night', () {
    expect(glassAccents.keys, [
      'blue',
      'indigo',
      'purple',
      'pink',
      'brown',
      'mint',
    ]);
    final names = glassAccents.keys.toList();
    for (var i = 0; i < names.length; i++) {
      for (var j = i + 1; j < names.length; j++) {
        final a = glassAccents[names[i]]!, b = glassAccents[names[j]]!;
        // Apple's pink and red stand 3.3 apart by day and look the same on a bar; twice that tells them apart.
        expect(
          _apart(a.light, b.light),
          greaterThan(6),
          reason: '${names[i]} and ${names[j]} by day',
        );
        expect(
          _apart(a.dark, b.dark),
          greaterThan(6),
          reason: '${names[i]} and ${names[j]} by night',
        );
      }
    }
  });

  for (final MapEntry(key: name, value: accent) in glassAccents.entries) {
    for (final brightness in Brightness.values) {
      for (final more in [false, true]) {
        final dark = brightness == Brightness.dark,
            at = '$name, ${brightness.name}${more ? ', more contrast' : ''}';
        final floor = more ? 4.5 : 3.0;

        testWidgets('$at: words in it read on the page and its rows', (
          t,
        ) async {
          await t.pumpWidget(
            stage(
              GlassLink(onPressed: () {}, child: const Text('Trail notes')),
              brightness: brightness,
              contrast: more,
              accent: accent,
              color: dark ? _black : _white,
            ),
          );
          await t.pumpAndSettle();
          final words = t
              .widget<RichText>(
                find.descendant(
                  of: find.text('Trail notes'),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color!;
          expect(
            words,
            more
                ? (dark ? accent.highContrastDark : accent.highContrastLight)
                : (dark ? accent.dark : accent.light),
          );
          // With more contrast the words sit on rows; Apple's own blue for more contrast holds 4.1:1 on the grouped page.
          final grounds = dark ? [_black, _row] : [_white, if (!more) _grouped];
          for (final ground in grounds) {
            expect(
              RawPalette.contrastRatio(words, ground),
              greaterThanOrEqualTo(floor),
              reason: 'on $ground',
            );
          }
        });

        testWidgets('$at: white words read on it, a chosen row of a table', (
          t,
        ) async {
          await t.pumpWidget(
            stage(
              SizedBox(
                width: 700,
                height: 300,
                child: GlassTable(
                  columns: const [
                    GlassTableColumn(label: Text('Place')),
                    GlassTableColumn(label: Text('Country')),
                  ],
                  rows: [
                    GlassTableRow(
                      cells: const [Text('Hobart'), Text('Australia')],
                      selected: true,
                      onSelectChanged: (_) {},
                    ),
                    GlassTableRow(
                      cells: const [Text('Kyoto'), Text('Japan')],
                      onSelectChanged: (_) {},
                    ),
                  ],
                ),
              ),
              size: const Size(800, 400),
              brightness: brightness,
              contrast: more,
              accent: accent,
            ),
          );
          await t.pumpAndSettle();
          final painter = t
              .widgetList<CustomPaint>(find.byType(CustomPaint))
              .map((p) => p.painter)
              .firstWhere(
                (p) =>
                    '${p.runtimeType}' == '_TableRowPainter' &&
                    (p as dynamic).fill != null,
              );
          final fill = (painter as dynamic).fill as Color;
          // With more contrast the day's deeper tone by night too.
          expect(
            fill,
            more
                ? accent.highContrastLight
                : (dark ? accent.dark : accent.light),
          );
          final words = t
              .widget<RichText>(
                find.descendant(
                  of: find.text('Hobart'),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color!;
          expect(words, _white);
          expect(
            RawPalette.contrastRatio(words, fill),
            greaterThanOrEqualTo(floor),
          );
        });

        testWidgets("$at: the keyboard's ring stands out from the page", (
          t,
        ) async {
          late Color ring;
          await t.pumpWidget(
            stage(
              Builder(
                builder: (context) {
                  ring = GlassScope.accentOf(context);
                  return const SizedBox.square(dimension: 20);
                },
              ),
              brightness: brightness,
              contrast: more,
              accent: accent,
            ),
          );
          expect(
            RawPalette.contrastRatio(ring, dark ? _black : _white),
            greaterThanOrEqualTo(3),
          );
        });
      }
    }
  }
}

// How far apart two colours look: the distance in Oklab, times 100.
double _apart(Color a, Color b) {
  List<double> lab(Color c) {
    double lin(double v) =>
        v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    final r = lin(c.r), g = lin(c.g), bl = lin(c.b);
    double cube(double v) => math.pow(v, 1 / 3).toDouble();
    final l = cube(.4122214708 * r + .5363325363 * g + .0514459929 * bl);
    final m = cube(.2119034982 * r + .6806995451 * g + .1073969566 * bl);
    final s = cube(.0883024619 * r + .2817188376 * g + .6299787005 * bl);
    return [
      .2104542553 * l + .793617785 * m - .0040720468 * s,
      1.9779984951 * l - 2.428592205 * m + .4505937099 * s,
      .0259040371 * l + .7827717662 * m - .808675766 * s,
    ];
  }

  final x = lab(a), y = lab(b);
  return 100 *
      math.sqrt(
        math.pow(x[0] - y[0], 2) +
            math.pow(x[1] - y[1], 2) +
            math.pow(x[2] - y[2], 2),
      );
}
