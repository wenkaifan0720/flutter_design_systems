// A tab grows with larger text: its name stands clear of the lamp under it.
import 'package:studio_ui/studio_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabs = {
  TextDirection.ltr: ['Timesheet of hours', 'Judging'],
  TextDirection.rtl: ['سجل الساعات', 'التقرير'],
};

void main() {
  setUpAll(studioLoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      testWidgets('tabs grow with larger text, $width wide, '
          '${direction.name}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        final tabs = _tabs[direction]!;
        final heights = <double>[];
        for (final scale in const [1.0, 2.0]) {
          await tester.pumpWidget(
            StudioApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: StudioTabBar(
                  tabs: [for (final tab in tabs) Text(tab)],
                  selectedIndex: 0,
                  onChanged: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          heights.add(tester.getSize(find.byType(StudioTabBar)).height);
          for (final tab in tabs) {
            final words = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(tab),
                matching: find.byType(RichText),
              ),
            );
            // The line its letters take in its own typeface.
            final letters = TextPainter(
              text: TextSpan(
                text: 'Ag',
                style: TextStyle(
                  fontFamily: words.text.style!.fontFamily,
                  fontSize: words.text.style!.fontSize,
                  fontWeight: words.text.style!.fontWeight,
                ),
              ),
              textDirection: direction,
              textScaler: words.textScaler,
            )..layout();
            addTearDown(letters.dispose);
            expect(
              words.size.height,
              greaterThanOrEqualTo(letters.height - .5),
              reason: '$tab at $scale',
            );
            expect(
              words.size.height,
              greaterThanOrEqualTo(
                words.getMinIntrinsicHeight(words.size.width) - .5,
              ),
              reason: '$tab at $scale',
            );
          }
        }
        expect(heights.last, greaterThan(heights.first));
      });
    }
  }
}
