// A bar's title and keys can stand on a page's own margins: its style's
// padding sets the room round its row, as other parts' padding does.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  setUpAll(pixelLoadFonts);

  for (final rtl in [false, true]) {
    testWidgets('a bar takes its padding from its style / rtl $rtl', (
      tester,
    ) async {
      setView(tester, 2);
      Widget bar(PixelStyle? style) => SizedBox(
        width: 600,
        child: PixelAppBar(
          title: const Text('Tasks'),
          actions: [
            PixelIconButton(
              icon: const PixelIcon(PixelIcons.search),
              semanticLabel: 'Add',
              onPressed: () {},
            ),
          ],
          style: style,
        ),
      );
      await tester.pumpWidget(host(bar(null), rtl: rtl));
      final box = tester.getRect(find.byType(PixelAppBar));
      double start(Rect r) => rtl ? box.right - r.right : r.left - box.left;
      double end(Rect r) => rtl ? r.left - box.left : box.right - r.right;
      final grid = PixelGrid.of(tester.element(find.byType(PixelAppBar)));
      // Within a hair: Linux measures a glyph's advance 9.00006 px where
      // macOS gives 9, so a title's end falls a few millionths off.
      Matcher at(double x) => moreOrLessEquals(x, epsilon: 0.01);
      expect(start(tester.getRect(find.text('Tasks'))), at(grid.art(4)));
      expect(
        end(tester.getRect(find.byType(PixelIconButton))),
        at(grid.art(4)),
      );

      await tester.pumpWidget(
        host(
          bar(
            const PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              ),
            ),
          ),
          rtl: rtl,
        ),
      );
      expect(start(tester.getRect(find.text('Tasks'))), at(24));
      expect(end(tester.getRect(find.byType(PixelIconButton))), at(24));
    });
  }
}
