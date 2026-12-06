import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  setUpAll(sketchLoadFonts);
  const title = 'Supplier reconciliation history';
  for (final direction in TextDirection.values) {
    testWidgets(
      'a long selected tab starts inside the strip in ${direction.name}',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(780, 1688);
        addTearDown(tester.view.reset);
        final selected = ValueNotifier(1);
        addTearDown(selected.dispose);
        await tester.pumpWidget(
          SketchApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(textDirection: direction, child: child!),
            ),
            home: Center(
              child: ValueListenableBuilder<int>(
                valueListenable: selected,
                builder: (context, index, _) => SketchTabBar<int>(
                  tabs: const [
                    SketchSegment(value: 0, label: 'Start'),
                    SketchSegment(
                      value: 1,
                      label: title,
                      icon: Icon(IconData(0x2a)),
                    ),
                    SketchSegment(value: 2, label: 'End'),
                  ],
                  value: index,
                  onChanged: (value) => selected.value = value,
                ),
              ),
            ),
          ),
        );
        Future<void> visible(String label, {required bool abbreviated}) async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final viewport = tester.getRect(
            find
                .descendant(
                  of: find.byType(RawTabBar),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          final words = find
              .byWidgetPredicate(
                (w) =>
                    w is RichText &&
                    w.text.toPlainText().toLowerCase() == label.toLowerCase(),
              )
              .last;
          final p = tester.renderObject<RenderParagraph>(words);
          final first = p.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          );
          expect(first, isNotEmpty);
          final x = p.localToGlobal(first.first.toRect().center).dx;
          expect(x, inInclusiveRange(viewport.left, viewport.right));
          expect(
            tester.getRect(words).left,
            greaterThanOrEqualTo(viewport.left - .5),
          );
          expect(
            tester.getRect(words).right,
            lessThanOrEqualTo(viewport.right + .5),
          );
          expect(p.textDirection, TextDirection.ltr);
          expect(p.didExceedMaxLines, abbreviated);
          if (abbreviated) expect(p.overflow, TextOverflow.ellipsis);
        }

        await visible(title, abbreviated: true);
        selected.value = 2;
        await visible('End', abbreviated: false);
        selected.value = 1;
        await visible(title, abbreviated: true);
      },
    );
  }
}
