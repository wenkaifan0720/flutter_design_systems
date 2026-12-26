import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// A segmented control in a bar, where it is a pane of the bar's glass, and with a Mac's sizes in a page.
void main() {
  SceneBinding.instance;
  final it = find.byType(GlassSegmentedControl<int>);
  late int value;
  setUp(() => value = 0);

  Widget segments({
    bool tabs = false,
    bool enabled = true,
    List<String> words = const ['Day', 'Week', 'Month'],
  }) => StatefulBuilder(
    builder: (context, set) => GlassSegmentedControl<int>(
      value: value,
      tabs: tabs,
      onChanged: enabled ? (i) => set(() => value = i) : null,
      children: {for (final (i, word) in words.indexed) i: Text(word)},
    ),
  );
  final add = GlassButtonGroup(
    items: [
      GlassBarItem(
        icon: const Icon(CupertinoIcons.plus),
        semanticLabel: 'Add',
        onPressed: () {},
      ),
    ],
  );
  Widget top(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: GlassNavigationBar(title: child, trailing: [add]),
  );
  Widget foot(Widget child) => Align(
    alignment: Alignment.bottomCenter,
    child: GlassToolbar(children: [child, add]),
  );
  Widget end(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: GlassNavigationBar(trailing: [child, add]),
  );
  Widget sized(Widget child, {required bool mac}) =>
      mac ? GlassSizes.desktop(child: child) : child;
  LensPane lens(WidgetTester t) => t.widget(find.byType(LensPane));
  Rect mark(WidgetTester t) => lens(t).motion.outline.outerRect;
  Offset place(WidgetTester t, int i, {int of = 3}) {
    final box = t.getRect(it);
    return box.centerLeft + Offset(box.width / of * (i + .5), 0);
  }

  // Where the others' glass is lower, it reaches over their line, and a finger finds what is drawn there too.
  Widget searched(Widget child) => Align(
    alignment: Alignment.bottomCenter,
    child: GlassToolbar(
      children: [child, const GlassBarSpacer(), const GlassToolbarSearch()],
    ),
  );
  for (final (name, bar) in [
    ('the top', top),
    ('the end of the top', end),
    ('the foot', foot),
    ('the foot beside a search', searched),
  ]) {
    for (final (screen, size) in const [
      ('a phone', Size(402, 874)),
      ('an iPad', Size(834, 1210)),
    ]) {
      testWidgets('at $name of $screen a finger finds all 48 points of it', (
        t,
      ) async {
        await ready(t, size: size);
        await t.pumpWidget(stage(bar(segments()), size: size));
        await t.pumpAndSettle();
        final glass = t.getRect(find.byType(LensPane));
        expect(glass.height, 48);
        final high = place(t, 1).dx, low = place(t, 2).dx;
        await t.tapAt(Offset(high, glass.top + .5));
        await t.pumpAndSettle();
        expect(value, 1, reason: 'its upper edge');
        await t.tapAt(Offset(low, glass.bottom - .5));
        await t.pumpAndSettle();
        expect(value, 2, reason: 'its lower edge');
      });
    }
  }

  for (final (name, bar) in [
    ('top', top),
    ('end of the top', end),
    ('foot', foot),
  ]) {
    testWidgets(
      'at the $name it is as high as the bar has it, its mark 4 inside',
      (t) async {
        for (final (mac, high) in [(false, 48.0), (true, 36.0)]) {
          await t.pumpWidget(stage(sized(bar(segments()), mac: mac)));
          final box = t.getSize(find.byType(LensPane)), at = mark(t);
          expect(box.height, high);
          if (!mac) {
            expect(
              t.getRect(find.byType(LensPane)).center.dy,
              closeTo(
                t.getRect(find.byIcon(CupertinoIcons.plus)).center.dy,
                .01,
              ),
            );
          }
          expect(at.top, closeTo(4, .01));
          expect(at.left, closeTo(4, .01));
          expect(at.height, closeTo(high - 8, .01));
          expect(at.width, closeTo(box.width / 3 - 8, .01));
          expectWordsWhole(t, it);
        }
        // In a page it is as it was.
        await t.pumpWidget(stage(segments()));
        expect(t.getSize(find.byType(LensPane)).height, 32);
        expect(mark(t).top, closeTo(2, .01));
      },
    );
  }

  for (final dark in [false, true]) {
    for (final mac in [false, true]) {
      testWidgets(
        'its mark is the glass, ${mac && dark ? 'lighter' : 'deeper'}${mac ? ', with a Mac\'s sizes' : ''}${dark ? ', dark' : ''}',
        (t) async {
          await ready(t);
          final page = dark ? const Color(0xFF202021) : const Color(0xFFFFFFFF);
          await t.pumpWidget(
            stage(
              sized(foot(segments()), mac: mac),
              color: page,
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
          );
          await t.pumpAndSettle();
          final seen = await see(t);
          int tone(int i) {
            final at = place(t, i) + Offset(0, t.getSize(it).height / 2 - 7);
            return seen.colour(at).reduce((a, b) => a + b) ~/ 3;
          }

          final by = tone(0) - tone(1);
          expect(tone(1), closeTo(tone(2), 3));
          expect(by, mac && dark ? greaterThan(8) : lessThan(-8));
        },
      );
    }
  }

  testWidgets('in a bar its words are of one weight and keep their size', (
    t,
  ) async {
    TextStyle style(String word) => t
        .widget<RichText>(
          find
              .descendant(of: it, matching: find.text(word, findRichText: true))
              .first,
        )
        .text
        .style!;
    for (final text in [1.0, 3.0]) {
      await t.pumpWidget(stage(foot(segments()), text: text));
      expect(t.getSize(it).height, 48);
      expect(style('Day').fontWeight, FontWeight.w500);
      expect(style('Week').fontWeight, FontWeight.w500);
      expect(
        t
            .widget<RichText>(
              find
                  .descendant(
                    of: it,
                    matching: find.text('Day', findRichText: true),
                  )
                  .first,
            )
            .textScaler
            .scale(15),
        15,
      );
      expectWordsWhole(t, it);
    }
  });

  for (final way in TextDirection.values) {
    testWidgets("in a bar a tap, a pull and the keys choose, ${way.name}", (
      t,
    ) async {
      await t.pumpWidget(stage(foot(segments()), way: way));
      Offset at(int i) => place(t, way == TextDirection.ltr ? i : 2 - i);
      await t.tapAt(at(2));
      await t.pumpAndSettle();
      expect(value, 2);
      expect(lens(t).motion.middle, closeTo(at(2).dx - t.getRect(it).left, .1));
      final finger = await t.startGesture(at(2));
      await t.pump(const Duration(milliseconds: 100));
      await finger.moveTo(at(1));
      await t.pump(const Duration(milliseconds: 16));
      await finger.moveTo(at(0));
      await t.pump(const Duration(milliseconds: 16));
      await finger.up();
      await t.pumpAndSettle();
      expect(value, 0);
      // By keys alone, as a tap has given it the focus already. A toolbar has the arrows for all that is in it, so there they only go on
      // and Space chooses.
      for (final (bar, atOnce) in [(top, true), (foot, false)]) {
        value = 0;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(stage(bar(segments()), way: way));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(
          way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        );
        await t.pumpAndSettle();
        expect(value, atOnce ? 1 : 0);
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pumpAndSettle();
        expect(value, 1);
      }
    });
  }

  testWidgets(
    "with a Mac's sizes the lens goes to a pressed place in a bar as the mouse goes down, and in a page as it is let go",
    (t) async {
      for (final bar in [true, false]) {
        value = 0;
        await t.pumpWidget(const SizedBox());
        final one = segments();
        await t.pumpWidget(stage(sized(bar ? foot(one) : one, mac: true)));
        final mouse = await t.startGesture(
          place(t, 2),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump(const Duration(milliseconds: 16));
        await t.pump(const Duration(milliseconds: 300));
        final to = place(t, 2).dx - t.getRect(it).left;
        expect(
          lens(t).motion.middle,
          bar ? closeTo(to, 12) : lessThan(to / 2),
          reason: 'in a ${bar ? 'bar' : 'page'}',
        );
        await mouse.up();
        await t.pumpAndSettle();
        expect(value, 2);
        expect(lens(t).motion.middle, closeTo(to, .1));
      }
    },
  );

  Future<void> still(WidgetTester t) async {
    for (var i = 0; i < 90; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  // As Apple's do beside other buttons, 8 apart: the pane keeps clear of them and the lens just reaches them.
  testWidgets(
    "under a mouse a Mac's pane grows by 2.6 at once and its lens by 20.4, under a finger the pane by more",
    (t) async {
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        value = 0;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(stage(sized(foot(segments()), mac: true)));
        await t.pumpAndSettle();
        final pane = find.byType(LensPane),
            at = t.getRect(pane),
            own = mark(t).size;
        final held = await t.startGesture(place(t, 2), kind: kind);
        await t.pump();
        await t.pump(const Duration(milliseconds: 16));
        if (kind == PointerDeviceKind.mouse) {
          expect(t.getRect(pane).width, closeTo(at.width + 2.6, .1));
        }
        await still(t);
        final grown = t.getRect(pane).width - at.width;
        expect(
          grown,
          kind == PointerDeviceKind.mouse ? closeTo(2.6, .1) : greaterThan(8),
        );
        expect(mark(t).width, closeTo(own.width + 20.4, .5));
        expect(mark(t).height, closeTo(own.height + 16.3, .5));
        // Pulled past the end it gives by little.
        final there = lens(t).motion.middle;
        await held.moveBy(const Offset(40, 0));
        await still(t);
        expect(lens(t).motion.middle - there, closeTo(2.4, .4));
        await held.up();
        await t.pumpAndSettle();
        expect(t.getRect(pane), rectMoreOrLessEquals(at, epsilon: .01));
      }
    },
  );

  // The control stays while what it chooses changes, and so does its lens on the way.
  testWidgets('it is one control while the page under it changes', (t) async {
    await t.pumpWidget(
      stage(
        StatefulBuilder(
          builder: (context, set) => Stack(
            children: [
              Positioned.fill(
                child: value == 0
                    ? const Text('first')
                    : const Center(child: Text('second')),
              ),
              top(
                GlassSegmentedControl<int>(
                  value: value,
                  onChanged: (i) => set(() => value = i),
                  tabs: true,
                  children: const {0: Text('One'), 1: Text('Two')},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final state = t.state(it), from = lens(t).motion.middle;
    await t.tapAt(place(t, 1, of: 2));
    final seen = [from];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      seen.add(lens(t).motion.middle);
    }
    await t.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    expect(t.state(it), same(state));
    final way = lens(t).motion.middle - from;
    expect(way, greaterThan(20));
    for (var i = 1; i < seen.length; i++) {
      expect(
        (seen[i] - seen[i - 1]).abs(),
        lessThan(way * .5),
        reason: '$seen',
      );
    }
  });

  for (final dark in [false, true]) {
    testWidgets(
      "with a Mac's sizes one that sets a value has a darker mark to the trough's edge and hairlines between the others${dark ? ', dark' : ''}",
      (t) async {
        await ready(t);
        final page = dark ? const Color(0xFF202021) : const Color(0xFFFFFFFF);
        Future<Seen> look(Widget one) async {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            stage(
              sized(one, mac: true),
              color: page,
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
          );
          await t.pumpAndSettle();
          return see(t);
        }

        int tone(Seen seen, Offset p) => seen.colour(p)[1];
        final four = segments(words: const ['One', 'Two', 'Six', 'Ten']);
        final seen = await look(four), box = t.getRect(it);
        expect(mark(t).height, 28);
        expect(mark(t).left, 0);
        final trough = tone(seen, box.center + const Offset(0, 11)),
            marked = tone(seen, box.centerLeft + Offset(box.width / 8, 11));
        // As much apart as Apple's: 237 and 208 on white, 48 and 76 on 32.
        expect(trough, closeTo(dark ? 48 : 237, 2));
        expect(marked, closeTo(dark ? 76 : 208, 2));
        // The line stands on one point or on two halves of one.
        int line(Seen seen, int i) {
          final x = box.left + box.width / 4 * i;
          return [
            for (final d in [-1.0, 0.0])
              (tone(seen, Offset(x + d, box.center.dy)) - trough).abs(),
          ].reduce((a, b) => a + b);
        }

        expect(line(seen, 2), greaterThan(30));
        expect(line(seen, 3), greaterThan(30));
        // None beside the chosen one.
        expect(line(seen, 1), lessThan(line(seen, 2)));
        await t.tapAt(place(t, 2, of: 4), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        final after = await see(t);
        expect(value, 2);
        expect(line(after, 1), greaterThan(30));

        // As tabs the mark is a lighter one inside the trough, and there are no lines.
        value = 0;
        final tabs = await look(
          segments(tabs: true, words: const ['One', 'Two', 'Six', 'Ten']),
        );
        expect(mark(t).top, closeTo(2, .01));
        final other = t.getRect(it),
            light = tone(tabs, other.centerLeft + Offset(other.width / 8, 10));
        expect(
          light,
          greaterThan(tone(tabs, other.center + const Offset(0, 10))),
        );
      },
    );
  }

  testWidgets(
    "with more contrast the mark in a bar stands out, on a Mac's more",
    (t) async {
      await ready(t);
      for (final dark in [false, true]) {
        for (final mac in [false, true]) {
          final apart = <int>[];
          for (final contrast in [false, true]) {
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(
              stage(
                sized(foot(segments()), mac: mac),
                color: dark ? const Color(0xFF202021) : const Color(0xFFFFFFFF),
                brightness: dark ? Brightness.dark : Brightness.light,
                contrast: contrast,
              ),
            );
            await t.pumpAndSettle();
            final seen = await see(t), box = t.getRect(find.byType(LensPane));
            int tone(double x) =>
                seen.colour(Offset(box.left + x, box.center.dy + 11))[1];
            apart.add((tone(box.width / 6) - tone(box.width / 2)).abs());
          }
          // An iPhone's and an iPad's is a tab bar's.
          final what = 'dark $dark, mac $mac: $apart';
          expect(apart.first, greaterThan(8), reason: what);
          expect(apart.last, greaterThan(mac ? apart.first : 12), reason: what);
        }
      }
    },
  );

  testWidgets('the keyboard shows its ring round the pane in a bar', (t) async {
    await ready(t);
    await t.pumpWidget(stage(foot(segments()), color: const Color(0xFFC0C0C0)));
    await t.pumpAndSettle();
    final box = t.getRect(it), rest = await see(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    final ring = await see(t);
    expect(ring.colour(box.topCenter + const Offset(0, .5)), [0, 136, 255]);
    expect(rest.changed(ring).isEmpty, isFalse);
  });

  testWidgets('in a bar nothing answers when it is disabled', (t) async {
    await ready(t);
    await t.pumpWidget(stage(foot(segments(enabled: false))));
    await t.pumpAndSettle();
    final rest = await see(t), finger = await t.startGesture(place(t, 2));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 300));
    expect((await see(t)).changed(rest).isEmpty, isTrue);
    await finger.up();
    await t.pumpAndSettle();
    expect(value, 0);
  });
}
