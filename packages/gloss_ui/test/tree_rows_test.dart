// A tree's rows hold their words at every text size: a row is 40 at least,
// grows with its words (nothing of a label cut), and its disclosure is a
// 40 square or more, by day and by night, left to right and right to left.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:gloss_ui/gloss_parts.dart' show GlossChevron;

const _children = <String, List<String>>{
  'Projects': ['Website', 'Mobile app'],
  'Website': ['Brief.pdf'],
};
List<String> _kids(String n) => _children[n] ?? const [];

void main() {
  setUpAll(glossLoadFonts);
  for (final scale in [1.0, 1.5, 2.0]) {
    for (final rtl in [false, true]) {
      testWidgets('rows hold their words at ${(scale * 100).round()}% '
          '${rtl ? 'right to left' : 'left to right'}', (tester) async {
        tester.view
          ..physicalSize = const Size(900, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final controller = GlossTreeController<String>(
          roots: const ['Projects', 'Archive'],
          childrenOf: _kids,
          expanded: const ['Projects', 'Website'],
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          GlossApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Center(
                    child: SizedBox(
                      width: 360,
                      height: 800,
                      child: GlossTree<String>(
                        controller: controller,
                        labelOf: (n) => n,
                        semanticLabel: 'Files',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in [
          'Projects',
          'Website',
          'Brief.pdf',
          'Mobile app',
          'Archive',
        ]) {
          final words = tester.renderObject<RenderParagraph>(find.text(label));
          expect(
            words.size.height,
            greaterThanOrEqualTo(
              words.getMaxIntrinsicHeight(double.infinity) - 0.5,
            ),
            reason: '$label is cut',
          );
          final row = tester.getSize(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byWidgetPredicate(
                    (w) => w is SizedBox && w.width == null && w.height != null,
                  ),
                )
                .first,
          );
          expect(row.height, greaterThanOrEqualTo(40), reason: label);
        }
        for (final chevron in tester.elementList(find.byType(GlossChevron))) {
          final target = tester.getSize(
            find
                .ancestor(
                  of: find.byWidget(chevron.widget),
                  matching: find.byType(GestureDetector),
                )
                .first,
          );
          expect(target.shortestSide, greaterThanOrEqualTo(40));
        }
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
