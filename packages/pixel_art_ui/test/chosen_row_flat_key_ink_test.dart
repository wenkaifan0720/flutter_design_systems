// A flat key at rest on a chosen row's fill reads on the fill.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

double _luminance(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Widget _row({required bool selected}) => SizedBox(
  width: 360,
  child: PixelListTile(
    title: const Text('Draft the brief'),
    selected: selected,
    onTap: () {},
    trailing: PixelIconButton(
      icon: const PixelIcon(PixelIcons.more),
      semanticLabel: 'Actions',
      flat: true,
      onPressed: () {},
    ),
  ),
);

Color _glyphInk(WidgetTester tester) => IconTheme.of(
  tester.element(
    find.descendant(
      of: find.byType(PixelIconButton),
      matching: find.byType(PixelIcon),
    ),
  ),
).color!;

void main() {
  for (final night in [false, true]) {
    final theme = night ? 'night' : 'day';
    testWidgets('a flat key on a chosen row reads on its fill ($theme)', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(selected: true), night: night));
      final colors = PixelTheme.of(tester.element(find.byType(PixelListTile)))
          .colors;
      final ink = _glyphInk(tester);
      expect(ink, colors.fill.onFace);
      expect(_contrast(ink, colors.fill.face), greaterThanOrEqualTo(3));
    });

    testWidgets('off a chosen row a flat key keeps its own ink ($theme)', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(selected: false), night: night));
      final colors = PixelTheme.of(tester.element(find.byType(PixelListTile)))
          .colors;
      expect(_glyphInk(tester), colors.text);
    });
  }
}
