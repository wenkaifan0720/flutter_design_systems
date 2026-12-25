import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A sheet and the on-screen keyboard, as Apple's does it (iPhone 17 Pro Max simulator, a keyboard 348 points high,
// four takes). Along the bottom, a sheet of one height rises with the keyboard and shows as high as it was less 4.4 points, its content
// ending at the keyboard; one of several heights goes to its highest while the keyboard is there, and back as it goes. Both keep to the
// keyboard's curve, critically damped at about 24 a second.
void main() {
  final keys = ValueNotifier<double>(0);
  setUp(() => keys.value = 0);
  const screen = 956.0, keyboard = 348.0, margin = 8.0;

  Widget page(List<double>? heights, {bool calm = false}) =>
      ValueListenableBuilder<double>(
        valueListenable: keys,
        builder: (context, k, _) => MediaQuery(
          data: MediaQueryData(
            size: const Size(440, screen),
            padding: EdgeInsets.only(top: 62, bottom: math.max(34 - k, 0)),
            viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
            viewInsets: EdgeInsets.only(bottom: k),
            disableAnimations: calm,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Overlay.wrap(
                child: GlassSheet(
                  open: true,
                  onOpenChanged: (_) {},
                  heights: heights,
                  content: (context) => SizedBox(
                    height: heights == null ? 300 : null,
                    child: const Column(
                      children: [
                        SizedBox(key: Key('top'), height: 30, width: 100),
                        Spacer(),
                        SizedBox(key: Key('foot'), height: 30, width: 100),
                      ],
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> show(
    WidgetTester t,
    List<double>? heights, {
    bool calm = false,
  }) async {
    t.view
      ..physicalSize = const Size(440, screen)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(page(heights, calm: calm));
    await t.pumpAndSettle();
  }

  double top(WidgetTester t) => t.getRect(find.byKey(const Key('top'))).top;
  double foot(WidgetTester t) =>
      t.getRect(find.byKey(const Key('foot'))).bottom;
  // The sheet's own box, round its content.
  Rect sheet(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byKey(const Key('top')),
          matching: find.byType(RepaintBoundary),
        )
        .first,
  );

  // The keyboard comes or goes as iOS moves it, a frame at a time; what the sheet's top did on each.
  Future<List<double>> move(WidgetTester t, double from, double to) async {
    final seen = <double>[];
    for (var i = 1; i <= 40; i++) {
      final s = i / 60 * 24;
      keys.value = to + (from - to) * (1 + s) * math.exp(-s);
      await t.pump(const Duration(microseconds: 16667));
      seen.add(top(t));
    }
    keys.value = to;
    await t.pumpAndSettle();
    return seen;
  }

  testWidgets(
    'one height: it rises with the keyboard and shows as high as it was less 4.4 points; its content ends at the keyboard',
    (t) async {
      for (final heights in [
        null,
        const [.5],
      ]) {
        await show(t, heights);
        final rest = top(t), shown = screen - margin - rest;
        final seen = await move(t, 0, keyboard);
        expect(
          screen - keyboard - top(t),
          closeTo(shown - 4.4, .5),
          reason: '$heights: Apple 492 of 496.4 points',
        );
        expect(
          foot(t),
          closeTo(screen - keyboard + 4.4, .5),
          reason: '$heights: the content ends at the keyboard',
        );
        expect(
          sheet(t).bottom,
          screen - margin,
          reason: '$heights: the glass runs on under the keyboard, as Apple\'s',
        );
        for (var i = 1; i < seen.length; i++) {
          expect(
            seen[i],
            lessThanOrEqualTo(seen[i - 1] + .01),
            reason: '$heights: up all the way, frame $i',
          );
        }
        await move(t, keyboard, 0);
        expect(
          top(t),
          closeTo(rest, .5),
          reason: '$heights: back where it was',
        );
      }
    },
  );

  testWidgets(
    'several heights: to the highest while the keyboard is there, back to where it was as it goes, in step with it',
    (t) async {
      await show(t, const [.5, 1]);
      // Apple's large height reaches the safe area, out of its margin.
      final rest = top(t), highest = 62.0;
      final up = await move(t, 0, keyboard);
      expect(
        top(t),
        closeTo(highest, .5),
        reason: 'Apple: to its large height',
      );
      expect(
        foot(t),
        closeTo(screen - keyboard + 4.4, .5),
        reason: 'the content ends at the keyboard',
      );
      // Apple's keeps to the keyboard's curve, in the same frame.
      double keyboardAt(int frame) =>
          1 - (1 + frame / 60 * 24) * math.exp(-frame / 60 * 24);
      final down = await move(t, keyboard, 0);
      expect(
        top(t),
        closeTo(rest, .5),
        reason: 'Apple: back to its medium height',
      );
      for (var i = 1; i <= 20; i++) {
        final on = (rest - up[i - 1]) / (rest - highest),
            off = (down[i - 1] - highest) / (rest - highest);
        expect(on, closeTo(keyboardAt(i), .02), reason: 'up, frame $i');
        expect(off, closeTo(keyboardAt(i), .01), reason: 'down, frame $i');
      }
    },
  );

  testWidgets(
    'it is as far as a keyboard that is seen late, as on a phone, whose first frame has it 40 ms on its way',
    (t) async {
      await show(t, const [.5, 1]);
      final rest = top(t), highest = 62.0;
      double at(double time) => 1 - (1 + time * 24) * math.exp(-time * 24);
      for (final up in [true, false]) {
        for (var time = .042; time < .4; time += .016667) {
          keys.value = keyboard * (up ? at(time) : 1 - at(time));
          await t.pump(const Duration(microseconds: 16667));
          final share = (rest - top(t)) / (rest - highest);
          expect(
            up ? share : 1 - share,
            closeTo(at(time), .03),
            reason: '${up ? 'up' : 'down'}, ${(time * 1000).round()} ms',
          );
        }
        keys.value = up ? keyboard : 0;
        await t.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'a keyboard that is there at once, as in a browser, sends it on its way from the start',
    (t) async {
      await show(t, const [.5, 1]);
      final rest = top(t);
      keys.value = keyboard;
      await t.pump();
      expect(top(t), closeTo(rest, .5));
      await t.pump(const Duration(milliseconds: 50));
      expect(top(t), inInclusiveRange(rest - 250, rest - 50));
      await t.pumpAndSettle();
      expect(top(t), closeTo(62, .5));
      keys.value = 0;
      await t.pump();
      expect(top(t), closeTo(62, .5));
      await t.pumpAndSettle();
      expect(top(t), closeTo(rest, .5));
    },
  );

  testWidgets(
    'with Reduce Motion a sheet of several heights is at its highest as soon as the keyboard is there',
    (t) async {
      await show(t, const [.5, 1], calm: true);
      keys.value = keyboard;
      await t.pump();
      await t.pump();
      expect(top(t), closeTo(62, .5));
      keys.value = 0;
      await t.pump();
      await t.pump();
      await t.pumpAndSettle();
      expect(top(t), greaterThan(400));
    },
  );

  testWidgets(
    'pulled down while the keyboard is there, it stays where the finger left it when the keyboard goes',
    (t) async {
      await show(t, const [.5, 1]);
      final rest = top(t);
      await move(t, 0, keyboard);
      final g = await t.startGesture(Offset(220, top(t) + 100));
      for (var i = 0; i < 20; i++) {
        await g.moveBy(const Offset(0, 2));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await t.pumpAndSettle();
      final held = top(t);
      expect(held, lessThan(rest - 100), reason: 'still at its highest');
      await move(t, keyboard, 0);
      expect(top(t), closeTo(held, .5));
    },
  );
}
