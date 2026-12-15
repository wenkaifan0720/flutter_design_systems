// Comic's own: a calendar's days outside its range are printed in a tint of the words' ink; a description list's term and its
// detail, side by side, stand on one baseline.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:comic_ui/src/comic/parts/day_color.dart';

import 'support.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    comicApp(
      SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
      width: width,
      dark: dark,
    ),
  );
  await tester.pump();
}

Color? _ink(WidgetTester tester, Finder within, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: within, matching: find.text(text)).first,
  );
  return paragraph.text.style?.color;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadComicFonts();
  });

  for (final dark in [false, true]) {
    testWidgets(
      'days outside the range are printed in a tint of the words\' ink / dark: $dark',
      (tester) async {
        await _pump(
          tester,
          ComicDatePicker(
            value: DateTime(2026, 3, 10),
            firstDate: DateTime(2026, 3, 5),
            lastDate: DateTime(2026, 3, 20),
            currentDate: DateTime(2026, 3, 1),
            onChanged: (_) {},
          ),
          dark: dark,
        );
        final calendar = find.byType(ComicDatePicker);
        final c = ComicTheme.of(tester.element(calendar)).colors;
        expect(_ink(tester, calendar, '12'), c.text);
        expect(_ink(tester, calendar, '25'), comicUnofferedDayColor(c));
        expect(_ink(tester, calendar, '3'), comicUnofferedDayColor(c));
      },
    );
  }

  testWidgets('a term and its detail side by side share a baseline', (
    tester,
  ) async {
    await _pump(
      tester,
      const ComicDescriptionList(
        entries: [
          ComicDescriptionItem(Text('Writer'), Text('Susanna Clarke')),
          ComicDescriptionItem(Text('Pages'), Text('272')),
        ],
      ),
      width: 1440,
    );
    double baseline(String text) {
      // The paragraph inside the Text, which holds it under the words a screen reader hears.
      final finder = find.descendant(
        of: find.text(text),
        matching: find.byType(RichText),
      );
      final paragraph = tester.renderObject<RenderParagraph>(finder);
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
      )..layout(maxWidth: paragraph.size.width);
      addTearDown(painter.dispose);
      return tester.getTopLeft(finder).dy +
          painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    }

    expect(
      baseline('WRITER'),
      moreOrLessEquals(baseline('Susanna Clarke'), epsilon: .5),
    );
    expect(baseline('PAGES'), moreOrLessEquals(baseline('272'), epsilon: .5));
  });
}
