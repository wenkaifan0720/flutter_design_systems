import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Rows of any height, and a controller that goes to one of them: the row is in its place in the very frame, and nothing moves after it.
void main() {
  const screen = Size(400, 800);
  final r = math.Random(3);
  final heights = List.generate(3000, (_) => 30.0 + r.nextInt(120));
  var built = 0;
  late RawListController rows;
  late ScrollController scroll;

  setUp(() {
    built = 0;
    rows = RawListController();
    scroll = ScrollController();
  });
  tearDown(() {
    rows.dispose();
    scroll.dispose();
  });

  void size(WidgetTester t) {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = screen;
    addTearDown(t.view.reset);
  }

  Widget row(
    String name,
    double extent, {
    Axis axis = Axis.vertical,
    Key? key,
  }) => Builder(
    key: key,
    builder: (context) {
      built++;
      return SizedBox(
        height: axis == Axis.vertical ? extent : null,
        width: axis == Axis.horizontal ? extent : null,
        child: Text(name),
      );
    },
  );

  Widget app(
    Widget child, {
    EdgeInsets padding = EdgeInsets.zero,
    bool reduced = false,
    TextDirection direction = TextDirection.ltr,
  }) => Directionality(
    textDirection: direction,
    child: MediaQuery(
      data: MediaQueryData(
        size: screen,
        padding: padding,
        disableAnimations: reduced,
      ),
      child: child,
    ),
  );

  // The list, with [before] and [after] in the same scroll view.
  Widget view({
    int count = 3000,
    bool reverse = false,
    Axis axis = Axis.vertical,
    List<Widget> before = const [],
    List<Widget> after = const [],
    bool shrinkWrap = false,
  }) => CustomScrollView(
    controller: scroll,
    reverse: reverse,
    scrollDirection: axis,
    shrinkWrap: shrinkWrap,
    slivers: [
      ...before,
      RawSliverList.builder(
        controller: rows,
        itemCount: count,
        itemBuilder: (context, i) => row('$i', heights[i], axis: axis),
      ),
      ...after,
    ],
  );

  Rect rectOf(WidgetTester t, int i) => t.getRect(
    find.ancestor(of: find.text('$i'), matching: find.byType(SizedBox)).first,
  );

  // Nothing moves any more, and no frame is asked for.
  Future<void> expectStill(WidgetTester t, int i) async {
    final at = rectOf(t, i);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(rectOf(t, i), at, reason: 'row $i moved on');
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'after row $i');
    expect(scroll.position.outOfRange, isFalse);
  }

  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  Matcher near(double value) => moreOrLessEquals(value, epsilon: .01);

  for (final reverse in [false, true]) {
    final how = reverse ? ', in a list that is reversed' : '';
    testWidgets('a row goes to the top, the middle or the bottom$how', (
      t,
    ) async {
      size(t);
      await t.pumpWidget(
        app(
          view(reverse: reverse),
          padding: const EdgeInsets.only(top: 60, bottom: 20),
        ),
      );
      for (final to in [1700, 1690, 2500, 40, 1000, 12, 1712]) {
        for (final alignment in [null, 0.0, .5, 1.0, .25]) {
          built = 0;
          unawaited(rows.show(to, alignment: alignment));
          await t.pump();
          final at = rectOf(t, to), h = heights[to], a = alignment ?? 0;
          expect(
            at.top,
            near(60 + a * (800 - 80 - h)),
            reason: '$to at $alignment',
          );
          expect(built, lessThan(40));
          await expectStill(t, to);
        }
        // For the next one to be out of sight.
        unawaited(rows.show(to, alignment: 0));
        await t.pump();
      }
    }, variant: phones);

    testWidgets('near the ends it goes as far as it can$how', (t) async {
      size(t);
      await t.pumpWidget(app(view(reverse: reverse)));
      for (final to in [2999, 0, 2996, 2, 2999, 2990, 1]) {
        unawaited(rows.show(to));
        await t.pump();
        final at = rectOf(t, to);
        expect(at.top, greaterThanOrEqualTo(-.01), reason: '$to');
        expect(at.bottom, lessThanOrEqualTo(800.01), reason: '$to');
        if (at.top > .01) {
          expect(
            reverse
                ? scroll.position.extentBefore
                : scroll.position.extentAfter,
            near(0),
            reason: '$to',
          );
        }
        await expectStill(t, to);
      }
    }, variant: phones);

    testWidgets('the list opens at a row$how', (t) async {
      size(t);
      for (final (to, alignment) in [
        (1200, 0.0),
        (1200, .5),
        (4, reverse ? .9 : .1),
      ]) {
        rows.dispose();
        rows = RawListController(initialIndex: to, initialAlignment: alignment);
        await t.pumpWidget(const SizedBox());
        built = 0;
        await t.pumpWidget(
          app(view(reverse: reverse), padding: const EdgeInsets.only(top: 60)),
        );
        expect(
          rectOf(t, to).top,
          near(60 + alignment * (740 - heights[to])),
          reason: '$to at $alignment',
        );
        expect(built, lessThan(60));
        await expectStill(t, to);
      }
    }, variant: phones);
  }

  testWidgets('it opens at the last row, before what comes after the list', (
    t,
  ) async {
    size(t);
    rows.dispose();
    rows = RawListController(initialIndex: 2999);
    await t.pumpWidget(
      app(view(after: [const SliverToBoxAdapter(child: SizedBox(height: 90))])),
    );
    await t.pump();
    expect(rectOf(t, 2999).bottom, near(710));
    await expectStill(t, 2999);
  }, variant: phones);

  testWidgets('a scroll view that has kept its place opens there', (t) async {
    size(t);
    final kept = PageStorageBucket();
    Widget page({required bool isThere}) => app(
      PageStorage(
        bucket: kept,
        child: isThere
            ? CustomScrollView(
                key: const PageStorageKey('list'),
                slivers: [
                  RawSliverList.builder(
                    controller: rows,
                    itemCount: 300,
                    itemBuilder: (context, i) => row('$i', 50),
                  ),
                ],
              )
            : const SizedBox(),
      ),
    );
    rows.dispose();
    rows = RawListController(initialIndex: 100);
    await t.pumpWidget(page(isThere: true));
    expect(rectOf(t, 100).top, 0);
    unawaited(rows.show(200));
    await t.pump();
    await t.pumpWidget(page(isThere: false));
    rows.dispose();
    rows = RawListController(initialIndex: 100);
    await t.pumpWidget(page(isThere: true));
    expect(rows.firstVisible, isNot(100));
    expect(find.text('100'), findsNothing);
  });

  testWidgets('a row in sight stays, unless it is told where to stand', (
    t,
  ) async {
    size(t);
    await t.pumpWidget(app(view()));
    unawaited(rows.show(500));
    await t.pump();
    final at = rectOf(t, 503);
    final state = t.element(find.text('503'));
    unawaited(rows.show(503));
    await t.pump();
    expect(rectOf(t, 503), at);
    unawaited(rows.show(503, alignment: 0));
    await t.pump();
    expect(rectOf(t, 503).top, near(0));
    expect(t.element(find.text('503')), state, reason: 'it was built anew');
  });

  testWidgets('a row that is as high as two screens shows its beginning', (
    t,
  ) async {
    size(t);
    await t.pumpWidget(
      app(
        CustomScrollView(
          controller: scroll,
          slivers: [
            RawSliverList.builder(
              controller: rows,
              itemCount: 100,
              itemBuilder: (context, i) => row('$i', i == 50 ? 1700 : 80),
            ),
          ],
        ),
      ),
    );
    unawaited(rows.show(50));
    await t.pump();
    expect(rectOf(t, 50).top, near(0));
    // Somewhere in the middle of it, it is in sight.
    scroll.jumpTo(scroll.offset + 300);
    await t.pump();
    unawaited(rows.show(50));
    await t.pump();
    expect(rectOf(t, 50).top, near(-300));
  });

  testWidgets('it moves there in time, and stops where it is to', (t) async {
    size(t);
    await t.pumpWidget(app(view(), padding: const EdgeInsets.only(top: 60)));
    for (final (to, alignment) in [
      (9, null),
      (30, .5),
      (1800, null),
      (1785, 0.0),
      (20, 1.0),
      (2999, null),
      (0, null),
    ]) {
      built = 0;
      var isDone = false;
      unawaited(
        rows
            .show(
              to,
              alignment: alignment,
              duration: const Duration(milliseconds: 300),
            )
            .then((_) => isDone = true),
      );
      await t.pump();
      final way = <double>[];
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
        if (find.text('$to').evaluate().isNotEmpty) {
          way.add(rectOf(t, to).top);
        }
      }
      expect(isDone, isTrue, reason: '$to');
      expect(built, lessThan(110), reason: '$to');
      final h = heights[to];
      if (to != 2999 && to != 0) {
        expect(
          way.last,
          near(60 + (alignment ?? 0) * (740 - h)),
          reason: '$to',
        );
      }
      // All the way in one direction.
      final steps = [for (var i = 1; i < way.length; i++) way[i] - way[i - 1]];
      expect(
        steps.every((s) => s >= -.01) || steps.every((s) => s <= .01),
        isTrue,
        reason: '$to: $steps',
      );
      expect(
        steps.where((s) => s != 0).length,
        greaterThan(4),
        reason: '$to was there too soon',
      );
      await expectStill(t, to);
    }
  }, variant: phones);

  testWidgets('a finger stops it on its way', (t) async {
    size(t);
    await t.pumpWidget(app(view()));
    var isDone = false;
    unawaited(
      rows
          .show(1500, duration: const Duration(seconds: 1))
          .then((_) => isDone = true),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    final finger = await t.startGesture(const Offset(200, 400));
    await t.pump();
    expect(isDone, isTrue);
    final at = scroll.offset;
    await t.pump(const Duration(milliseconds: 300));
    expect(scroll.offset, at);
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('with Reduce Motion it is there at once', (t) async {
    size(t);
    await t.pumpWidget(app(view(), reduced: true));
    unawaited(rows.show(1500, duration: const Duration(seconds: 1)));
    await t.pump();
    expect(rectOf(t, 1500).top, near(0));
    await expectStill(t, 1500);
  });

  testWidgets('it knows the rows in sight', (t) async {
    size(t);
    Widget list({double bar = 0}) => app(
      RawScrollPadding(
        padding: EdgeInsets.only(top: bar),
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: bar)),
            RawSliverList.builder(
              controller: rows,
              itemCount: 200,
              itemBuilder: (context, i) => row('$i', 100),
            ),
          ],
        ),
      ),
    );
    final told = <(int?, int?)>[];
    rows.addListener(() => told.add((rows.firstVisible, rows.lastVisible)));
    expect(rows.firstVisible, isNull);
    await t.pumpWidget(list());
    expect(told, [(0, 7)]);
    scroll.jumpTo(50);
    await t.pump();
    expect(told.last, (0, 8));
    scroll.jumpTo(60);
    await t.pump();
    expect(told, hasLength(2), reason: 'the same rows are in sight');
    unawaited(rows.show(120, alignment: 1));
    await t.pump();
    expect(told.last, (113, 120));
    await t.pumpWidget(list(bar: 250));
    unawaited(rows.show(120));
    await t.pump();
    unawaited(rows.show(20));
    await t.pump();
    expect(rectOf(t, 20).top, near(250));
    expect(told.last, (20, 25), reason: 'less what is under the bar');
    await t.pumpWidget(const SizedBox());
    expect(told.last, (null, null));
  });

  testWidgets('a pinned header covers no row that is shown', (t) async {
    size(t);
    await t.pumpWidget(
      app(
        view(
          before: [
            const SliverPersistentHeader(pinned: true, delegate: _Bar(200, 70)),
            const SliverToBoxAdapter(child: SizedBox(height: 300)),
          ],
          after: [const SliverToBoxAdapter(child: SizedBox(height: 120))],
        ),
      ),
    );
    for (final to in [1500, 1490, 3, 2000]) {
      unawaited(rows.show(to, alignment: 0));
      await t.pump();
      expect(rectOf(t, to).top, near(70), reason: '$to');
      expect(rows.firstVisible, to);
      await expectStill(t, to);
      unawaited(rows.show(to, alignment: .5));
      await t.pump();
      expect(rectOf(t, to).center.dy, near(435), reason: '$to');
    }
    unawaited(rows.show(2999));
    await t.pump();
    expect(rectOf(t, 2999).bottom, near(680));
    await expectStill(t, 2999);
  }, variant: phones);

  testWidgets('several lists in one scroll view', (t) async {
    size(t);
    final others = [RawListController(), RawListController()];
    addTearDown(() {
      for (final other in others) {
        other.dispose();
      }
    });
    SliverPadding list(RawListController controller, String name, int count) =>
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          sliver: RawSliverList.builder(
            controller: controller,
            itemCount: count,
            itemBuilder: (context, i) =>
                row('$name$i', heights[i + name.codeUnitAt(0)]),
          ),
        );
    await t.pumpWidget(
      app(
        CustomScrollView(
          controller: scroll,
          slivers: [
            list(rows, 'a', 700),
            list(others[0], 'b', 800),
            list(others[1], 'c', 3),
          ],
        ),
      ),
    );
    Future<void> to(RawListController list, String name, int i) async {
      unawaited(list.show(i));
      await t.pump();
      final at = t.getTopLeft(find.text('$name$i')).dy;
      if (scroll.position.extentAfter > .01) {
        expect(at, near(0), reason: '$name$i');
      } else {
        expect(at, greaterThanOrEqualTo(-.01));
      }
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(t.getTopLeft(find.text('$name$i')).dy, near(at));
      expect(scroll.position.outOfRange, isFalse);
      expect(t.binding.hasScheduledFrame, isFalse);
    }

    await to(others[0], 'b', 400);
    await to(rows, 'a', 300);
    await to(others[1], 'c', 1);
    await to(others[0], 'b', 799);
    await to(rows, 'a', 699);
    await to(others[1], 'c', 2);
    await to(rows, 'a', 0);
    expect(others[0].firstVisible, isNull);
  }, variant: phones);

  testWidgets('sideways, from the left and from the right', (t) async {
    size(t);
    for (final direction in TextDirection.values) {
      for (final reverse in [false, true]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          app(
            view(axis: Axis.horizontal, reverse: reverse),
            direction: direction,
          ),
        );
        for (final to in [800, 790, 1500]) {
          for (final a in [0.0, .5, 1.0]) {
            unawaited(rows.show(to, alignment: a));
            await t.pump();
            final at = rectOf(t, to), rest = 400 - heights[to];
            expect(
              direction == TextDirection.ltr ? at.left : 400 - at.right,
              near(a * rest),
              reason: '$to at $a, $direction, reversed: $reverse',
            );
          }
        }
      }
    }
  });

  testWidgets('in a list that is as high as its rows', (t) async {
    size(t);
    await t.pumpWidget(app(Center(child: view(shrinkWrap: true))));
    unawaited(rows.show(1500));
    await t.pump();
    expect(rectOf(t, 1500).top, near(0));
    expect(built, lessThan(60));
    await t.pumpWidget(app(Center(child: view(count: 3, shrinkWrap: true))));
    await t.pump();
    expect(t.getSize(find.byType(CustomScrollView)).height, lessThan(500));
  });

  testWidgets('a row that was added in the same moment', (t) async {
    size(t);
    await t.pumpWidget(app(view(count: 1000)));
    unawaited(rows.show(1000));
    await t.pumpWidget(app(view(count: 1001)));
    expect(rectOf(t, 1000).bottom, near(800));
    unawaited(rows.show(5000));
    await t.pump();
    expect(rectOf(t, 1000).bottom, near(800), reason: 'the last one');
    await expectStill(t, 1000);
    unawaited(rows.show(1000));
    await t.pumpWidget(app(view(count: 400)));
    expect(rectOf(t, 399).bottom, near(800));
    await t.pumpWidget(app(view(count: 0)));
    unawaited(rows.show(3));
    await t.pump();
    expect(rows.firstVisible, isNull);
  });

  // Rows with names, that come and go and get other heights.
  Widget named(
    List<(String, double)> names, {
    bool reverse = false,
    bool keyed = true,
  }) => app(
    CustomScrollView(
      controller: scroll,
      reverse: reverse,
      slivers: [
        RawSliverList.builder(
          controller: rows,
          itemCount: names.length,
          findChildIndexCallback: keyed
              ? (key) {
                  final at = names.indexWhere(
                    (n) => n.$1 == (key as ValueKey<String>).value,
                  );
                  return at < 0 ? null : at;
                }
              : null,
          itemBuilder: (context, i) => row(
            names[i].$1,
            names[i].$2,
            key: keyed ? ValueKey(names[i].$1) : null,
          ),
        ),
      ],
    ),
  );

  for (final reverse in [false, true]) {
    final how = reverse ? ', in a list that is reversed' : '';
    testWidgets('rows that come and go before it move nothing$how', (t) async {
      size(t);
      var names = [for (var i = 0; i < 400; i++) ('m$i', heights[i])];
      await t.pumpWidget(named(names, reverse: reverse));
      // At the beginning the new row is shown.
      names = [('new', 64), ...names];
      await t.pumpWidget(named(names, reverse: reverse));
      expect(find.text('new'), findsOneWidget);
      expect(scroll.offset, 0);

      for (final at in [3, 40, 200]) {
        unawaited(rows.show(at, alignment: reverse ? 1 : 0));
        await t.pump();
        final read = names[rows.firstVisible! + 2].$1,
            was = t.getRect(find.text(read));
        Future<void> expectSame(List<(String, double)> now, String why) async {
          names = now;
          await t.pumpWidget(named(names, reverse: reverse));
          expect(t.getRect(find.text(read)).top, near(was.top), reason: why);
          await t.pump();
          expect(t.getRect(find.text(read)).top, near(was.top), reason: why);
        }

        await expectSame([
          for (var i = 0; i < 7; i++) ('$at new $i', 30.0 + 20 * i),
          ...names,
        ], 'seven more');
        await expectSame(names.sublist(4), 'four less');
        // The very row at the edge goes.
        final edge = rows.firstVisible!;
        await expectSame([
          ...names.take(edge),
          ...names.skip(edge + 1),
        ], 'the first in sight is gone');
        // A row just out of sight gets its picture.
        final out = rows.firstVisible! - 1;
        await expectSame([
          ...names.take(out),
          (names[out].$1, names[out].$2 + 170),
          ...names.skip(out + 1),
        ], 'higher by a picture');
        // And back to the beginning, where all of them are.
        final finger = await t.startGesture(const Offset(200, 400));
        var steps = 0;
        while (scroll.offset > 0 && steps++ < 400) {
          final seen = {
            for (final e in find.byType(Text).evaluate())
              (e.widget as Text).data!: t
                  .getTopLeft(find.byWidget(e.widget))
                  .dy,
          };
          await finger.moveBy(Offset(0, reverse ? -90 : 90));
          await t.pump();
          if (steps < 2 || scroll.offset <= 0) continue;
          for (final e in find.byType(Text).evaluate()) {
            final was = seen[(e.widget as Text).data!];
            if (was == null) continue;
            expect(
              t.getTopLeft(find.byWidget(e.widget)).dy - was,
              near(reverse ? -90 : 90),
              reason: '${(e.widget as Text).data} in step $steps',
            );
          }
        }
        await finger.up();
        await t.pumpAndSettle();
        expect(rows.firstVisible, 0);
        expect(
          t.getRect(find.text(names.first.$1)),
          isA<Rect>(),
          reason: 'the first row is there',
        );
      }
    });

    testWidgets('a row that grows while it is read$how', (t) async {
      size(t);
      var names = [for (var i = 0; i < 40; i++) ('m$i', 300.0)];
      await t.pumpWidget(named(names, reverse: reverse));
      Rect at(String name) => t.getRect(
        find
            .ancestor(of: find.text(name), matching: find.byType(SizedBox))
            .first,
      );
      // At the very beginning, as the last message of a chat comes in.
      names = [('m0', 380), ...names.skip(1)];
      await t.pumpWidget(named(names, reverse: reverse));
      expect(scroll.offset, 0);
      expect(reverse ? at('m0').bottom : at('m0').top, reverse ? 800 : 0);
      // Scrolled to the middle of it, its first line stays.
      scroll.jumpTo(150);
      await t.pump();
      final top = at('m0').top;
      for (final height in [420.0, 500.0, 640.0]) {
        names = [('m0', height), ...names.skip(1)];
        await t.pumpWidget(named(names, reverse: reverse));
        expect(at('m0').top, near(top), reason: 'as high as $height');
        expect(at('m0').height, height);
      }
    });
  }

  testWidgets('a fling goes on through rows never seen', (t) async {
    size(t);
    await t.pumpWidget(app(view()));
    unawaited(rows.show(2000));
    await t.pump();
    await t.fling(find.byType(CustomScrollView), const Offset(0, 300), 3000);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final from = rows.firstVisible!;
    await t.pump(const Duration(milliseconds: 200));
    expect(rows.firstVisible, lessThan(from));
    await t.pumpAndSettle();
    expect(rows.firstVisible, inInclusiveRange(1940, 1998));
  }, variant: phones);

  testWidgets('inside a NestedScrollView, under a head that folds', (t) async {
    size(t);
    final outside = ScrollController();
    addTearDown(outside.dispose);
    await t.pumpWidget(
      app(
        NestedScrollView(
          controller: outside,
          headerSliverBuilder: (context, _) => [
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: const SliverPersistentHeader(
                pinned: true,
                delegate: _Bar(300, 60),
              ),
            ),
          ],
          body: Builder(
            builder: (context) => CustomScrollView(
              slivers: [
                SliverOverlapInjector(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                    context,
                  ),
                ),
                RawSliverList.builder(
                  controller: rows,
                  itemCount: 3000,
                  itemBuilder: (context, i) => row('$i', heights[i]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Future<void> go(int to, double? alignment, {int ms = 0}) async {
      unawaited(
        rows.show(
          to,
          alignment: alignment,
          duration: Duration(milliseconds: ms),
        ),
      );
      await t.pump();
      if (ms > 0) await t.pumpAndSettle();
    }

    expect(rectOf(t, 0).top, near(300));
    expect(rows.firstVisible, 0);
    // In sight: the head stays as it is.
    await go(2, null);
    expect(outside.offset, 0);
    for (final ms in [0, 300]) {
      for (final to in [1700, 1705, 30, 0]) {
        await go(to, 0, ms: ms);
        expect(rectOf(t, to).top, near(60), reason: '$to in $ms ms');
        expect(outside.offset, near(240), reason: 'the head is folded');
        expect(rows.firstVisible, to);
      }
      await go(1700, 1, ms: ms);
      expect(rectOf(t, 1700).bottom, near(800), reason: 'in $ms ms');
      await go(2999, null, ms: ms);
      expect(rectOf(t, 2999).bottom, near(800), reason: 'in $ms ms');
    }
    // A finger opens the head again, and a short way folds it bit by bit.
    for (final (to, alignment) in [(9, 0.0), (11, 1.0)]) {
      await go(0, 0);
      await t.drag(find.byType(NestedScrollView), const Offset(0, 500));
      await t.pumpAndSettle();
      expect(outside.offset, 0);
      await go(to, alignment, ms: 300);
      expect(outside.offset, near(240));
      final at = rectOf(t, to);
      expect(alignment == 0 ? at.top : at.bottom, near(60 + alignment * 740));
      expect(t.binding.hasScheduledFrame, isFalse);
    }
    unawaited(rows.show(0, alignment: 0));
    await t.drag(find.byType(NestedScrollView), const Offset(0, 500));
    await t.pumpAndSettle();
    unawaited(
      rows.show(9, alignment: 0, duration: const Duration(milliseconds: 300)),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(outside.offset, inExclusiveRange(20, 220));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a tab that comes back is where it was read', (t) async {
    size(t);
    final bucket = PageStorageBucket();
    var names = [for (var i = 0; i < 2000; i++) ('m$i', heights[i])];
    Widget tab(String name, {bool keyed = true}) => app(
      PageStorage(
        bucket: bucket,
        child: CustomScrollView(
          key: PageStorageKey(name),
          controller: name == 'one' ? scroll : null,
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
            RawSliverList.builder(
              itemCount: 5,
              itemBuilder: (context, i) => row('$name before $i', 50),
            ),
            RawSliverList.builder(
              controller: name == 'one' ? rows : null,
              itemCount: names.length,
              findChildIndexCallback: keyed
                  ? (key) {
                      final at = names.indexWhere(
                        (n) => n.$1 == (key as ValueKey<String>).value,
                      );
                      return at < 0 ? null : at;
                    }
                  : null,
              itemBuilder: (context, i) => row(
                '$name ${names[i].$1}',
                names[i].$2,
                key: keyed ? ValueKey(names[i].$1) : null,
              ),
            ),
          ],
        ),
      ),
    );
    Future<void> leave() async {
      await t.pumpWidget(tab('two'));
      await t.pumpWidget(const SizedBox());
    }

    double top(String name) => t.getRect(find.text('one $name')).top;

    await t.pumpWidget(tab('one'));
    for (final keyed in [true, false]) {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(tab('one', keyed: keyed));
      for (final to in [1400, 3, 300]) {
        unawaited(rows.show(to, alignment: 0));
        await t.pump();
        await t.drag(find.byType(CustomScrollView), const Offset(0, -45));
        await t.pumpAndSettle();
        final read = names[rows.firstVisible! + 1].$1, was = top(read);
        await leave();
        await t.pumpWidget(tab('one', keyed: keyed));
        expect(top(read), near(was), reason: '$to, keyed: $keyed');
        await t.pump();
        expect(top(read), near(was), reason: '$to, keyed: $keyed');
      }
    }
    // Rows came in above in the meantime.
    await t.pumpWidget(tab('one'));
    final read = names[rows.firstVisible! + 1].$1, was = top(read);
    await leave();
    names = [for (var i = 0; i < 40; i++) ('new $i', 70), ...names];
    await t.pumpWidget(tab('one'));
    expect(top(read), near(was));
    // At the beginning, and in the other list.
    for (final at in [0.0, 120.0]) {
      scroll.jumpTo(at);
      await t.pump();
      final was = top('before 2');
      await leave();
      await t.pumpWidget(tab('one'));
      expect(scroll.offset, at);
      expect(top('before 2'), near(was));
    }
  });

  testWidgets('a controller is taken to another list, and out of one', (
    t,
  ) async {
    size(t);
    await t.pumpWidget(
      app(KeyedSubtree(key: const ValueKey(1), child: view())),
    );
    unawaited(rows.show(900));
    await t.pump();
    await t.pumpWidget(
      app(KeyedSubtree(key: const ValueKey(2), child: view(count: 50))),
    );
    await t.pump();
    expect(rows.firstVisible, 0);
    unawaited(rows.show(30));
    await t.pump();
    expect(rectOf(t, 30).top, near(0));
    await t.pumpWidget(const SizedBox());
    // Where the next list is to open.
    unawaited(rows.show(700));
    await t.pump();
    await t.pumpWidget(app(view()));
    expect(rectOf(t, 700).top, near(0));
  });
}

class _Bar extends SliverPersistentHeaderDelegate {
  const _Bar(this.maxExtent, this.minExtent);

  @override
  final double maxExtent;
  @override
  final double minExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => const SizedBox.expand();

  @override
  bool shouldRebuild(_Bar old) => false;
}
