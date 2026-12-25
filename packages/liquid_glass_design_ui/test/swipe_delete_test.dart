import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Delete tapped in an open row: Apple's red action grows over the whole row, on the spring the rows after it move up on, as the row slides
// the rest of the way out before it. The numbers are Apple's, a List with .swipeActions on the iOS 27.2 simulator (list_last_row_apple).
void main() {
  const frame = Duration(microseconds: 16667), wide = 402.0, card = 16.0;
  late List<int> ids;
  late StateSetter change;
  late List<bool> told;
  setUp(() {
    ids = [1, 2, 3, 4];
    told = [];
  });

  Future<void> show(
    WidgetTester t, {
    List<String> actions = const ['Bin'],
    TextDirection way = TextDirection.ltr,
    bool lazy = false,
    bool atStart = false,
    bool still = false,
    double height = 70,
    void Function(int id)? delete,
  }) async {
    t.view
      ..physicalSize = const Size(wide, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget row(int id) {
      final all = [
        for (final name in actions)
          GlassSwipeAction(
            label: name,
            icon: const Icon(IconData(0xe000)),
            destructive: name == 'Bin',
            onPressed: () => name == 'Bin'
                ? (delete ?? (id) => change(() => ids.remove(id)))(id)
                : null,
          ),
      ];
      return GlassSwipeRow(
        key: ValueKey(id),
        startActions: atStart ? all : const [],
        endActions: atStart ? const [] : all,
        onOpenChanged: told.add,
        child: SizedBox(
          height: height,
          child: Center(child: Text('Row $id')),
        ),
      );
    }

    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(wide, 874),
          disableAnimations: still,
        ),
        child: Directionality(
          textDirection: way,
          child: GlassScope(
            child: StatefulBuilder(
              builder: (context, set) {
                change = set;
                return lazy
                    ? CustomScrollView(
                        slivers: [
                          GlassSliverListSection(
                            items: ids,
                            itemBuilder: (context, id) => row(id),
                          ),
                        ],
                      )
                    : GlassList(
                        children: [
                          GlassListSection(
                            children: [for (final id in ids) row(id)],
                          ),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Rect> capsules(WidgetTester t) => [
    for (final e
        in find
            .byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is ShapeDecoration &&
                  (w.decoration as ShapeDecoration).shape is StadiumBorder,
            )
            .evaluate())
      t.getRect(find.byWidget(e.widget)),
  ]..sort((a, b) => a.left.compareTo(b.left));

  Rect row(WidgetTester t, int id) => t.getRect(find.text('Row $id'));

  // Opens row [id] and taps the red action, the one at the row's edge.
  Future<Rect> tapDelete(WidgetTester t, int id, {bool left = true}) async {
    final way = left ? -1.0 : 1.0;
    await t.drag(find.text('Row $id'), Offset(150 * way, 0));
    await t.pumpAndSettle();
    final red = left ? capsules(t).last : capsules(t).first;
    await t.tapAt(red.center);
    await t.pump();
    return red;
  }

  for (final lazy in [false, true]) {
    final kind = lazy
        ? 'a list that builds only its rows on the screen'
        : 'a list section';
    testWidgets("in $kind it grows with the rows' own way, as Apple's", (
      t,
    ) async {
      await show(t, lazy: lazy);
      final words = row(t, 2).left, y = row(t, 2).top, high = row(t, 3).top - y;
      final red = await tapDelete(t, 2);
      expect(red.right, closeTo(wide - card - 10, .1));
      var most = 0.0;
      for (var k = 0; k < 14; k++) {
        await t.pump(frame);
        final gone = 1 - (row(t, 3).top - y) / high, now = capsules(t).single;
        // Its inner side goes from where it was to 10 short of the row's far side: Apple's 26 of 402.
        expect(
          now.left,
          closeTo(lerpDouble(red.left, card + 10, gone)!, .5),
          reason: 'frame $k, $gone of the row gone',
        );
        expect(now.right, closeTo(red.right, .1));
        // The row slides out before it, 10 ahead.
        expect(
          row(t, 2).left - words,
          closeTo(now.left - 10 - (wide - card), .5),
        );
        most = now.width;
      }
      expect(most, greaterThan(320));
      await t.pumpAndSettle();
      expect(capsules(t), isEmpty);
      expect(told, [true, false]);
    });
  }

  for (final (way, atStart, left) in [
    (TextDirection.rtl, false, false),
    (TextDirection.ltr, true, false),
    (TextDirection.rtl, true, true),
  ]) {
    testWidgets(
      '${atStart ? 'at the start' : 'at the end'}, ${way.name}: to the other side likewise',
      (t) async {
        await show(t, way: way, atStart: atStart);
        final red = await tapDelete(t, 2, left: left);
        for (var k = 0; k < 8; k++) {
          await t.pump(frame);
        }
        final now = capsules(t).single;
        expect(
          left ? now.right : now.left,
          closeTo(left ? red.right : red.left, .1),
        );
        expect(now.width, greaterThan(200));
        await t.pumpAndSettle();
        expect(ids, [1, 3, 4]);
      },
    );
  }

  Color fill(WidgetTester t, Rect capsule) => [
    for (final e
        in find
            .byWidgetPredicate(
              (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
            )
            .evaluate())
      if (t.getRect(find.byWidget(e.widget)) == capsule)
        ((e.widget as DecoratedBox).decoration as ShapeDecoration).color!,
  ].single;
  Rect icon(WidgetTester t, String action) => t.getRect(
    find.descendant(
      of: find
          .ancestor(of: find.text(action), matching: find.byType(Opacity))
          .first,
      matching: find.byType(Icon),
    ),
  );
  double clear(WidgetTester t, String action) => t
      .widget<Opacity>(
        find
            .ancestor(of: find.text(action), matching: find.byType(Opacity))
            .first,
      )
      .opacity;
  double gone(WidgetTester t, double y, double high) =>
      1 - (row(t, 3).top - y) / high;

  for (final (way, left) in [
    (TextDirection.ltr, true),
    (TextDirection.rtl, false),
  ]) {
    testWidgets(
      'its icon and name stay beside the row, ${way.name}; the action before it fades',
      (t) async {
        await show(t, actions: ['Bin', 'Flag'], way: way);
        await t.drag(find.text('Row 2'), Offset(left ? -190 : 190, 0));
        await t.pumpAndSettle();
        double side(Rect r) => left ? r.left : -r.right;
        final red = left ? capsules(t).last : capsules(t).first,
            ahead = side(icon(t, 'Bin')) - side(red),
            words = side(t.getRect(find.text('Bin'))) - side(red),
            y = row(t, 2).top,
            high = row(t, 3).top - y;
        await t.tapAt(red.center);
        await t.pump();
        for (var k = 0; k < 10; k++) {
          await t.pump(frame);
          final now = left ? capsules(t).last : capsules(t).first;
          expect(side(icon(t, 'Bin')) - side(now), closeTo(ahead, .1));
          expect(
            side(t.getRect(find.text('Bin'))) - side(now),
            closeTo(words, .1),
          );
          expect(clear(t, 'Bin'), 1);
          expect(clear(t, 'Flag'), closeTo(1 - .74 * gone(t, y, high), .02));
        }
        expect(clear(t, 'Flag'), lessThan(.5));
      },
    );
  }

  testWidgets(
    'with another action at the edge that one grows, its icon in its middle, and Delete goes out with the row',
    (t) async {
      await show(t, actions: ['Flag', 'Bin']);
      await t.drag(find.text('Row 2'), const Offset(-190, 0));
      await t.pumpAndSettle();
      final [red, grey] = capsules(t);
      await t.tapAt(red.center);
      await t.pump();
      for (var k = 0; k < 8; k++) {
        await t.pump(frame);
        final [out, edge] = capsules(t);
        expect(out.width, closeTo(red.width, .1));
        expect(edge.right, closeTo(grey.right, .1));
        expect(edge.left, closeTo(out.right + 10, .1));
        final all = icon(
          t,
          'Flag',
        ).expandToInclude(t.getRect(find.text('Flag')));
        expect(all.center.dx, closeTo(edge.center.dx, .5));
        expect(clear(t, 'Flag'), 1);
      }
      expect(capsules(t).last.width, greaterThan(grey.width + 100));
      expect(clear(t, 'Bin'), lessThan(.6));
      await t.pumpAndSettle();
      expect(ids, [1, 3, 4]);
    },
  );

  testWidgets('a name under it stays in its middle and goes at once', (
    t,
  ) async {
    await show(t, height: 110);
    final y = row(t, 2).top, high = row(t, 3).top - y;
    final red = await tapDelete(t, 2);
    expect(t.getRect(find.text('Bin')).top, greaterThan(red.bottom));
    final before = icon(t, 'Bin').left - red.left;
    double ink() => t.widget<Text>(find.text('Bin')).style!.color!.a;
    final full = ink();
    while (gone(t, y, high) < .4) {
      final now = capsules(t).single;
      expect(t.getRect(find.text('Bin')).center.dx, closeTo(now.center.dx, .1));
      expect(icon(t, 'Bin').left - now.left, closeTo(before, .1));
      expect(ink(), closeTo(full * (1 - gone(t, y, high) / .4), .05 * full));
      await t.pump(frame);
    }
    expect(ink(), 0);
  });

  testWidgets('pressed it is paler, and comes back once let go', (t) async {
    await show(t);
    await t.drag(find.text('Row 2'), const Offset(-150, 0));
    await t.pumpAndSettle();
    final red = capsules(t).single, rest = fill(t, red);
    expect(rest, const Color(0xFFFF383C));
    final finger = await t.startGesture(red.center);
    await t.pump(const Duration(milliseconds: 150));
    // Apple's 254, 54, 59 becomes 250, 100, 104.
    final pale = fill(t, red);
    expect(pale.g * 255, closeTo(100, 3));
    expect(pale.b * 255, closeTo(104, 3));
    await finger.up();
    // How far to white it was, so long after.
    var after = 0;
    for (final (ms, white) in [
      (0, .23),
      (50, .21),
      (81, .17),
      (115, .12),
      (148, .07),
      (165, .04),
    ]) {
      await t.pump(Duration(milliseconds: ms - after));
      after = ms;
      final now = fill(t, capsules(t).single);
      expect(
        (now.g - rest.g) / (1 - rest.g),
        closeTo(white, .015),
        reason: '$ms ms after',
      );
    }
  });

  testWidgets('without motion the row is gone at once', (t) async {
    await show(t, still: true);
    await tapDelete(t, 2);
    await t.pump(const Duration(milliseconds: 400));
    expect(capsules(t), isEmpty);
    expect(ids, [1, 3, 4]);
    expect(find.text('Row 2'), findsNothing);
  });

  testWidgets('the row above and below answer at once', (t) async {
    await show(t);
    await tapDelete(t, 2);
    await t.pump(frame);
    await t.pump(frame);
    await t.drag(find.text('Row 1'), const Offset(-150, 0));
    await t.pumpAndSettle();
    expect(capsules(t), hasLength(1));
    expect(told, [true, false, true]);
  });

  testWidgets('a row that is not taken out closes', (t) async {
    await show(t, delete: (_) {});
    final words = row(t, 2).left;
    await tapDelete(t, 2);
    await t.pump(frame);
    await t.pump(const Duration(milliseconds: 400));
    expect(row(t, 2).left, closeTo(words, 8), reason: 'on its way at once');
    await t.pumpAndSettle();
    expect(row(t, 2).left, words);
    expect(capsules(t), isEmpty);
    expect(told, [true, false]);
    // It opens and closes as before.
    await t.drag(find.text('Row 2'), const Offset(-150, 0));
    await t.pumpAndSettle();
    expect(told, [true, false, true]);
    await t.tap(find.text('Row 3'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(told, [true, false, true, false]);
  });

  testWidgets(
    'taken out a little later, on its way back, the row goes the same way',
    (t) async {
      await show(
        t,
        delete: (id) => Timer(
          const Duration(milliseconds: 120),
          () => change(() => ids.remove(id)),
        ),
      );
      await tapDelete(t, 2);
      while (ids.contains(2)) {
        await t.pump(frame);
      }
      for (var k = 0; k < 10; k++) {
        await t.pump(frame);
      }
      expect(capsules(t).single.width, greaterThan(200));
      await t.pumpAndSettle();
      expect(capsules(t), isEmpty);
      expect(told, [true, false]);
    },
  );

  testWidgets('put back before it is gone, it closes', (t) async {
    await show(t);
    final words = row(t, 2).left;
    await tapDelete(t, 2);
    for (var k = 0; k < 6; k++) {
      await t.pump(frame);
    }
    change(() => ids = [1, 2, 3, 4]);
    await t.pumpAndSettle();
    expect(row(t, 2).left, words);
    expect(capsules(t), isEmpty);
    expect(told, [true, false]);
  });

  testWidgets('tapped while the row still opens, it goes on from there', (
    t,
  ) async {
    await show(t);
    await t.drag(find.text('Row 2'), const Offset(-60, 0));
    for (var k = 0; k < 9; k++) {
      await t.pump(frame);
    }
    var last = capsules(t).single;
    await t.tapAt(last.center);
    await t.pump();
    for (var k = 0; k < 14; k++) {
      await t.pump(frame);
      final now = capsules(t).single;
      expect(now.left, lessThanOrEqualTo(last.left + .5));
      expect(last.left - now.left, lessThan(60), reason: 'no jump');
      last = now;
    }
    expect(last.width, greaterThan(300));
  });
}
