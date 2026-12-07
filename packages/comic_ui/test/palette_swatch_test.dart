// A palette's swatch: its colours side by side in a square inked in nightLine, the contour by day and the lit line by
// night, so it keeps its edge on either page; the size of an icon where it stands; silent unless given a label.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';
import 'palettes.dart';

final _cosmic = printRunPalettes.firstWhere((p) => p.id == 'cosmic');

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
}) async {
  await tester.pumpWidget(comicApp(Center(child: child), dark: dark));
  await tester.pumpAndSettle();
}

List<Color> _stripes(WidgetTester tester) => [
  for (final box in tester.widgetList<ColoredBox>(
    find.descendant(
      of: find.byType(ComicPaletteSwatch),
      matching: find.byType(ColoredBox),
    ),
  ))
    box.color,
];

BorderSide _edge(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(ComicPaletteSwatch),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  final shape = (box.decoration as ShapeDecoration).shape as OutlinedBorder;
  return shape.side;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      '${dark ? 'by night' : 'by day'} it shows that issue\'s colours, edged in nightLine',
      (tester) async {
        await _show(tester, ComicPaletteSwatch(_cosmic), dark: dark);
        final t = ComicTheme.of(
          tester.element(find.byType(ComicPaletteSwatch)),
        );
        expect(
          _stripes(tester),
          _cosmic.swatchesFor(dark ? Brightness.dark : Brightness.light),
        );
        final edge = _edge(tester);
        expect(edge.color, t.colors.nightLine);
        expect(edge.width, t.borderWidth(2));
        // The edge stands apart from the page it is on.
        expect(t.colors.nightLine, isNot(t.colors.background));
        expect(t.colors.nightLine, isNot(t.colors.card));
      },
    );
  }

  testWidgets('a palette by night shows its night colours by day too', (
    tester,
  ) async {
    await _show(
      tester,
      ComicPaletteSwatch(_cosmic, brightness: Brightness.dark),
    );
    expect(_stripes(tester), _cosmic.swatchesFor(Brightness.dark));
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(size: 18),
        child: ComicPaletteSwatch(_cosmic),
      ),
    );
    expect(tester.getSize(find.byType(ComicPaletteSwatch)), const Size(18, 18));
    await _show(tester, ComicPaletteSwatch(_cosmic, size: 32));
    expect(tester.getSize(find.byType(ComicPaletteSwatch)), const Size(32, 32));
  });

  testWidgets('it is silent unless given a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, ComicPaletteSwatch(_cosmic));
    expect(find.bySemanticsLabel('Cosmic'), findsNothing);
    await _show(tester, ComicPaletteSwatch(_cosmic, semanticLabel: 'Cosmic'));
    expect(find.bySemanticsLabel('Cosmic'), findsOneWidget);
    semantics.dispose();
  });
}
