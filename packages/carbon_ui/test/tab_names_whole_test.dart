// A tab's name ends in an ellipsis only when the row has no room for it,
// chosen in bold or not.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabs = {
  TextDirection.ltr: ['Timesheet of hours', 'Report'],
  TextDirection.rtl: ['سجل الساعات المسجلة', 'التقرير'],
};

void main() {
  setUpAll(carbonLoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('both names are whole, $width wide at $scale, '
            '${direction.name}', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 844);
          addTearDown(tester.view.reset);
          final tabs = _tabs[direction]!;
          for (var index = 0; index < 2; index++) {
            await tester.pumpWidget(
              CarbonApp(
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: Directionality(
                    textDirection: direction,
                    child: child!,
                  ),
                ),
                home: Center(
                  child: CarbonTabBar<int>(
                    tabs: [
                      for (final (i, tab) in tabs.indexed)
                        CarbonSegment(value: i, label: tab),
                    ],
                    value: index,
                    onChanged: (_) {},
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            for (final tab in tabs) {
              final words = tester.renderObject<RenderParagraph>(
                find
                    .byWidgetPredicate(
                      (w) => w is RichText && w.text.toPlainText() == tab,
                    )
                    .last,
              );
              final own = words.getMaxIntrinsicWidth(double.infinity);
              // Longer than the whole row, it is cut.
              if (own > width - 40) continue;
              expect(words.didExceedMaxLines, isFalse, reason: tab);
              expect(
                words.size.width,
                greaterThanOrEqualTo(own - .5),
                reason: tab,
              );
            }
          }
        });
      }
    }
  }
}
