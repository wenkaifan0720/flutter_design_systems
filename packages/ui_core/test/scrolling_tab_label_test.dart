import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  const label = 'Supplier reconciliation history';
  const tabs = [
    RawTab(label: 'Start'),
    RawTab(label: label),
    RawTab(label: 'End'),
  ];
  const startCue = ValueKey('start cue');
  const endCue = ValueKey('end cue');

  for (final direction in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('long scrollable tab at $scale in ${direction.name}', (
        tester,
      ) async {
        final controller = RawTabController(
          length: tabs.length,
          initialIndex: 1,
          vsync: const TestVSync(),
        );
        addTearDown(controller.dispose);
        Widget bar(double width) => harness(
          Center(
            child: SizedBox(
              width: width,
              child: Stack(
                children: [
                  RawTabBar(
                    isScrollable: true,
                    scrollInsets: const EdgeInsetsDirectional.only(
                      start: 32,
                      end: 24,
                    ),
                    controller: controller,
                    tabs: tabs,
                    tabBuilder: (context, tab, state) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        tab.label,
                        textDirection: RawTabBar.labelDirectionOf(
                          context,
                          tab.label,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const PositionedDirectional(
                    start: 0,
                    width: 32,
                    child: Text('‹', key: startCue),
                  ),
                  const PositionedDirectional(
                    end: 0,
                    width: 24,
                    child: Text('›', key: endCue),
                  ),
                ],
              ),
            ),
          ),
          textDirection: direction,
          textScale: scale,
        );
        void visible(String text) {
          final f = find.text(text);
          final paragraph = tester.renderObject<RenderParagraph>(f);
          final clip = tester.getRect(find.byType(Scrollable));
          final leftCue = direction == TextDirection.ltr ? startCue : endCue;
          final rightCue = direction == TextDirection.ltr ? endCue : startCue;
          expect(
            clip.left,
            closeTo(tester.getRect(find.byKey(leftCue)).right, 0.01),
          );
          expect(
            clip.right,
            closeTo(tester.getRect(find.byKey(rightCue)).left, 0.01),
          );
          final rect = tester.getRect(f);
          expect(rect.left, greaterThanOrEqualTo(clip.left - 0.5));
          expect(rect.right, lessThanOrEqualTo(clip.right + 0.5));
          final first = paragraph.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          );
          expect(first, isNotEmpty);
          final x = paragraph.localToGlobal(first.first.toRect().center).dx;
          expect(x, inInclusiveRange(clip.left, clip.right));
          expect(paragraph.textDirection, TextDirection.ltr);
          expect(paragraph.didExceedMaxLines, text == label);
          if (text == label) {
            expect(paragraph.overflow, TextOverflow.ellipsis);
            expect(
              paragraph.getBoxesForSelection(
                const TextSelection(
                  baseOffset: label.length - 1,
                  extentOffset: label.length,
                ),
              ),
              isEmpty,
            );
          }
        }

        await tester.pumpWidget(bar(390));
        await tester.pumpAndSettle();
        visible(label);
        controller.index = 2;
        await tester.pumpAndSettle();
        visible('End');
        controller.index = 1;
        await tester.pumpAndSettle();
        visible(label);
        await tester.pumpWidget(bar(300));
        await tester.pumpAndSettle();
        visible(label);
        await tester.pumpWidget(bar(390));
        await tester.pumpAndSettle();
        visible(label);
      });
    }
  }
  testWidgets(
    'scroll insets preserve short tabs and natural widths remain the default',
    (tester) async {
      final controller = RawTabController(length: 2, vsync: const TestVSync());
      addTearDown(controller.dispose);
      Widget bar(String title, EdgeInsets? insets) => harness(
        Center(
          child: SizedBox(
            width: 200,
            child: RawTabBar(
              isScrollable: true,
              scrollInsets: insets,
              controller: controller,
              tabs: [
                RawTab(label: title),
                const RawTab(label: 'B'),
              ],
              tabBuilder: (context, tab, details) =>
                  Text(tab.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
      );
      await tester.pumpWidget(bar(label, null));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.text(label)).width, greaterThan(200));
      await tester.pumpWidget(
        bar('A', const EdgeInsets.symmetric(horizontal: 28)),
      );
      await tester.pumpAndSettle();
      final viewport = tester.getRect(find.byType(Scrollable));
      expect(viewport.left, tester.getRect(find.byType(RawTabBar)).left);
      expect(tester.getRect(find.text('A')).left, viewport.left);
      expect(
        tester.getRect(find.text('A')).right,
        tester.getRect(find.text('B')).left,
      );
    },
  );
  testWidgets(
    'a caption follows its first letter or an explicit direction mark',
    (tester) async {
      for (final ambient in TextDirection.values) {
        await tester.pumpWidget(
          harness(
            Builder(
              builder: (context) {
                expect(
                  RawTabBar.labelDirectionOf(context, '123 • العربية'),
                  TextDirection.rtl,
                );
                expect(
                  RawTabBar.labelDirectionOf(context, '(שלום)'),
                  TextDirection.rtl,
                );
                expect(
                  RawTabBar.labelDirectionOf(context, '… Études'),
                  TextDirection.ltr,
                );
                expect(RawTabBar.labelDirectionOf(context, '•• 123'), ambient);
                expect(
                  RawTabBar.labelDirectionOf(context, '\u200fReport'),
                  TextDirection.rtl,
                );
                return const SizedBox();
              },
            ),
            textDirection: ambient,
          ),
        );
      }
    },
  );

  group('a fitted strip', () {
    const long = 'Supplier reconciliation history';
    const many = [
      RawTab(label: 'Start'),
      RawTab(label: 'Second'),
      RawTab(label: 'Third'),
      RawTab(label: long),
    ];
    Widget fitted(
      RawTabController controller, {
      TextDirection direction = TextDirection.ltr,
      String last = long,
      EdgeInsetsGeometry? insets = const EdgeInsets.symmetric(horizontal: 24),
    }) => harness(
      Center(
        child: SizedBox(
          width: 240,
          child: RawTabBar(
            isScrollable: true,
            scrollInsets: insets,
            controller: controller,
            tabs: [
              ...many.take(3),
              RawTab(label: last),
            ],
            tabBuilder: (context, tab, details) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                tab.label,
                textDirection: RawTabBar.labelDirectionOf(context, tab.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
      textDirection: direction,
    );

    double readingStart(WidgetTester tester, String text, TextDirection d) {
      final r = tester.getRect(find.text(text));
      return d == TextDirection.ltr ? r.left : r.right;
    }

    for (final direction in TextDirection.values) {
      testWidgets('is fitted in its first frame, ${direction.name}', (
        tester,
      ) async {
        final controller = RawTabController(
          length: many.length,
          vsync: const TestVSync(),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(fitted(controller, direction: direction));
        final clip = tester.getRect(find.byType(Scrollable));
        expect(clip.width, 240 - 48);
        expect(tester.getSize(find.text(long)).width, lessThanOrEqualTo(192));
      });

      testWidgets('shows the tab in use from the start, at once, '
          '${direction.name}', (tester) async {
        final controller = RawTabController(
          length: many.length,
          initialIndex: 3,
          vsync: const TestVSync(),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(fitted(controller, direction: direction));
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse);
        final clip = tester.getRect(find.byType(Scrollable));
        final start = readingStart(tester, long, direction);
        expect(start, inInclusiveRange(clip.left, clip.right));
      });

      testWidgets('keeps where the reader scrolled it when a relayout keeps '
          'the fit, ${direction.name}', (tester) async {
        final controller = RawTabController(
          length: many.length,
          vsync: const TestVSync(),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(fitted(controller, direction: direction));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(Scrollable),
          Offset(direction == TextDirection.ltr ? -120 : 120, 0),
        );
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        final scrolled = position.pixels;
        expect(scrolled, greaterThan(0));
        // A renamed tab lays the strip out again; the fit is unchanged.
        await tester.pumpWidget(
          fitted(controller, direction: direction, last: '$long, again'),
        );
        await tester.pumpAndSettle();
        expect(position.pixels, scrolled);
      });

      testWidgets('without scrollInsets, a tab wider than the strip shows '
          'where its words start, ${direction.name}', (tester) async {
        final controller = RawTabController(
          length: many.length,
          vsync: const TestVSync(),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          fitted(controller, direction: direction, insets: null),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(find.text(long)).width, greaterThan(240));
        // Scrolled to its far end first, the strip shows the long tab's end.
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        controller.index = 3;
        await tester.pumpAndSettle();
        final clip = tester.getRect(find.byType(Scrollable));
        expect(
          readingStart(tester, long, direction),
          moreOrLessEquals(
            direction == TextDirection.ltr ? clip.left + 8 : clip.right - 8,
          ),
        );
      });
    }
  });
}
