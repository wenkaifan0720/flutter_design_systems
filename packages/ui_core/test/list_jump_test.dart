import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/list_index.dart';
import 'package:ui_core/src/sliver_list.dart';

// 5,000 people in 26 sections, no two rows next to each other of one height: a jump puts a section's head in its place in the very frame, and
// builds only what shows.
void main() {
  const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', people = 5000, bar = 116.0;
  final r = math.Random(7);
  // Sections of unequal length, one of them short.
  final sizes = List.generate(
    26,
    (i) => i == 21
        ? 2
        : i == 22
        ? 1
        : 120 + r.nextInt(140),
  );
  final all = sizes.fold(0, (a, b) => a + b);
  final heights = List.generate(all + 26, (_) => 40.0 + r.nextInt(90));
  var built = 0;

  Widget row(int at, String name) => Builder(
    builder: (context) {
      built++;
      return SizedBox(height: heights[at], child: Text(name));
    },
  );
  int startOf(int s) => sizes.take(s).fold(0, (a, b) => a + b) + s;

  // One list a section, or one list for all.
  List<RawSliverList> lists({required bool one}) => one
      ? [
          RawSliverList(
            delegate: SliverChildBuilderDelegate((context, i) {
              var s = 25;
              while (startOf(s) > i) {
                s--;
              }
              final n = i - startOf(s);
              return row(i, n == 0 ? letters[s] : '${letters[s]} $n');
            }, childCount: all + 26),
          ),
        ]
      : [
          for (var s = 0; s < 26; s++)
            RawSliverList(
              delegate: SliverChildBuilderDelegate(
                (context, n) => row(
                  startOf(s) + n,
                  n == 0 ? letters[s] : '${letters[s]} $n',
                ),
                childCount: sizes[s] + 1,
              ),
            ),
        ];

  for (final one in [false, true]) {
    testWidgets(
      one ? 'one list for all sections' : 'a list for each section',
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(402, 874);
        addTearDown(t.view.reset);
        built = 0;
        final known = ListIndexLists(), control = ScrollController();
        addTearDown(control.dispose);
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(402, 874)),
              child: Builder(
                builder: (context) => ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    physics: ListIndexPhysics(
                      known,
                      parent: ScrollConfiguration.of(context)
                          .getScrollPhysics(context),
                    ),
                  ),
                  child: CustomScrollView(
                    controller: control,
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: bar)),
                      ...lists(one: one),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(all, greaterThan(people - 1200));
        expect(built, lessThan(40), reason: 'opened');
        final renders = t
            .renderObjectList<RenderRawSliverList>(
              find.byType(RawSliverList, skipOffstage: false),
            )
            .toList();
        known.lists.addAll(renders);

        Future<void> to(String letter) async {
          final s = letters.indexOf(letter);
          built = 0;
          known.jump(
            control.position,
            one ? renders.single : renders[s],
            one ? startOf(s) : 0,
            bar,
          );
          await t.pump();
          final head = t.getTopLeft(find.text(letter)).dy;
          final end = control.position.extentAfter;
          if (end > .01) {
            expect(head, moreOrLessEquals(bar, epsilon: .001), reason: letter);
          } else {
            expect(head, greaterThanOrEqualTo(bar), reason: letter);
          }
          expect(built, lessThan(45), reason: 'built for $letter');
          expect(control.position.outOfRange, isFalse, reason: letter);
          // The rows stand one under another without a gap, up to the screen's end.
          final rows =
              t
                  .widgetList<SizedBox>(find.byType(SizedBox))
                  .where((w) => w.child is Text)
                  .map((w) => t.getRect(find.byWidget(w)))
                  .toList()
                ..sort((a, b) => a.top.compareTo(b.top));
          for (var i = 1; i < rows.length; i++) {
            expect(
              rows[i].top,
              moreOrLessEquals(rows[i - 1].bottom, epsilon: .001),
            );
          }
          expect(rows.first.top, lessThanOrEqualTo(letter == 'A' ? bar : 0));
          expect(rows.last.bottom, greaterThanOrEqualTo(874 - .001));
          // And nothing moves after it.
          await t.pump();
          await t.pump(const Duration(milliseconds: 300));
          expect(t.getTopLeft(find.text(letter)).dy, head, reason: letter);
          expect(t.binding.hasScheduledFrame, isFalse, reason: letter);
        }

        for (final letter in 'WCWZXYBAVMLKWVZ'.split('')) {
          await to(letter);
        }

        // A finger draws the page down, up into rows never seen: each row on the screen goes with it, and no further.
        await to('M');
        final finger = await t.startGesture(const Offset(200, 400));
        await finger.moveBy(const Offset(0, 40));
        await finger.moveBy(const Offset(0, 40));
        await t.pump();
        var steps = 0;
        while (control.position.pixels > 400 && steps < 3000) {
          final seen = {
            for (final e in find.byType(Text).evaluate())
              (e.widget as Text).data!: t
                  .getTopLeft(find.byWidget(e.widget))
                  .dy,
          };
          await finger.moveBy(const Offset(0, 90));
          await t.pump();
          var same = 0;
          for (final e in find.byType(Text).evaluate()) {
            final was = seen[(e.widget as Text).data!];
            if (was == null) continue;
            same++;
            expect(
              t.getTopLeft(find.byWidget(e.widget)).dy - was,
              moreOrLessEquals(90, epsilon: .01),
              reason: '${(e.widget as Text).data} in step $steps',
            );
          }
          expect(same, greaterThan(3));
          steps++;
        }
        expect(steps, greaterThan(1000));
        await finger.up();
        await t.pumpAndSettle();
      },
    );
  }
}
