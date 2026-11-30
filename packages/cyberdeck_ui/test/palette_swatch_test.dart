// CyberdeckPaletteSwatch: a palette as a settings choice shows it. Its edge
// and rules take the ink of the words around it, so every ink shows on the
// ground those words read on, by night and by day, a chosen row's fill block
// too; it is 40 by 16, shows the palette's inks in order and says nothing.
import 'dart:math' as math;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'palettes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Widget _host(
  Widget child, {
  RawNamedPalette? palette,
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CyberdeckHost(
    theme: palette == null
        ? null
        : cyberdeckPreset(palette.id, Brightness.light),
    darkTheme: palette == null
        ? null
        : cyberdeckPreset(palette.id, Brightness.dark),
    brightness: brightness,
    child: Center(child: SizedBox(width: 420, child: child)),
  ),
);

Color _edge(WidgetTester t, Finder swatch) {
  final box = t.widget<DecoratedBox>(
    find.descendant(of: swatch, matching: find.byType(DecoratedBox)).first,
  );
  return ((box.decoration as ShapeDecoration).shape as OutlinedBorder)
      .side
      .color;
}

List<Color> _inks(WidgetTester t, Finder swatch) => [
  for (final box in t.widgetList<ColoredBox>(
    find.descendant(of: swatch, matching: find.byType(ColoredBox)),
  ))
    box.color,
];

void main() {
  for (final brightness in Brightness.values) {
    for (final palette in cyberdeckPalettes) {
      testWidgets('${palette.id} by ${brightness.name}: edged 3:1 or more on '
          'the screen and on a chosen row\'s block', (t) async {
        await t.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CyberdeckRadioGroup<RawNamedPalette>(
                  options: [palette],
                  groupValue: palette,
                  labelOf: (p) => p.label,
                  secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p),
                  onChanged: (_) {},
                ),
                CyberdeckListTile(
                  title: Text(palette.label),
                  selected: true,
                  trailing: CyberdeckPaletteSwatch(
                    key: const ValueKey('chosen'),
                    palette: palette,
                  ),
                  onTap: () {},
                ),
              ],
            ),
            palette: palette,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        final c = t
            .element(find.byType(CyberdeckRadioGroup<RawNamedPalette>))
            .cyberdeckTheme
            .colors;
        final inRow = find.byType(CyberdeckPaletteSwatch).first;
        final onBlock = find.byKey(const ValueKey('chosen'));
        for (final ground in [c.ground, c.surface]) {
          expect(
            _contrast(_edge(t, inRow), ground),
            greaterThanOrEqualTo(3),
            reason: 'edge on the screen',
          );
        }
        expect(
          _contrast(_edge(t, onBlock), c.fill),
          greaterThanOrEqualTo(3),
          reason: "edge on a chosen row's fill block",
        );
        // The inks in order, ruled apart in the edge's ink.
        final swatches = palette.swatchesFor(brightness);
        final edge = _edge(t, inRow);
        expect(_inks(t, inRow), [
          for (final (i, s) in swatches.indexed) ...[if (i > 0) edge, s],
        ]);
      });
    }
  }

  testWidgets('40 by 16, silent: the row is heard by its name alone', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final palette = cyberdeckPalettes.first;
    await t.pumpWidget(
      _host(
        CyberdeckRadioGroup<RawNamedPalette>(
          options: [palette],
          groupValue: palette,
          labelOf: (p) => p.label,
          secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p),
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(CyberdeckPaletteSwatch)), const Size(40, 16));
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("brightness picks the palette's face", (t) async {
    final palette = cyberdeckPalettes[1];
    await t.pumpWidget(
      _host(
        CyberdeckPaletteSwatch(palette: palette, brightness: Brightness.light),
      ),
    );
    final swatch = find.byType(CyberdeckPaletteSwatch);
    expect(_inks(t, swatch).first, palette.swatchesFor(Brightness.light).first);
  });
}
