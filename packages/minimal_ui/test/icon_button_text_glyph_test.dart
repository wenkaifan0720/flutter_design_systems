// A letter for a glyph (B for bold) sits where an icon would: in the middle
// of the square, in the button's ink, on and off.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/scaled_page.dart';

void main() {
  testWidgets('a text glyph is centred in the square and wears its ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      scaledPage(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final selected in [false, true])
              MinimalIconButton(
                const Text('B', style: TextStyle(fontWeight: FontWeight.w700)),
                semanticLabel: 'Bold',
                selected: selected,
                variant: MinimalIconButtonVariant.ghost,
                onPressed: doNothing,
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (i, ink) in [
      (0, dayTheme.mutedForeground),
      (1, dayTheme.foreground),
    ]) {
      final button = find.byType(MinimalIconButton).at(i);
      // The tap floor round the square is even, so they share a centre.
      final face = tester.getRect(button);
      final text = find.descendant(of: button, matching: find.byType(RichText));
      final paragraph = tester.renderObject<RenderParagraph>(text);
      final box = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          )
          .single
          .toRect();
      final glyph = MatrixUtils.transformRect(
        paragraph.getTransformTo(null),
        box,
      );
      expect(glyph.center.dx, moreOrLessEquals(face.center.dx, epsilon: 0.5));
      expect(glyph.center.dy, moreOrLessEquals(face.center.dy, epsilon: 0.5));
      expect(tester.widget<RichText>(text).text.style?.color, ink);
    }
  });
}
