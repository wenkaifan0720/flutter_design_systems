// A disabled key is drawn flat in the disabled ink, its rim and its words
// or glyph, as a disabled filled button's words are: with no print and its
// own ink it read as a key held down.
import 'package:comic_ui/comic_ui.dart';
import 'package:comic_ui/src/comic/press.dart'
    show ComicPlated, ComicStateDecoration;
import 'package:flutter_test/flutter_test.dart';

// The rim colours drawn under [of].
List<Color> _rims(WidgetTester tester, Finder of) => [
  for (final d in tester.widgetList<ComicStateDecoration>(
    find.descendant(of: of, matching: find.byType(ComicStateDecoration)),
  ))
    if (d.decoration case ShapeDecoration(shape: final OutlinedBorder s))
      s.side.color,
];

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('disabled keys take the disabled ink, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        ComicApp(
          brightness: brightness,
          home: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ComicIconButton(
                  Icon(ComicGlyphs.chevronLeft),
                  semanticLabel: 'Previous',
                  onPressed: null,
                ),
                ComicButton(onPressed: null, child: Text('Remove file')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final c = ComicTheme.of(tester.element(find.byType(ComicIconButton)))
          .colors;
      final ink = Color.lerp(c.text, c.card, comicDisabledScreen)!;
      for (final key in [ComicIconButton, ComicButton]) {
        final rims = _rims(tester, find.byType(key));
        expect(rims, isNotEmpty, reason: '$key');
        expect(rims, everyElement(ink), reason: '$key');
      }
      // Flat: no print under either.
      expect(find.byType(ComicPlated), findsNothing);
    });
  }

  testWidgets('a live key keeps its own ink and its print', (tester) async {
    await tester.pumpWidget(
      ComicApp(
        home: Center(
          child: ComicIconButton(
            const Icon(ComicGlyphs.chevronLeft),
            semanticLabel: 'Previous',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final c = ComicTheme.of(tester.element(find.byType(ComicIconButton)))
        .colors;
    final ink = Color.lerp(c.text, c.card, comicDisabledScreen)!;
    expect(_rims(tester, find.byType(ComicIconButton)), isNot(contains(ink)));
  });
}
