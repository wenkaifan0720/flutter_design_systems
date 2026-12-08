// Neumorphism's palette swatch: a round well of a palette's plaster with its
// pigment as a bead, ringed in the quiet mark, which stands 3:1 or more on
// the wall and every face and well, in all six palettes by day and by night.
// It goes in a radio's suffix and stays silent beside the words that name the
// palette.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'palettes.dart';
import 'support/plain_page.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + .05) / (lo + .05);
}

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          NeumorphicHost(brightness: brightness, child: page!),
      home: Align(alignment: AlignmentDirectional.topStart, child: child),
    );

void main() {
  test('its ring keeps 3:1 on the wall and every face and well, in every '
      'palette by day and by night', () {
    final short = <String>[];
    for (final palette in neumorphicPalettes) {
      for (final brightness in Brightness.values) {
        final c = neumorphicPaletteTheme(palette.id, brightness).colors;
        final grounds = {
          'ground': c.background,
          'faceStart': c.surfaceStart,
          'faceEnd': c.surfaceEnd,
          'wellStart': c.wellStart,
          'wellEnd': c.wellEnd,
        };
        for (final MapEntry(key: name, value: ground) in grounds.entries) {
          final paper = Color.alphaBlend(ground, c.background);
          final ratio = _contrast(c.quiet, paper);
          if (ratio < 3) {
            short.add(
              '${palette.id} ${brightness.name} $name ${ratio.toStringAsFixed(2)}',
            );
          }
        }
      }
    }
    expect(short, isEmpty);
  });

  testWidgets('24 across by default, as given', (t) async {
    final porcelain = neumorphicPalettes.first;
    await t.pumpWidget(_host(NeumorphicPaletteSwatch(porcelain)));
    expect(t.getSize(find.byType(NeumorphicPaletteSwatch)), const Size(24, 24));
    await t.pumpWidget(_host(NeumorphicPaletteSwatch(porcelain, size: 32)));
    expect(t.getSize(find.byType(NeumorphicPaletteSwatch)), const Size(32, 32));
  });

  for (final brightness in Brightness.values) {
    testWidgets('in a radio group of the six, ${brightness.name}: silent, '
        'each radio named by its words', (t) async {
      final semantics = t.ensureSemantics();
      var chosen = neumorphicPalettes.first.id;
      await t.pumpWidget(
        _host(
          brightness: brightness,
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setState) => NeumorphicRadioGroup<String>(
                semanticLabel: 'Palette',
                value: chosen,
                onChanged: (id) => setState(() => chosen = id),
                options: [
                  for (final palette in neumorphicPalettes)
                    NeumorphicRadio(
                      palette.id,
                      label: Text(palette.label),
                      suffix: NeumorphicPaletteSwatch(palette),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(find.byType(NeumorphicPaletteSwatch), findsNWidgets(6));
      for (final palette in neumorphicPalettes) {
        expect(
          find.bySemanticsLabel(RegExp('^${palette.label}')),
          findsOneWidget,
          reason: palette.id,
        );
      }
      await t.tap(find.text('Capri'));
      await t.pumpAndSettle();
      expect(chosen, 'capri');
      semantics.dispose();
    });
  }

  testWidgets('given a semanticLabel it is heard as an image', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        NeumorphicPaletteSwatch(neumorphicPalettes[4], semanticLabel: 'Tyrian'),
      ),
    );
    expect(
      t.getSemantics(find.byType(NeumorphicPaletteSwatch)),
      isSemantics(label: 'Tyrian', isImage: true),
    );
    semantics.dispose();
  });

  testWidgets('right to left, its shade turns with the light', (t) async {
    Future<List<int>> shot(TextDirection dir) async {
      await t.pumpWidget(
        _host(
          Directionality(
            textDirection: dir,
            child: RepaintBoundary(
              child: NeumorphicPaletteSwatch(neumorphicPalettes[1], size: 40),
            ),
          ),
        ),
      );
      final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).last,
      );
      final bytes = (await t.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;
      return bytes;
    }

    final ltr = await shot(TextDirection.ltr);
    final rtl = await shot(TextDirection.rtl);
    expect(ltr, isNot(equals(rtl)));
  });
}
