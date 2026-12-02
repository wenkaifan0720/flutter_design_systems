// Minimal's palette swatch: a tile of a palette's ground with its accent as
// a dot, edged in the quiet ink, which stands 3:1 or more against every
// ground a choice stands on, in all six palettes by day and by night.
// It goes in a radio's secondary place and a row's leading one, and stays
// silent beside the words that name the palette.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/palettes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + .05) / (lo + .05);
}

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          MinimalHost(brightness: brightness, child: page!),
      home: MinimalScaffold(
        body: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    );

void main() {
  test('its edge keeps 3:1 on every ground a choice stands on, in every '
      'palette by day and by night', () {
    final short = <String>[];
    for (final palette in minimalPalettes) {
      for (final brightness in Brightness.values) {
        final t = minimalPaletteTheme(palette.id, brightness);
        final grounds = {
          'background': t.background,
          'card': t.card,
          'muted': t.muted,
          'sunken': t.sunken,
          'selection': t.selection,
          'primarySubtle': t.primarySubtle,
        };
        for (final MapEntry(key: name, value: ground) in grounds.entries) {
          final paper = Color.alphaBlend(ground, t.background);
          final c = _contrast(t.mutedForeground, paper);
          if (c < 3) {
            short.add(
              '${palette.id} ${brightness.name} $name ${c.toStringAsFixed(2)}',
            );
          }
        }
      }
    }
    expect(short, isEmpty);
  });

  testWidgets('16 square by default, as given', (t) async {
    final standard = minimalPalettes.first;
    await t.pumpWidget(_host(MinimalPaletteSwatch(standard)));
    expect(t.getSize(find.byType(MinimalPaletteSwatch)), const Size(16, 16));
    await t.pumpWidget(_host(MinimalPaletteSwatch(standard, size: 24)));
    expect(t.getSize(find.byType(MinimalPaletteSwatch)), const Size(24, 24));
  });

  for (final brightness in Brightness.values) {
    testWidgets('in a radio group of the six, ${brightness.name}: silent, '
        'each radio named by its words', (t) async {
      final semantics = t.ensureSemantics();
      var chosen = minimalPalettes.first;
      await t.pumpWidget(
        _host(
          brightness: brightness,
          StatefulBuilder(
            builder: (context, setState) => MinimalRadioGroup(
              value: chosen,
              semanticLabel: 'Palette',
              onChanged: (p) => setState(() => chosen = p),
              options: [
                for (final palette in minimalPalettes)
                  MinimalRadioOption(
                    value: palette,
                    label: Text(palette.label),
                    secondary: MinimalPaletteSwatch(palette),
                  ),
              ],
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(find.byType(MinimalPaletteSwatch), findsNWidgets(6));
      for (final palette in minimalPalettes) {
        expect(
          find.bySemanticsLabel(palette.label),
          findsOneWidget,
          reason: palette.id,
        );
      }
      await t.tap(find.text('Lagoon'));
      await t.pumpAndSettle();
      expect(chosen.id, 'lagoon');
      semantics.dispose();
    });
  }

  testWidgets('given a semanticLabel it is heard as an image', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(MinimalPaletteSwatch(minimalPalettes[3], semanticLabel: 'Iris')),
    );
    expect(
      t.getSemantics(find.byType(MinimalPaletteSwatch)),
      isSemantics(label: 'Iris', isImage: true),
    );
    semantics.dispose();
  });

  testWidgets("in a choice row's and a list tile's leading place", (t) async {
    final ember = minimalPalettes[2];
    await t.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MinimalSelectionGroup<String>(
              value: ember.id,
              onChanged: (_) {},
              children: [
                MinimalChoiceRow(
                  value: ember.id,
                  title: Text(ember.label),
                  leading: MinimalPaletteSwatch(ember),
                ),
              ],
            ),
            MinimalListTile(
              title: Text(ember.label),
              leading: MinimalPaletteSwatch(ember, brightness: Brightness.dark),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.byType(MinimalPaletteSwatch), findsNWidgets(2));
  });
}
