// A bar's title keeps clear of the bar's top and of its pencil line at any
// text size and in a tall script: the bar grows for a line too tall for it,
// and is as tall as it was where the line fits.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/pixels.dart';

void main() {
  setUpAll(sketchLoadFonts);

  for (final (direction, title) in const [
    (TextDirection.ltr, 'Field and shop diary'),
    (TextDirection.rtl, 'يوميات الحقل والورشة'),
  ]) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      testWidgets('$width wide, ${direction.name}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        for (final scale in const [1.0, 2.0]) {
          final stage = GlobalKey();
          await tester.pumpWidget(
            SketchApp(
              brightness: Brightness.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: RepaintBoundary(
                key: stage,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SketchAppBar(title: Text(title), onBack: () {}),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byType(SketchAppBar));
          if (scale == 1) expect(bar.height, width >= 600 ? 68 : 60);

          // The rows of pixels the title, and the line under it, mark.
          final words = tester.getRect(find.text(title));
          final shot = await Shot.of(tester, stage);
          final paper = shot.at(1, 1);
          bool marked(int y) {
            for (var x = words.left.round(); x < words.right.round(); x++) {
              if (apart(shot.at(x, y), paper) > 60) return true;
            }
            return false;
          }

          final foot = bar.bottom.round() + 3;
          final rows = [for (var y = 0; y < foot; y++) marked(y)];
          expect(rows.take(4), everyElement(isFalse), reason: 'the top edge');
          final line = rows.lastIndexOf(true);
          var over = line;
          while (over > 0 && rows[over]) {
            over--;
          }
          expect(line - over, lessThan(8), reason: 'the line on its own');
          final ink = rows.lastIndexOf(true, over);
          expect(over - ink, greaterThanOrEqualTo(3), reason: 'over the line');
        }
      });
    }
  }
}
