import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// How far a page's list goes past its edge under a finger, as Apple's does (a List under an inline title, and a Form
// under one past its top and past its foot; an iPhone 16e simulator, iOS 27.2). Under no large
// title it gives .426 d (1 - e^(-f / .68 d)); under a large title it gives as before.
void main() {
  const frame = Duration(microseconds: 16667);

  double plain(double f, double d) => .426 * d * (1 - math.exp(-f / (.68 * d)));
  double large(double f, double d) =>
      37.8 * (1 - math.exp(-f / 46.4)) +
      .626 * d * (1 - math.exp(-f / (1.185 * d)));

  Widget page(
    ScrollController scroll, {
    bool? largeTitle,
    ScrollPhysics? physics,
  }) => MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: Directionality(
      textDirection: TextDirection.ltr,
      // The app's scrolling, as GlassApp gives it.
      child: ScrollConfiguration(
        behavior: const GlassScrollBehavior(),
        child: GlassScope(
          child: Stack(
            children: [
              ListView(
                controller: scroll,
                physics: physics,
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 60, child: Text('Row $i')),
                ],
              ),
              if (largeTitle != null)
                GlassNavigationBar(
                  title: const Text('Tasks'),
                  large: largeTitle,
                  controller: scroll,
                ),
            ],
          ),
        ),
      ),
    ),
  );

  // Sets off [from] points short of the edge ([down]: the top, else the foot), crosses it, and goes 100 points of finger past it; then
  // lets go. Returns how far past the edge the list lay.
  Future<double> pull(
    WidgetTester t,
    ScrollController scroll, {
    bool down = true,
    double from = 220,
  }) async {
    final max = scroll.position.maxScrollExtent;
    scroll.jumpTo(down ? from : max - from);
    await t.pump();
    final sign = down ? 1.0 : -1.0;
    final g = await t.startGesture(const Offset(195, 420));
    // Past the slop, then the rest of the way to the edge one to one.
    for (var i = 0; i < 10; i++) {
      await g.moveBy(Offset(0, 4 * sign));
      await t.pump(frame);
    }
    final left = down ? scroll.position.pixels : max - scroll.position.pixels;
    expect(left, lessThan(from));
    for (var moved = 0.0; moved < left + 100 - 1e-9; moved += 2) {
      await g.moveBy(Offset(0, 2 * sign));
      await t.pump(frame);
    }
    final past = down ? -scroll.position.pixels : scroll.position.pixels - max;
    await g.up();
    await t.pumpAndSettle();
    expect(scroll.position.pixels, down ? 0 : max, reason: 'back at the edge');
    return past;
  }

  Future<void> show(WidgetTester t, Widget w) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(w);
    await t.pumpAndSettle();
  }

  testWidgets(
    'a list under no large title gives a little under half the finger past its top and its foot',
    (t) async {
      for (final title in [null, false]) {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await show(t, page(scroll, largeTitle: title));
        final d = scroll.position.viewportDimension;
        expect(
          await pull(t, scroll),
          moreOrLessEquals(plain(100, d), epsilon: 1),
          reason: 'top, title $title',
        );
        expect(
          await pull(t, scroll, down: false),
          moreOrLessEquals(plain(100, d), epsilon: 1),
          reason: 'foot, title $title',
        );
        await t.pumpWidget(const SizedBox());
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'a list under a large title gives as it did, its own physics too, and as the others once the title is small',
    (t) async {
      for (final physics in [
        null,
        const GlassBouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      ]) {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await show(t, page(scroll, largeTitle: true, physics: physics));
        final d = scroll.position.viewportDimension;
        expect(
          await pull(t, scroll),
          moreOrLessEquals(large(100, d), epsilon: 1),
          reason: 'physics $physics',
        );
        await show(t, page(scroll, largeTitle: false, physics: physics));
        expect(
          await pull(t, scroll),
          moreOrLessEquals(plain(100, d), epsilon: 1),
          reason: 'small, physics $physics',
        );
        await t.pumpWidget(const SizedBox());
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
