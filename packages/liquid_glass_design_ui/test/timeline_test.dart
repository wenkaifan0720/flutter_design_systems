import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const moments = [
    ('08:10', 'Left the hut'),
    ('11:40', 'Summit'),
    ('14:00', 'Lake'),
    ('16:30', 'Bus home'),
  ];
  Widget timeline(int? current, {bool still = false}) => SizedBox(
    width: 300,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: GlassTimeline(
          index: current,
          entries: [
            for (final (time, what) in moments)
              GlassTimelineEntry(time: Text(time), title: Text(what)),
          ],
        ),
      ),
    ),
  );
  // The middle of a moment's dot.
  Offset dot(WidgetTester t, String what) {
    final row = t.getRect(
      find.ancestor(
        of: find.text(what),
        matching: find.byType(IntrinsicHeight),
      ),
    );
    final rtl = t.getRect(find.text(what)).left < row.left + 20;
    return Offset(
      rtl ? row.right - 7 : row.left + 7,
      row.top + 13 * 1.3 / 2 + 1,
    );
  }

  FontWeight? weight(WidgetTester t, String what) => t
      .widget<RichText>(
        find.descendant(of: find.text(what), matching: find.byType(RichText)),
      )
      .text
      .style!
      .fontWeight;

  testWidgets(
    'what has passed is accent, now is larger with a halo, what is to come is a grey ring with the page inside',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(timeline(1), color: const Color(0xFFFFFFFF)));
      final seen = await see(t);
      final passed = seen.colour(dot(t, 'Left the hut')),
          now = seen.colour(dot(t, 'Summit')),
          toCome = seen.colour(dot(t, 'Lake'));
      expect(
        passed[2],
        greaterThan(passed[0] + 150),
        reason: 'accent: $passed',
      );
      expect(now[2], greaterThan(now[0] + 150), reason: 'accent: $now');
      expect(toCome, [
        255,
        255,
        255,
      ], reason: 'the page inside the ring: $toCome');
      final ring = seen.colour(dot(t, 'Lake') + const Offset(4, 0));
      expect(ring[0], lessThan(235), reason: 'a grey ring: $ring');
      expect(
        (ring[0] - ring[2]).abs(),
        lessThan(6),
        reason: 'grey, not blue: $ring',
      );
      final halo = seen.colour(dot(t, 'Summit') + const Offset(8, 0)),
          small = seen.colour(dot(t, 'Left the hut') + const Offset(8, 0));
      expect(halo[0], lessThan(250), reason: 'a soft halo round now: $halo');
      expect(
        small[0],
        greaterThan(250),
        reason: 'none round what has passed: $small',
      );
      expect(weight(t, 'Summit'), FontWeight.w600);
      expect(weight(t, 'Lake'), FontWeight.w400);
    },
  );

  testWidgets(
    'when now moves on, the accent runs down the line; with less motion it is there at once',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(timeline(1), color: const Color(0xFFFFFFFF)));
      final between = (dot(t, 'Summit') + dot(t, 'Lake')) / 2;
      expect(
        (await see(t)).colour(between)[0],
        greaterThan(150),
        reason: 'grey before',
      );
      await t.pumpWidget(stage(timeline(2), color: const Color(0xFFFFFFFF)));
      await t.pump(const Duration(milliseconds: 100));
      expect(
        (await see(t)).colour(between)[0],
        greaterThan(150),
        reason: 'not there yet',
      );
      await t.pump(const Duration(milliseconds: 500));
      final there = (await see(t)).colour(between);
      expect(
        there[2],
        greaterThan(there[0] + 150),
        reason: 'accent after: $there',
      );
      expect(weight(t, 'Lake'), FontWeight.w600);
      await t.pumpWidget(
        stage(timeline(3, still: true), color: const Color(0xFFFFFFFF)),
      );
      await t.pump();
      final at = (await see(t))
          .colour((dot(t, 'Lake') + dot(t, 'Bus home')) / 2);
      expect(
        at[2],
        greaterThan(at[0] + 150),
        reason: 'at once with less motion: $at',
      );
    },
  );

  testWidgets('with no now, everything has passed and nothing is semibold', (
    t,
  ) async {
    await t.pumpWidget(stage(timeline(null)));
    for (final (_, what) in moments) {
      expect(weight(t, what), FontWeight.w400);
    }
  });

  testWidgets(
    'a screen reader reads each moment as one and hears now as selected',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(timeline(1)));
      final summit = t.getSemantics(find.text('Summit')).getSemanticsData(),
          lake = t.getSemantics(find.text('Lake')).getSemanticsData();
      expect(summit.label, '11:40\nSummit');
      expect(summit.flagsCollection.isSelected.toBoolOrNull(), isTrue);
      expect(lake.flagsCollection.isSelected.toBoolOrNull(), isNot(true));
      heard.dispose();
    },
  );

  testWidgets(
    'right to left the line is on the right; at 200 % the dot stays on the middle of the first line',
    (t) async {
      await t.pumpWidget(stage(timeline(1), way: TextDirection.rtl, text: 2));
      final row = t.getRect(
        find.ancestor(
          of: find.text('Summit'),
          matching: find.byType(IntrinsicHeight),
        ),
      );
      final rail = t.getRect(
        find
            .descendant(
              of: find.ancestor(
                of: find.text('Summit'),
                matching: find.byType(IntrinsicHeight),
              ),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      expect(rail.right, row.right);
      expect(
        t.getRect(find.text('11:40')).center.dy - row.top,
        moreOrLessEquals(26 * 1.3 / 2, epsilon: 1.5),
      );
    },
  );

  testWidgets(
    'a moment with something to do is a button for a finger, the keyboard and a screen reader; the others are none',
    (t) async {
      final semantics = t.ensureSemantics();
      await ready(t);
      var opened = 0;
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 300,
            child: GlassTimeline(
              entries: [
                GlassTimelineEntry(
                  time: const Text('08:10'),
                  title: const Text('Left the hut'),
                  onTap: () => opened++,
                ),
                const GlassTimelineEntry(title: Text('Summit')),
              ],
            ),
          ),
        ),
      );
      expect(
        t.getSemantics(find.text('Left the hut')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        t.getSemantics(find.text('Summit')),
        isSemantics(isButton: false, hasTapAction: false),
      );
      await t.tap(find.text('Left the hut'));
      expect(opened, 1);
      await t.tap(find.text('Summit'), warnIfMissed: false);
      expect(opened, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(opened, 2);
      semantics.dispose();
    },
  );
}
