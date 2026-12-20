// A chosen row stands on the caption's plate, which reaches past its words
// at either side. With an action at its end (its menu key) the plate runs
// under the action to the row's end: stopped short of the action, the
// chosen row read as ending before its own key.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(comicLoadFonts);

  for (final rtl in [false, true]) {
    testWidgets("a chosen row's plate runs under its action "
        "(${rtl ? 'right to left' : 'left to right'})", (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(480, 400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ComicApp(
          home: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 420,
                child: ComicListTile(
                  title: const Text('Proof the studio map'),
                  subtitle: const Text('Open studio · Nov 20'),
                  selected: true,
                  onTap: () {},
                  action: ComicIconButton(
                    const Icon(ComicGlyphs.more),
                    semanticLabel: 'Actions',
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final caption = ComicTheme.of(
        tester.element(find.byType(ComicListTile).first),
      ).colors.caption;
      final plates = find.byWidgetPredicate(
        (w) =>
            // The kit's plate (not exported): a decoration in the
            // caption's tone.
            w.runtimeType.toString() == 'ComicStateDecoration' &&
            ((w as dynamic).decoration as ShapeDecoration?)?.color == caption,
      );
      expect(plates, findsOneWidget);
      final plate = tester.getRect(plates);
      final key = tester.getRect(find.byType(ComicIconButton));
      if (rtl) {
        expect(plate.left, lessThanOrEqualTo(key.left));
      } else {
        expect(plate.right, greaterThanOrEqualTo(key.right));
      }
      expect(plate.top, lessThanOrEqualTo(key.top));
      expect(plate.bottom, greaterThanOrEqualTo(key.bottom));
    });
  }
}
