import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Under an iPad's tabs along the top the page goes under them with no small title (iPadOS 27.2).
void main() {
  testWidgets(
    'without the small title a page scrolled under the bar shows no title in its middle',
    (t) async {
      t.view
        ..physicalSize = const Size(1032, 1376)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Future<void> show(bool small) async {
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(1032, 1376)),
              child: GlassScope(
                child: Stack(
                  children: [
                    ListView(
                      controller: scroll,
                      children: [
                        for (var i = 0; i < 60; i++)
                          SizedBox(height: 60, child: Text('Row $i')),
                      ],
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: GlassNavigationBar(
                        title: const Text('Tasks'),
                        large: true,
                        smallTitle: small,
                        controller: scroll,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        scroll.jumpTo(600);
        await t.pumpAndSettle();
      }

      await show(true);
      expect(find.text('Tasks'), findsNWidgets(2));
      await show(false);
      expect(find.text('Tasks'), findsOneWidget);
    },
  );

  testWidgets(
    'without the small title one that is not large has a line of its own under the buttons, in the middle',
    (t) async {
      t.view
        ..physicalSize = const Size(1376, 1032)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(1376, 1032)),
            child: GlassScope(
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: const Text('Proof the studio map'),
                      smallTitle: false,
                      leading: [
                        GlassButtonGroup(
                          items: [GlassBarItem.back(onPressed: () {})],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // The words' middle 22 under the buttons' row of 64, as a page pushed under an iPad's tabs along the top has it.
      final words = t.getRect(find.text('Proof the studio map'));
      expect(words.center.dx, moreOrLessEquals(688, epsilon: .5));
      expect(words.center.dy, moreOrLessEquals(86, epsilon: .5));
      expect(
        t.getSize(find.byType(GlassNavigationBar)).height,
        64 + GlassNavigationBar.lineHeight + 10,
      );
      expect(find.bySemanticsLabel('Proof the studio map'), findsOneWidget);
    },
  );

  testWidgets(
    'in right to left the title keeps clear of the room the safe area keeps on the right',
    (t) async {
      t.view
        ..physicalSize = const Size(1376, 1032)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            // A sidebar of 280 on the right, as a split view leaves the page in right to left.
            data: MediaQueryData(
              size: Size(1376, 1032),
              padding: EdgeInsets.only(right: 280),
            ),
            child: GlassScope(
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: Text('Tasks'),
                      large: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.getRect(find.text('Tasks').first).right,
        lessThanOrEqualTo(1376 - 280 - 10),
      );
    },
  );
}
