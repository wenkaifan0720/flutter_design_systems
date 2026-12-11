import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  setUpAll(loadComicFonts);

  // A panel's caption stands inset from the panel's corner (it hung flush in
  // it), boxed on all four sides, and its words still start where the
  // panel's own words do.
  for (final (width, direction) in const [
    (390.0, TextDirection.ltr),
    (390.0, TextDirection.rtl),
    (1440.0, TextDirection.ltr),
  ]) {
    testWidgets('the caption stands inset from the corner at $width, '
        '${direction.name}', (t) async {
      t.view.physicalSize = Size(width, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        comicApp(
          const SizedBox(
            width: 360,
            child: ComicPanel(
              caption: Text('Running timer'),
              child: Text('Pack the tent', key: ValueKey('words')),
            ),
          ),
          direction: direction,
          width: width,
        ),
      );
      final panel = t.getRect(find.byType(ComicPanel));
      final caption = t.getRect(find.byType(ComicCaption));
      final rtl = direction == TextDirection.rtl;
      const rim = 3.0;
      // A margin of the panel's fill between the rim and the caption, at the
      // top and at the start.
      expect(
        caption.top - panel.top,
        greaterThanOrEqualTo(rim + ComicSpace.tight),
      );
      final startGap = rtl
          ? panel.right - caption.right
          : caption.left - panel.left;
      expect(startGap, greaterThanOrEqualTo(rim + ComicSpace.tight));
      // Boxed all round: four ruled edges.
      final box = t.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(ComicCaption),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration;
      if (decoration is BoxDecoration) {
        final border = decoration.border! as Border;
        expect(border.isUniform, isTrue);
        expect(border.top.width, greaterThan(0));
      } else {
        expect((decoration as ShapeDecoration).shape, isA<ShapeBorder>());
      }
      // The caption's content (its glyph, else its words) starts on the
      // panel's keyline.
      final words = t.getRect(
        find
            .descendant(
              of: find.byType(ComicCaption),
              matching: find.byType(RichText),
            )
            .first,
      );
      final body = t.getRect(find.byKey(const ValueKey('words')));
      if (rtl) {
        expect(words.right, moreOrLessEquals(body.right, epsilon: 0.5));
      } else {
        expect(words.left, moreOrLessEquals(body.left, epsilon: 0.5));
      }
    });
  }
}
