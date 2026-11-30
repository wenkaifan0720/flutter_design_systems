// Ledger's palette swatch: a slip of a palette's paper, its seal in the
// middle, ruled round in the second ink, which stands 3:1 or more against
// every paper a choice stands on, in all six palettes by day and by night.
// It goes in a radio's and a row's leading place, and stays
// silent beside the words that name the palette.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'palette_fixtures.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + .05) / (lo + .05);
}

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          LedgerHost(currency: 'USD', brightness: brightness, child: page!),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('its rule keeps 3:1 on every paper a choice stands on, in every '
      'palette by day and by night', () {
    final short = <String>[];
    for (final palette in testPalettes) {
      for (final brightness in Brightness.values) {
        final t = testTheme(palette.id, brightness);
        final grounds = {
          'background': t.background,
          'surface': t.surface,
          'surfaceAlt': t.surfaceAlt,
          'selectedFill': t.selectedFill,
          'menuSelected': t.menuSelected,
          'accentSubtle': t.accentSubtle,
          'sideBarFill': t.sideBarFill,
          'topBarFill': t.topBarFill,
          'tabBarFill': t.tabBarFill,
        };
        for (final MapEntry(key: name, value: ground) in grounds.entries) {
          final paper = Color.alphaBlend(ground, t.background);
          final c = _contrast(t.textSecondary, paper);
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

  testWidgets('a slip of the paper, the seal in the middle, 20 tall and 28 '
      'wide; as given', (t) async {
    final quire = testPalettes.first;
    await t.pumpWidget(_host(LedgerPaletteSwatch(quire)));
    expect(t.getSize(find.byType(LedgerPaletteSwatch)), const Size(28, 20));
    await t.pumpWidget(_host(LedgerPaletteSwatch(quire, size: 30)));
    expect(t.getSize(find.byType(LedgerPaletteSwatch)), const Size(42, 30));
  });

  for (final brightness in Brightness.values) {
    testWidgets('in a radio group of the six, ${brightness.name}: silent, '
        'each radio named by its words', (t) async {
      final semantics = t.ensureSemantics();
      var chosen = 'quire';
      await t.pumpWidget(
        _host(
          brightness: brightness,
          StatefulBuilder(
            builder: (context, setState) => RadioGroup<String>(
              groupValue: chosen,
              onChanged: (id) => setState(() => chosen = id!),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final palette in testPalettes)
                    LedgerRadio<String>(
                      value: palette.id,
                      label: palette.label,
                      leading: LedgerPaletteSwatch(palette),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(find.byType(LedgerPaletteSwatch), findsNWidgets(6));
      for (final palette in testPalettes) {
        expect(
          find.bySemanticsLabel(palette.label),
          findsOneWidget,
          reason: palette.id,
        );
      }
      // The slip stands within the radio's row, beside the words.
      final row = t.getRect(find.byType(LedgerRadio<String>).first);
      final slip = t.getRect(find.byType(LedgerPaletteSwatch).first);
      expect(
        row.contains(slip.topLeft) && row.contains(slip.bottomRight),
        isTrue,
      );
      await t.tap(find.text('Prussian'));
      await t.pumpAndSettle();
      expect(chosen, 'prussian');
      semantics.dispose();
    });
  }

  testWidgets('given a semanticLabel it is heard as an image', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(LedgerPaletteSwatch(testPalettes[2], semanticLabel: 'Indigo')),
    );
    expect(
      t.getSemantics(find.byType(LedgerPaletteSwatch)),
      isSemantics(label: 'Indigo', isImage: true),
    );
    semantics.dispose();
  });

  testWidgets("in a row's leading place, by day or by night as given", (
    t,
  ) async {
    final carbon = testPalettes[4];
    await t.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LedgerRow(
              title: carbon.label,
              leading: LedgerPaletteSwatch(carbon),
              onTap: () {},
            ),
            LedgerRow(
              title: carbon.label,
              leading: LedgerPaletteSwatch(carbon, brightness: Brightness.dark),
            ),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.byType(LedgerPaletteSwatch), findsNWidgets(2));
  });
}
