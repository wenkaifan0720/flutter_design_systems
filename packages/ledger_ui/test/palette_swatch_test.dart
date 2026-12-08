// Ledger's palette swatch: a slip of a palette's paper, its seal in the
// middle, ruled round in the second ink.
// It goes in a radio's and a row's leading place, and stays
// silent beside the words that name the palette.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          LedgerHost(currency: 'USD', brightness: brightness, child: page!),
      home: plainPage(Center(child: child)),
    );

void main() {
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
                      label: Text(palette.label),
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
              title: Text(carbon.label),
              leading: LedgerPaletteSwatch(carbon),
              onTap: () {},
            ),
            LedgerRow(
              title: Text(carbon.label),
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
