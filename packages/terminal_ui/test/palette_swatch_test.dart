// TermPaletteSwatch: each of Terminal's palettes as a settings choice shows
// it, a three-cell screen in the palette's ground with its accent as the
// cursor's block, edged by the row's ink so it stands apart from the ground
// it sits on, on all six palettes by day and by night (the palette's own
// ground included); silent to a screen reader, whose row names it.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'palettes.dart';

Widget _host(TermThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: theme,
    child: Builder(
      builder: (context) => ColoredBox(
        color: TermTheme.of(context).background,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: 400, child: child),
        ),
      ),
    ),
  ),
);

BoxDecoration _face(WidgetTester t) =>
    t
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(TermPaletteSwatch),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;

void main() {
  setUpAll(loadFaces);

  for (final brightness in Brightness.values) {
    for (final ground in termPalettes) {
      testWidgets('on ${ground.id} by ${brightness.name}, every swatch is '
          'edged and shows its palette', (t) async {
        final theme = termPreset(ground.id, brightness);
        for (final palette in termPalettes) {
          await t.pumpWidget(_host(theme, TermPaletteSwatch(palette: palette)));
          final face = _face(t);
          final edge = (face.border! as Border).top.color;
          final swatches = palette.swatchesFor(brightness);
          expect(face.color, swatches[1], reason: palette.id);
          expect(
            t
                .widget<ColoredBox>(
                  find.descendant(
                    of: find.byType(TermPaletteSwatch),
                    matching: find.byType(ColoredBox),
                  ),
                )
                .color,
            swatches.first,
            reason: palette.id,
          );
          final onGround = RawPalette.contrastRatio(edge, theme.background);
          expect(
            onGround,
            greaterThanOrEqualTo(3),
            reason: '${palette.id} edge on ${ground.id}: $onGround',
          );
        }
      });
    }
  }

  testWidgets('three cells wide and one line tall, on the grid', (t) async {
    final theme = TermThemeData.dark();
    await t.pumpWidget(
      _host(
        theme,
        Align(
          alignment: AlignmentDirectional.topStart,
          child: TermPaletteSwatch(palette: termPalettes.first),
        ),
      ),
    );
    final size = t.getSize(find.byType(TermPaletteSwatch));
    expect(size.width, closeTo(theme.grid.cols(3), 0.01));
    expect(size.height, closeTo(theme.grid.lineHeight, 0.01));
  });

  testWidgets('in a radio row it takes the row\'s ink, chosen or not, and '
      'says nothing of its own', (t) async {
    final semantics = t.ensureSemantics();
    final theme = TermThemeData.light();
    for (final chosen in [true, false]) {
      await t.pumpWidget(
        _host(
          theme,
          TermRadio<String>(
            value: 'amber',
            groupValue: chosen ? 'amber' : 'mono',
            label: 'amber',
            trailing: TermPaletteSwatch(palette: termPalettes.last),
            onChanged: (_) {},
          ),
        ),
      );
      final edge = (_face(t).border! as Border).top.color;
      final ink =
          DefaultTextStyle.of(t.element(find.byType(TermPaletteSwatch)))
              .style
              .color ??
          theme.foreground;
      expect(edge, ink);
      expect(
        RawPalette.contrastRatio(edge, theme.background),
        greaterThanOrEqualTo(3),
      );
      // The row's words alone: the swatch adds none.
      expect(find.bySemanticsLabel('amber'), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('brightness picks the face it shows', (t) async {
    final amber = termPalettes.last;
    await t.pumpWidget(
      _host(
        TermThemeData.light(),
        TermPaletteSwatch(palette: amber, brightness: Brightness.dark),
      ),
    );
    expect(_face(t).color, amber.darkSwatches[1]);
  });
}
