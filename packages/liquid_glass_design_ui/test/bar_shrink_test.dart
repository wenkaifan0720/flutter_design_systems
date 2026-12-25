import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';

// A bar at the top that goes up out of sight while its page scrolls down, by the rules of a tab bar that hidesOnScroll (iOS 27.2's
// toolbarMinimizationBehavior .onScrollDown for .navigationBar).
void main() {
  late ScrollController scroll;
  late FocusNode add;
  GlassAccessoryPlace? place;

  Future<void> show(
    WidgetTester t, {
    bool hidesOnScroll = true,
    bool back = true,
    bool large = false,
    bool tabs = false,
  }) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    scroll = ScrollController();
    addTearDown(scroll.dispose);
    add = FocusNode();
    addTearDown(add.dispose);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(402, 874),
            padding: EdgeInsets.only(top: 62),
          ),
          child: GlassScope(
            child: Stack(
              children: [
                ListView(
                  controller: scroll,
                  padding: const EdgeInsets.only(top: 116),
                  children: [
                    for (var i = 0; i < 80; i++)
                      SizedBox(height: 60, child: Text('Row $i')),
                  ],
                ),
                if (tabs)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: GlassTabBar(
                      index: 0,
                      onChanged: (_) {},
                      controller: scroll,
                      shrinksOnScroll: true,
                      accessory: Builder(
                        builder: (context) {
                          place = GlassTabBar.accessoryPlaceOf(context);
                          return const SizedBox(height: 48);
                        },
                      ),
                      tabs: const [
                        GlassTab(
                          label: 'Walks',
                          icon: SizedBox.square(dimension: 24),
                        ),
                        GlassTab(
                          label: 'Map',
                          icon: SizedBox.square(dimension: 24),
                        ),
                        GlassTab(
                          label: 'Saved',
                          icon: SizedBox.square(dimension: 24),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: GlassNavigationBar(
                    title: const Text('Walks'),
                    large: large,
                    controller: scroll,
                    hidesOnScroll: hidesOnScroll,
                    backOnScrollUp: back,
                    trailing: [
                      GlassButtonGroup(
                        items: [
                          GlassBarItem(
                            icon: const SizedBox.square(dimension: 24),
                            semanticLabel: 'Add',
                            focusNode: add,
                            onPressed: () {},
                          ),
                        ],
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
  }

  // Whether the bar is there: its title takes a touch, and how much of it shows.
  bool there(WidgetTester t) =>
      find.text('Walks').hitTestable().evaluate().isNotEmpty;
  double seen(WidgetTester t) {
    final o = t.widgetList<Opacity>(
      find.ancestor(of: find.text('Walks'), matching: find.byType(Opacity)),
    );
    return o.fold(1, (all, o) => all * o.opacity);
  }

  // A finger that moves the page [by] points, slowly, then lets go without throwing it.
  Future<void> pull(WidgetTester t, double by, {bool settle = true}) async {
    final g = await t.startGesture(const Offset(200, 600));
    final steps = (by.abs() / 4).ceil();
    for (var i = 0; i < steps; i++) {
      await g.moveBy(Offset(0, -by / steps));
      await t.pump(const Duration(milliseconds: 16));
    }
    // Held still, so that it isn't thrown.
    await t.pump(const Duration(milliseconds: 200));
    await g.up();
    if (settle) await t.pumpAndSettle();
  }

  // How far the soft edge under the bar has come in: 0 where there is none.
  double edge(WidgetTester t) {
    final f = find.byType(GlassScrollEdge);
    return f.evaluate().isEmpty ? 0 : t.widget<GlassScrollEdge>(f.first).shown;
  }

  testWidgets(
    'its edge comes only with what goes under it, not on its way out, and goes with it, as on iOS 27.2',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(200, 600));
      for (var i = 0; i < 9; i++) {
        await g.moveBy(const Offset(0, -3));
        await t.pump(const Duration(milliseconds: 16));
      }
      // Half gone: the page has followed the bar, nothing lies under it.
      expect(seen(t), moreOrLessEquals(.5, epsilon: .02));
      expect(edge(t), 0);
      await t.pump(const Duration(milliseconds: 200));
      await g.up();
      await t.pumpAndSettle();
      await pull(t, 400);
      expect(there(t), isFalse);
      expect(edge(t), 0);
      // Back on the way up, over the page that went under it while it was away.
      await pull(t, -24);
      expect(there(t), isTrue);
      expect(edge(t), 1);
    },
  );

  testWidgets(
    'under a large title that folds before the bar goes there is no edge either',
    (t) async {
      await show(t, large: true);
      await pull(t, 40, settle: false);
      expect(edge(t), 0);
    },
  );

  testWidgets(
    'a bar that stays has its edge over the first 6 points that go under it',
    (t) async {
      await show(t, hidesOnScroll: false);
      expect(edge(t), 0);
      await pull(t, 3);
      expect(edge(t), moreOrLessEquals(.5, epsilon: .02));
      await pull(t, 40);
      expect(edge(t), 1);
    },
  );

  testWidgets('a bar stays where it is unless it is asked to shrink', (
    t,
  ) async {
    await show(t, hidesOnScroll: false);
    await pull(t, 300);
    expect(scroll.offset, greaterThan(250));
    expect(there(t), isTrue);
    expect(seen(t), 1);
  });

  testWidgets(
    'under a finger it goes with the page, and let go of before its height it comes back',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(200, 600));
      for (var i = 0; i < 9; i++) {
        await g.moveBy(const Offset(0, -3));
        await t.pump(const Duration(milliseconds: 16));
      }
      // 27 of its 54 points: half gone.
      expect(scroll.offset, moreOrLessEquals(27, epsilon: .5));
      expect(seen(t), moreOrLessEquals(.5, epsilon: .02));
      final title = t.getTopLeft(find.text('Walks')).dy;
      await t.pump(const Duration(milliseconds: 200));
      await g.up();
      await t.pumpAndSettle();
      expect(there(t), isTrue);
      expect(seen(t), 1);
      expect(t.getTopLeft(find.text('Walks')).dy, greaterThan(title + 10));
    },
  );

  testWidgets('a scroll down of its height in one go takes it away', (t) async {
    final semantics = t.ensureSemantics();
    await show(t);
    await pull(t, 90);
    expect(there(t), isFalse);
    expect(seen(t), 0);
    expect(find.semantics.byLabel('Walks'), findsNothing);
    expect(find.semantics.byLabel('Add'), findsNothing);
    semantics.dispose();
  });

  testWidgets('scrolled up 16 points it comes back, up less it stays away', (
    t,
  ) async {
    await show(t);
    await pull(t, 400);
    expect(there(t), isFalse);
    await pull(t, -10);
    expect(there(t), isFalse);
    expect(seen(t), 0);
    await pull(t, -24);
    expect(there(t), isTrue);
    expect(seen(t), 1);
  });

  testWidgets(
    'without backOnScrollUp it stays away on the way up, and comes back at the top',
    (t) async {
      await show(t, back: false);
      await pull(t, 400);
      await pull(t, -60);
      expect(there(t), isFalse);
      expect(seen(t), 0);
      scroll.jumpTo(0);
      await t.pumpAndSettle();
      expect(there(t), isTrue);
      expect(seen(t), 1);
    },
  );

  testWidgets('a large title goes up with the page before the bar does', (
    t,
  ) async {
    await show(t, large: true);
    await pull(t, 40, settle: false);
    expect(seen(t), 1);
    await t.pumpAndSettle();
    // Past the large title and the bar's height in one go.
    await pull(t, 140);
    expect(there(t), isFalse);
  });

  testWidgets('a wheel takes it away and brings it back in its own time', (
    t,
  ) async {
    await show(t);
    final wheel = TestPointer(1, PointerDeviceKind.mouse);
    await t.sendEventToBinding(wheel.hover(const Offset(200, 600)));
    await t.sendEventToBinding(wheel.scroll(const Offset(0, 300)));
    await t.pumpAndSettle();
    expect(there(t), isFalse);
    await t.sendEventToBinding(wheel.scroll(const Offset(0, -40)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(seen(t), inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(there(t), isTrue);
  });

  testWidgets(
    'a key that brings the focus to one of its buttons brings it back',
    (t) async {
      await show(t);
      await pull(t, 400);
      expect(there(t), isFalse);
      add.requestFocus();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(add.hasFocus, isTrue);
      expect(there(t), isTrue);
    },
  );

  testWidgets('a page too short to scroll its height keeps its bar', (t) async {
    await show(t);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(402, 874),
            padding: EdgeInsets.only(top: 62),
          ),
          child: GlassScope(
            child: Stack(
              children: [
                ListView(
                  controller: scroll,
                  padding: const EdgeInsets.only(top: 116),
                  // 40 points to scroll.
                  children: const [SizedBox(height: 874 - 116 + 40)],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: GlassNavigationBar(
                    title: const Text('Walks'),
                    controller: scroll,
                    hidesOnScroll: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await pull(t, 40);
    expect(scroll.offset, moreOrLessEquals(40, epsilon: 1));
    expect(there(t), isTrue);
    expect(seen(t), 1);
  });

  testWidgets('it stays while something in it has the focus', (t) async {
    await show(t);
    add.requestFocus();
    await t.pump();
    await pull(t, 400);
    expect(there(t), isTrue);
    expect(seen(t), 1);
  });

  testWidgets('with a Mac\'s sizes it stays', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await show(t);
      await pull(t, 400);
      expect(there(t), isTrue);
      expect(seen(t), 1);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
  testWidgets(
    'beside a tab bar that shrinks on the same page, the bar goes first and the tab bar shrinks once 64 points have gone, counted from the same start',
    (t) async {
      await show(t, tabs: true);
      expect(place, GlassAccessoryPlace.above);
      final g = await t.startGesture(const Offset(200, 600));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, -4));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(seen(t), lessThan(.4));
      expect(place, GlassAccessoryPlace.above);
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(0, -4));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(seen(t), 0);
      await t.pump(const Duration(milliseconds: 400));
      expect(place, GlassAccessoryPlace.inline);
      await t.pump(const Duration(milliseconds: 200));
      await g.up();
      await t.pumpAndSettle();
      expect(there(t), isFalse);
      expect(place, GlassAccessoryPlace.inline);
      // Scrolled up 24 points the bar at the top comes back; the tab bar, as Apple Music's, only at the top.
      await pull(t, -24);
      expect(there(t), isTrue);
      expect(place, GlassAccessoryPlace.inline);
    },
  );
}
