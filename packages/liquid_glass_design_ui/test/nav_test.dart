import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The numbers are Apple's, measured on SwiftUI's swipe actions on the iOS 27.2 simulator, an iPhone 17 Pro Max: rows of 70.33 points, capsules of 60 by 42 points 10 apart and 10 from the edge, 4 under the row's top.
// The names are short: the letters of the test font are as wide as they are high.
void main() {
  late List<String> ran;
  late List<bool> swiped;
  setUp(() {
    ran = [];
    swiped = [];
  });

  GlassSwipeAction act(String label, {bool red = false}) => GlassSwipeAction(
    label: label,
    icon: const Icon(IconData(0xe000)),
    isDestructiveAction: red,
    onPressed: () => ran.add(label),
  );

  Future<void> show(
    WidgetTester t, {
    List<String> end = const ['Bin', 'Flag', 'More'],
    List<String> start = const [],
    TextDirection way = TextDirection.ltr,
    double text = 1,
    bool calm = false,
  }) async {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(440, 956),
          textScaler: TextScaler.linear(text),
          disableAnimations: calm,
        ),
        child: Directionality(
          textDirection: way,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 308.67),
              child: SizedBox(
                width: 440,
                height: 70.33 * (text > 1 ? 1.53 : 1),
                child: GlassSwipeRow(
                  endActions: [
                    for (final (i, l) in end.indexed) act(l, red: i == 0),
                  ],
                  startActions: [for (final l in start) act(l)],
                  onSwipeChanged: swiped.add,
                  child: const Padding(
                    padding: EdgeInsetsDirectional.only(start: 20),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text('Chloe'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder capsules() => find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is ShapeDecoration &&
        (w.decoration as ShapeDecoration).shape is StadiumBorder,
  );
  List<Rect> rects(WidgetTester t) => [
    for (final e in capsules().evaluate()) t.getRect(find.byWidget(e.widget)),
  ]..sort((a, b) => a.left.compareTo(b.left));
  double child(WidgetTester t) => t.getTopLeft(find.text('Chloe')).dx;
  void lefts(WidgetTester t, List<double> want) {
    final got = rects(t).map((r) => r.left).toList();
    expect(got.length, want.length);
    for (final (i, w) in want.indexed) {
      expect(got[i], moreOrLessEquals(w, epsilon: .05));
    }
  }

  Future<void> drag(
    WidgetTester t,
    double dx, {
    bool up = true,
    int steps = 20,
  }) async {
    final g = await t.startGesture(const Offset(220, 344));
    for (var i = 0; i < steps; i++) {
      await g.moveBy(Offset(dx / steps, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    // A finger that rests before it lifts leaves no fling.
    await t.pump(const Duration(milliseconds: 300));
    if (up) {
      await g.up();
      await t.pumpAndSettle();
    }
  }

  testWidgets(
    'opens as far as its actions: 60 by 42, 10 apart and 10 from the edge, in the middle of the row',
    (t) async {
      await show(t);
      expect(capsules(), findsNothing);
      await drag(t, -170);
      final r = rects(t);
      lefts(t, [230, 300, 370]);
      for (final c in r) {
        expect(c.width, moreOrLessEquals(60, epsilon: .05));
        expect(c.height, moreOrLessEquals(42.66, epsilon: .05));
        // The test font's line is 16 high, Apple's 15.67.
        expect(c.top, moreOrLessEquals(308.67 + 4, epsilon: .2));
      }
      expect(child(t), moreOrLessEquals(20 - 220, epsilon: .01));
      expect(swiped, [true]);
    },
  );

  testWidgets(
    'a side opens as far as its own actions: one at the start opens 80',
    (t) async {
      await show(t, start: ['Read']);
      await drag(t, 140);
      lefts(t, [10]);
      expect(child(t), moreOrLessEquals(20 + 80, epsilon: .01));
    },
  );

  testWidgets('let go 30 points out, the row opens; before, it closes', (
    t,
  ) async {
    await show(t);
    await drag(t, -25);
    expect(child(t), moreOrLessEquals(20, epsilon: .05));
    await drag(t, -35);
    expect(child(t), moreOrLessEquals(20 - 220, epsilon: .01));
  });

  testWidgets(
    'pulled past its rest the edge action stretches after the card and the others fade; pulled back and let go, the row stays open',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(220, 344));
      for (var i = 0; i < 30; i++) {
        await g.moveBy(const Offset(-10, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 400));
      final r = rects(t);
      // The card's edge at 140: More 10 after it, Flag 80, Bin from 150 after it to 10 short of the row's.
      final want = [(150.0, 210.0), (220.0, 280.0), (290.0, 430.0)];
      for (final (i, (l, rr)) in want.indexed) {
        expect(r[i].left, moreOrLessEquals(l, epsilon: .05));
        expect(r[i].right, moreOrLessEquals(rr, epsilon: .05));
      }
      final faded = [
        for (final e in find.byType(Opacity).evaluate())
          (e.widget as Opacity).opacity,
      ];
      expect(faded.where((o) => (o - .5).abs() < .01).length, 2);
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(10, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 400));
      await g.up();
      await t.pumpAndSettle();
      lefts(t, [230, 300, 370]);
      expect(ran, isEmpty);
    },
  );

  testWidgets(
    'a swipe across most of the row runs the action at its edge; a destructive one leaves at once',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(400, 344));
      for (var i = 0; i < 20; i++) {
        await g.moveBy(const Offset(-19, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      // The finger rests: no fling carries the row.
      await t.pump(const Duration(milliseconds: 300));
      await g.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 80));
      // Gone within .08 s, the action run as the spring settles.
      expect(child(t), lessThan(20 - 439));
      await t.pump(const Duration(milliseconds: 120));
      expect(ran, ['Bin']);
    },
  );

  // Apple's full swipe: down at 425, 400 points to the left at 1,500 a second, a rest, let go.
  Future<TestGesture> full(WidgetTester t) async {
    final g = await t.startGesture(const Offset(425, 344));
    var at = Duration.zero;
    const frame = Duration(microseconds: 16667);
    await t.pump(const Duration(milliseconds: 50));
    for (var i = 1; i <= 16; i++) {
      at += frame;
      await g.moveTo(Offset(425 - 25.0 * i, 344), timeStamp: at);
      await t.pump(frame);
    }
    for (var i = 0; i < 3; i++) {
      at += frame;
      await g.moveTo(const Offset(25, 344), timeStamp: at);
      await t.pump(frame);
    }
    return g;
  }

  testWidgets(
    'a destructive full swipe runs its action as the card goes out of sight, once',
    (t) async {
      await show(t);
      final g = await full(t);
      await g.up();
      // Apple's card is gone three frames after it starts to move, and the rows beneath move the frame after. Ours waited for the spring to
      // settle to a thousandth of a point: ten frames.
      var frames = 0;
      while (ran.isEmpty && frames < 20) {
        await t.pump(const Duration(microseconds: 16667));
        frames++;
      }
      expect(
        frames,
        lessThanOrEqualTo(5),
        reason: 'ran on frame $frames after letting go',
      );
      expect(
        child(t) - 20 + 440,
        lessThan(1),
        reason: 'less than a point of the card shows',
      );
      await t.pumpAndSettle();
      expect(ran, ['Bin'], reason: 'and not again when the spring settles');
    },
  );

  testWidgets('a full swipe held all the way off runs nothing until let go', (
    t,
  ) async {
    await show(t);
    final g = await t.startGesture(const Offset(430, 344));
    for (var i = 0; i < 24; i++) {
      await g.moveBy(const Offset(-20, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 200));
    expect(child(t) - 20 + 440, lessThan(1));
    expect(ran, isEmpty);
    await g.up();
    await t.pump();
    await t.pump();
    expect(ran, ['Bin']);
    await t.pumpAndSettle();
    expect(ran, ['Bin']);
  });

  testWidgets('with Reduce Motion a full swipe runs its action once, at once', (
    t,
  ) async {
    await show(t, calm: true);
    final g = await full(t);
    await g.up();
    await t.pump();
    await t.pump();
    expect(ran, ['Bin']);
    await t.pumpAndSettle();
    expect(ran, ['Bin']);
  });

  testWidgets(
    'a tap closes the open row: its actions shrink at once, then the card goes (8.67)',
    (t) async {
      await show(t);
      await drag(t, -170);
      await t.tapAt(const Offset(100, 344));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final shown = [
        for (final e in capsules().evaluate())
          MatrixUtils.transformRect(
            t
                .renderObject<RenderBox>(find.byWidget(e.widget))
                .getTransformTo(null),
            Offset.zero & t.getSize(find.byWidget(e.widget)),
          ),
      ];
      expect(shown, hasLength(3));
      for (final c in shown) {
        expect(c.width, inExclusiveRange(0, 50));
      }
      await t.pumpAndSettle();
      expect(capsules(), findsNothing);
      expect(child(t), moreOrLessEquals(20, epsilon: .05));
      expect(swiped, [true, false]);
      expect(ran, isEmpty);
    },
  );

  testWidgets(
    'a quick swipe shows an action small and already strong: it clears with the card, its size springs after',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(380, 344));
      List<(double, double)> seen() => [
        for (final e in capsules().evaluate())
          (
            MatrixUtils.transformRect(
              t
                  .renderObject<RenderBox>(find.byWidget(e.widget))
                  .getTransformTo(null),
              Offset.zero & t.getSize(find.byWidget(e.widget)),
            ).width,
            t
                .widget<Opacity>(
                  find
                      .ancestor(
                        of: find.byWidget(e.widget),
                        matching: find.byType(Opacity),
                      )
                      .first,
                )
                .opacity,
          ),
      ];
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(-20, 0));
        await t.pump(const Duration(milliseconds: 8));
      }
      final (wide, opacity) = seen().single;
      expect(wide, lessThan(30), reason: 'still growing');
      expect(
        opacity,
        greaterThan(.9),
        reason: 'Apple: 12 points wide at .68 of its red, 23 at .92',
      );
      await g.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'an action grows and clears as the row uncovers it; let go, they grow to their capsules together',
    (t) async {
      await show(t);
      final g = await t.startGesture(const Offset(220, 344));
      for (var i = 0; i < 11; i++) {
        await g.moveBy(const Offset(-5, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(seconds: 1));
      List<Size> seen() => [
        for (final e in capsules().evaluate())
          MatrixUtils.transformRect(
            t
                .renderObject<RenderBox>(find.byWidget(e.widget))
                .getTransformTo(null),
            Offset.zero & t.getSize(find.byWidget(e.widget)),
          ).size,
      ];
      // Held 55 out: Bin small, 22.5 by 15.75 and as faint, the others not yet there (Apple: 22.7 by 16, 39 % of its red).
      final held = seen().single;
      expect(held.width, moreOrLessEquals(22.5, epsilon: .3));
      expect(held.height, moreOrLessEquals(15.75, epsilon: .3));
      expect(
        t
            .widget<Opacity>(
              find
                  .ancestor(of: capsules(), matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        moreOrLessEquals(.375, epsilon: .01),
      );
      await g.up();
      var most = 0.0;
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 16));
        for (final s in seen()) {
          if (s.width > most) most = s.width;
        }
      }
      expect(most, inInclusiveRange(60, 61.5));
      await t.pumpAndSettle();
      final open = seen();
      expect(open, hasLength(3));
      for (final s in open) {
        expect(s.width, moreOrLessEquals(60, epsilon: .3));
        expect(s.height, moreOrLessEquals(42.66, epsilon: .3));
      }
    },
  );

  testWidgets(
    'at the accessibility sizes the actions are circles of 50, 10 apart',
    (t) async {
      await show(t, text: 33 / 17, end: const ['A', 'B', 'C']);
      await drag(t, -170);
      final r = rects(t);
      lefts(t, [260, 320, 380]);
      for (final c in r) {
        expect(c.width, moreOrLessEquals(50, epsilon: .05));
        expect(c.height, moreOrLessEquals(50, epsilon: .05));
      }
      expect(child(t), moreOrLessEquals(20 - 190, epsilon: .01));
    },
  );

  testWidgets(
    'right to left the end lies on the left: a swipe to the right shows its actions there',
    (t) async {
      await show(t, way: TextDirection.rtl);
      await drag(t, 170);
      lefts(t, [10, 80, 150]);
      // Bin, at the edge, on the left.
      expect(
        t.getCenter(find.text('Bin')).dx,
        moreOrLessEquals(40, epsilon: .05),
      );
    },
  );

  testWidgets('a screen reader gets the actions on the row', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    final node = t.getSemantics(find.text('Chloe'));
    final labels = [
      for (final a
          in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
        CustomSemanticsAction.getAction(a)?.label,
    ];
    expect(labels, containsAll(['Bin', 'Flag', 'More']));
    handle.dispose();
  });

  group('GlassPageDots', () {
    Future<List<int>> dots(
      WidgetTester t, {
      int count = 5,
      int page = 1,
      GlassPageDotsBackground background = GlassPageDotsBackground.automatic,
      TextDirection way = TextDirection.ltr,
      bool autofocus = false,
      double pixels = 3,
    }) async {
      final turned = <int>[];
      var at = page;
      await t.pumpWidget(
        Directionality(
          textDirection: way,
          child: MediaQuery(
            data: MediaQueryData(
              size: const Size(440, 956),
              devicePixelRatio: pixels,
            ),
            child: StatefulBuilder(
              builder: (context, set) => Align(
                alignment: Alignment.topLeft,
                child: GlassPageDots(
                  count: count,
                  index: at,
                  background: background,
                  autofocus: autofocus,
                  onChanged: (p) => set(() {
                    turned.add(p);
                    at = p;
                  }),
                ),
              ),
            ),
          ),
        ),
      );
      return turned;
    }

    // The dots' lower layers, which show a dot's size and the colour of the other pages' dots; [colorOf] reads the layer over it too.
    Finder round() => find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is ShapeDecoration &&
          (w.decoration as ShapeDecoration).shape is CircleBorder &&
          w.child is! DecoratedBox &&
          w.child != null,
    );
    List<Rect> rects(WidgetTester t) =>
        [for (final e in round().evaluate()) t.getRect(find.byWidget(e.widget))]
            .where((r) => r.width > .01)
            .toList()
          ..sort((a, b) => a.left.compareTo(b.left));
    Color colorOf(WidgetTester t, int i) {
      final all =
          round()
              .evaluate()
              .where((e) => t.getRect(find.byWidget(e.widget)).width > .01)
              .toList()
            ..sort(
              (a, b) => t
                  .getRect(find.byWidget(a.widget))
                  .left
                  .compareTo(t.getRect(find.byWidget(b.widget)).left),
            );
      final over =
          ((find
                              .descendant(
                                of: find.byWidget(all[i].widget),
                                matching: find.byType(DecoratedBox),
                              )
                              .evaluate()
                              .first
                              .widget
                          as DecoratedBox)
                      .decoration
                  as ShapeDecoration)
              .color!;
      return over.a == 1
          ? over
          : ((all[i].widget as DecoratedBox).decoration as ShapeDecoration)
                .color!;
    }

    bool platter(WidgetTester t) =>
        find.byType(BackdropFilter).evaluate().isNotEmpty;

    testWidgets('five dots of 8, 17.67 apart, in a capsule 108.33 by 25.67', (
      t,
    ) async {
      await dots(t);
      expect(
        t.getSize(find.byType(GlassPageDots)).width,
        moreOrLessEquals(108.33, epsilon: .01),
      );
      expect(
        t.getSize(find.byType(GlassPageDots)).height,
        moreOrLessEquals(25.67, epsilon: .01),
      );
      final r = rects(t);
      expect(r.map((e) => e.width), everyElement(moreOrLessEquals(8)));
      expect(r.map((e) => e.center.dx).toList(), [
        for (var i = 0; i < 5; i++)
          moreOrLessEquals(10 + 53 / 6 + i * 53 / 3, epsilon: .01),
      ]);
      expect(colorOf(t, 1), const Color(0xFFFFFFFF));
      expect(colorOf(t, 0), const Color(0x73FFFFFF));
      expect(platter(t), isFalse);
    });

    testWidgets(
      'with two pixels a point, as an iPad has, 18 apart and 26 high',
      (t) async {
        await dots(t, pixels: 2);
        expect(t.getSize(find.byType(GlassPageDots)), const Size(110, 26));
        expect(rects(t).map((e) => e.center.dx), [19, 37, 55, 73, 91]);
      },
    );

    testWidgets(
      'thirty pages show eight, shrinking at the ends with more beyond',
      (t) async {
        await dots(t, count: 30, page: 12);
        expect(rects(t).map((e) => e.width).toList(), [
          for (final w in <double>[11 / 3, 6, 8, 8, 8, 8, 6, 11 / 3])
            moreOrLessEquals(w, epsilon: .01),
        ]);
        expect(colorOf(t, 5), const Color(0xFFFFFFFF));
        await dots(t, count: 12, page: 0);
        await t.pumpAndSettle();
        expect(rects(t).map((e) => e.width).toList(), [
          for (final w in <double>[8, 8, 8, 8, 8, 8, 6, 11 / 3])
            moreOrLessEquals(w, epsilon: .01),
        ]);
      },
    );

    testWidgets('the row moves along a place at a time as the pages turn', (
      t,
    ) async {
      await dots(t, count: 12, page: 0);
      for (var i = 0; i < 6; i++) {
        await t.tapAt(const Offset(150, 12));
        await t.pumpAndSettle();
      }
      expect(rects(t).map((e) => e.width).toList(), [
        for (final w in <double>[11 / 3, 6, 8, 8, 8, 8, 6, 11 / 3])
          moreOrLessEquals(w, epsilon: .01),
      ]);
      expect(colorOf(t, 5), const Color(0xFFFFFFFF));
    });

    testWidgets(
      'a tap turns one page towards its side, mirrored right to left',
      (t) async {
        var turned = await dots(t);
        await t.tapAt(const Offset(90, 12));
        await t.pump();
        await t.tapAt(const Offset(20, 12));
        expect(turned, [2, 1]);
        turned = await dots(t, way: TextDirection.rtl);
        await t.tapAt(const Offset(90, 12));
        expect(turned, [0]);
      },
    );

    testWidgets(
      'held, the platter comes; dragged, one page for each dot passed; let go, it goes',
      (t) async {
        final turned = await dots(t);
        final g = await t.startGesture(const Offset(36.67, 12));
        await t.pump(const Duration(milliseconds: 100));
        expect(platter(t), isFalse);
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 150));
        expect(platter(t), isTrue);
        expect(colorOf(t, 0), const Color(0x40000000));
        for (var i = 0; i < 20; i++) {
          await g.moveBy(const Offset(2, 0));
          await t.pump(const Duration(milliseconds: 25));
        }
        expect(turned, [2, 3]);
        await g.up();
        await t.pumpAndSettle();
        expect(platter(t), isFalse);
      },
    );

    testWidgets('a quick drag scrubs too', (t) async {
      final turned = await dots(t);
      await t.dragFrom(const Offset(36.67, 12), const Offset(-30, 0));
      await t.pumpAndSettle();
      expect(turned, [0]);
    });

    testWidgets('prominent always shows the platter, minimal never', (t) async {
      await dots(t, background: GlassPageDotsBackground.prominent);
      expect(platter(t), isTrue);
      await dots(t, background: GlassPageDotsBackground.minimal);
      await t.pumpAndSettle();
      final g = await t.startGesture(const Offset(36.67, 12));
      await t.pump(const Duration(milliseconds: 300));
      expect(platter(t), isFalse);
      await g.up();
    });

    testWidgets('a screen reader reads the position and turns it', (t) async {
      final h = t.ensureSemantics();
      final turned = await dots(t);
      final node = t.getSemantics(find.byType(GlassPageDots));
      expect(node.value, '2 of 5');
      expect(node.increasedValue, '3 of 5');
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await t.pump();
      expect(turned, [2]);
      h.dispose();
    });

    testWidgets('the arrow keys turn the pages', (t) async {
      final turned = await dots(t, autofocus: true);
      await t.pump();
      for (final key in [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
      ]) {
        await t.sendKeyEvent(key);
        await t.pump();
      }
      expect(turned, [2, 3, 2]);
    });
  });

  group('GlassRefreshControl', () {
    Future<
      (
        ScrollController,
        List<Completer<void>>,
        GlobalKey<GlassRefreshControlState>,
      )
    >
    list(
      WidgetTester t, {
      int rows = 30,
      (
        ScrollController,
        List<Completer<void>>,
        GlobalKey<GlassRefreshControlState>,
      )?
      again,
    }) async {
      final (scroll, runs, key) =
          again ??
          (
            ScrollController(),
            <Completer<void>>[],
            GlobalKey<GlassRefreshControlState>(),
          );
      if (again == null) addTearDown(scroll.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(440, 956),
              padding: EdgeInsets.only(top: 62),
            ),
            child: GlassRefreshControl(
              key: key,
              edgeOffset: 106,
              onRefresh: () {
                final run = Completer<void>();
                runs.add(run);
                return run.future;
              },
              child: ListView(
                controller: scroll,
                physics: const GlassBouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                children: [
                  for (var i = 0; i < rows; i++)
                    SizedBox(height: 70, child: Text('Row $i')),
                ],
              ),
            ),
          ),
        ),
      );
      return (scroll, runs, key);
    }

    // While it refreshes the spinner turns, so nothing settles.
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    Future<TestGesture> pull(WidgetTester t, double by) async {
      final g = await t.startGesture(const Offset(220, 330));
      for (var moved = 0.0; moved < by; moved += 10) {
        await g.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 16));
      }
      return g;
    }

    testWidgets(
      'a pull past 335 points of finger refreshes and holds the list 60 down till it is done',
      (t) async {
        final (scroll, runs, _) = await list(t);
        final g = await pull(t, 360);
        expect(runs, hasLength(1));
        await g.up();
        await settle(t);
        expect(scroll.offset, moreOrLessEquals(-60, epsilon: .01));
        runs.single.complete();
        await t.pumpAndSettle();
        expect(scroll.offset, 0);
      },
    );

    testWidgets('a shorter pull goes back without refreshing', (t) async {
      final (scroll, runs, _) = await list(t);
      final g = await pull(t, 150);
      await g.up();
      await t.pumpAndSettle();
      expect(runs, isEmpty);
      expect(scroll.offset, 0);
    });

    testWidgets('new rows while it refreshes leave the list where it is', (
      t,
    ) async {
      final made = await list(t);
      final (scroll, runs, key) = made;
      unawaited(key.currentState!.refresh());
      await settle(t);
      expect(scroll.offset, moreOrLessEquals(-60, epsilon: .01));
      await list(t, rows: 40, again: made);
      await settle(t);
      expect(scroll.offset, moreOrLessEquals(-60, epsilon: .01));
      runs.single.complete();
      await t.pumpAndSettle();
      expect(scroll.offset, 0);
    });

    testWidgets('let go while it refreshes, it comes back to the hold', (
      t,
    ) async {
      final (scroll, runs, key) = await list(t);
      unawaited(key.currentState!.refresh());
      await settle(t);
      final g = await pull(t, 100);
      await g.up();
      await settle(t);
      expect(scroll.offset, moreOrLessEquals(-60, epsilon: .01));
      runs.single.complete();
      await t.pumpAndSettle();
    });

    testWidgets('a screen reader can refresh', (t) async {
      final h = t.ensureSemantics();
      final (_, runs, _) = await list(t);
      final node = t.getSemantics(find.byType(GlassRefreshControl));
      final refresh = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Refresh'),
      );
      node.owner!.performAction(node.id, SemanticsAction.customAction, refresh);
      await t.pump();
      expect(runs, hasLength(1));
      runs.single.complete();
      await t.pumpAndSettle();
      h.dispose();
    });

    testWidgets('a large title comes down with the list', (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(440, 956),
              padding: EdgeInsets.only(top: 62),
            ),
            child: Stack(
              children: [
                ListView(
                  controller: scroll,
                  physics: const GlassBouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.only(top: 168),
                  children: [
                    for (var i = 0; i < 30; i++) const SizedBox(height: 70),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: GlassNavigationBar(
                    title: const Text('Inbox'),
                    large: true,
                    controller: scroll,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      // The large one of the two titles, the lower.
      final large = find
          .text('Inbox')
          .at(
            t.getTopLeft(find.text('Inbox').first).dy >
                    t.getTopLeft(find.text('Inbox').last).dy
                ? 0
                : 1,
          );
      final rest = t.getTopLeft(large).dy;
      final g = await pull(t, 200);
      expect(
        t.getTopLeft(large).dy - rest,
        moreOrLessEquals(-scroll.offset, epsilon: .01),
      );
      expect(-scroll.offset, greaterThan(50));
      await g.up();
      await t.pumpAndSettle();
    });
  });
}
