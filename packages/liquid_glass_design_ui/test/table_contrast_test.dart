import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The chosen row of a wide table: white words on the accent capsule, the other columns in the dark's second grey as in Files;
// with more contrast every column reads well, where on Apple's pale blue of the dark white would hardly show.
void main() {
  double luminance(Color c) {
    double lin(double v) =>
        v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    return .2126 * lin(c.r) + .7152 * lin(c.g) + .0722 * lin(c.b);
  }

  double contrast(Color a, Color b) {
    final x = luminance(a), y = luminance(b);
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  Future<(Color, Color, Color)> chosen(
    WidgetTester t, {
    required Brightness brightness,
    required bool more,
  }) async {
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
      ),
    );
    await t.pumpAndSettle();
    Color ink(String words) => t
        .widget<RichText>(
          find.descendant(
            of: find.text(words),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!
        .color!;
    final painter = t
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .firstWhere(
          (p) =>
              '${p.runtimeType}' == '_TableRowPainter' &&
              (p as dynamic).fill != null,
        );
    return (
      (painter as dynamic).fill as Color,
      ink('Hobart'),
      ink('Australia'),
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name}: the other columns in the dark\'s second grey, as in Files',
      (t) async {
        final (fill, first, other) = await chosen(
          t,
          brightness: brightness,
          more: false,
        );
        expect(first, const Color(0xFFFFFFFF));
        expect(other, const Color(0x99EBEBF5));
        expect(
          fill,
          brightness == Brightness.light
              ? const Color(0xff0088ff)
              : const Color(0xff0091ff),
        );
      },
    );

    testWidgets(
      '${brightness.name}, more contrast: every column white reads well on the capsule',
      (t) async {
        final (fill, first, other) = await chosen(
          t,
          brightness: brightness,
          more: true,
        );
        for (final (name, ink) in [('first', first), ('other', other)]) {
          expect(ink, const Color(0xFFFFFFFF), reason: name);
          expect(
            contrast(ink, fill),
            greaterThanOrEqualTo(4.5),
            reason: '$name on $fill',
          );
        }
      },
    );
  }
}
