// A tree row holds its words whole at any text size: at 100% it keeps its height, and at 200% it grows with the
// words, keeping the room above and below them, so no descender is cut (a row of fixed height cut them).
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = ['Projects', 'Brief.pdf', 'Archive'];

void main() {
  for (final scale in const [1.0, 1.5, 2.0]) {
    testWidgets(
      'a tree row holds its words whole at ${(scale * 100).round()}% text',
      (tester) async {
        final controller = BrutalTreeController<String>(
          roots: const ['Projects', 'Archive'],
          childrenOf: (node) =>
              node == 'Projects' ? const ['Brief.pdf'] : const [],
          expanded: const ['Projects'],
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          BrutalApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: BrutalTree<String>(
                  controller: controller,
                  labelOf: (node) => node,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final theme = BrutalTheme.of(
          tester.element(find.byType(BrutalTree<String>)),
        );
        final rest = theme.controlHeight - 4;
        final tops = <double>[];
        for (final label in _labels) {
          final words = tester.renderObject<RenderParagraph>(find.text(label));
          // The words' box is as tall as their line: nothing of it is clipped.
          expect(
            words.size.height,
            moreOrLessEquals(
              words.getMinIntrinsicHeight(words.size.width),
              epsilon: 1e-4,
            ),
            reason: '$label at ${scale}x',
          );
          tops.add(tester.getTopLeft(find.text(label)).dy);
        }
        final pitch = tops[1] - tops[0];
        if (scale == 1) {
          expect(pitch, moreOrLessEquals(rest, epsilon: 1e-4));
        } else {
          expect(pitch, greaterThan(rest));
          final line = tester
              .renderObject<RenderParagraph>(find.text('Projects'))
              .size
              .height;
          expect(pitch, greaterThanOrEqualTo(line - 1e-4));
        }
      },
    );
  }
}
