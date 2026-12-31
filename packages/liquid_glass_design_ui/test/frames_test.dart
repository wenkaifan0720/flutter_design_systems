import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';

import 'scene.dart';

// No part may flash: what a frame shows lies between the one before it and the one after.
void main() {
  SceneBinding.instance;

  // Shows up to [count] frames, and no more than two once nothing moves: the rest would be the last one again.
  Future<List<Seen>> play(WidgetTester t, int count) async {
    final seen = <Seen>[];
    for (var i = 0, still = 0; i < count && still < 2; i++) {
      seen.add(await see(t));
      still = t.binding.transientCallbackCount == 0 ? still + 1 : 0;
    }
    return seen;
  }

  // Each part is narrow, and on a screen no larger than it needs: a frame takes as long to draw as its glass is large.
  Widget page(Widget child, Size size, {bool calm = false}) => RawMotionScope(
    mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
    child: MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: ColoredBox(
            color: const Color(0xFF808080),
            child: Overlay.wrap(
              child: Padding(padding: const EdgeInsets.all(20), child: child),
            ),
          ),
        ),
      ),
    ),
  );
  Widget content(BuildContext context) =>
      const SizedBox(width: 130, height: 146);
  const button = SizedBox(width: 48, height: 48);

  final opens = <String, (Size, Widget Function(bool open))>{
    'a menu': (
      const Size(190, 240),
      (open) => Align(
        alignment: Alignment.topRight,
        child: GlassUnfold(open: open, content: content, child: button),
      ),
    ),
    'a tall menu': (
      const Size(180, 480),
      (open) => Align(
        alignment: Alignment.topLeft,
        child: GlassUnfold(
          open: open,
          content: (context) => const SizedBox(width: 112, height: 358),
          child: button,
        ),
      ),
    ),
    'a popover': (
      const Size(190, 280),
      (open) => Align(
        alignment: Alignment.topCenter,
        child: GlassPopover(open: open, content: content, child: button),
      ),
    ),
    'a sheet': (
      const Size(180, 320),
      (open) => GlassSheet(
        open: open,
        content: (context) => const SizedBox(height: 220),
        child: button,
      ),
    ),
    'a row of buttons': (
      const Size(260, 120),
      (open) => Center(
        child: GlassGroup(
          spacing: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              for (var i = 0; i < 2; i++) Glass(shown: open, child: button),
              const Glass(child: button),
            ],
          ),
        ),
      ),
    ),
  };

  for (final calm in [false, true]) {
    group(calm ? 'with less motion' : 'with all motion', () {
      for (final MapEntry(key: what, value: (size, part)) in opens.entries) {
        // With less motion it fades in its place, as the other menu does, which is held to closer limits.
        if (calm && what == 'a tall menu') continue;
        testWidgets('$what opens and closes, also half-way', (t) async {
          await ready(t, size: size);
          await t.pumpWidget(page(const SizedBox(), size));
          final empty = await see(t);
          await t.pumpWidget(page(part(false), size, calm: calm));
          for (var i = 0; i < 3; i++) {
            await pass(t);
          }
          var open = false;
          final seen = <Seen>[], turns = <int>[];
          // Seconds are cheap, pictures aren't: it is turned round early and late on its way, and left to finish at the end.
          for (final frames in [44, 9, 5, 14, 11, 46]) {
            open = !open;
            turns.add(seen.length);
            await t.pumpWidget(page(part(open), size, calm: calm));
            seen.addAll(await play(t, frames));
          }
          // A tall one goes fast: its lower edge dips, as it does on iOS, and it is over some points for a single frame.
          expectSteady(
            seen,
            empty,
            what: '$what, turned in $turns',
            flash: what == 'a tall menu' ? 1000 : 200,
            jump: what == 'a tall menu' ? 10 : 5,
          );
        });
      }

      testWidgets('tabs, a strip and segments are pulled and tapped', (
        t,
      ) async {
        const size = Size(300, 110);
        for (final what in ['tabs', 'strip', 'segments']) {
          var chosen = 0;
          await ready(t, size: size);
          await t.pumpWidget(
            page(
              Center(
                child: StatefulBuilder(
                  builder: (context, set) {
                    Widget item(BuildContext context, int i, bool on) =>
                        const SizedBox.expand();
                    void choose(int i) => set(() => chosen = i);
                    return Glass(
                      key: ValueKey(what),
                      child: SizedBox(
                        width: 260,
                        height: 54,
                        child: switch (what) {
                          'tabs' => GlassChoice.tabs(
                            count: 4,
                            chosen: chosen,
                            onChosen: choose,
                            itemBuilder: item,
                          ),
                          'strip' => GlassChoice.strip(
                            count: 4,
                            chosen: chosen,
                            onChosen: choose,
                            itemBuilder: (_, i, _) =>
                                SizedBox(width: 40.0 + 10 * i),
                          ),
                          _ => GlassChoice.segments(
                            count: 4,
                            chosen: chosen,
                            onChosen: choose,
                            fill: const Color(0xFFFFFFFF),
                            itemBuilder: item,
                          ),
                        },
                      ),
                    );
                  },
                ),
              ),
              size,
              calm: calm,
            ),
          );
          final before = await see(t),
              seen = [before],
              at =
                  t.getTopLeft(find.byType(GlassChoice)) + const Offset(32, 27);
          await t.tapAt(at + const Offset(130, 0));
          seen.addAll(await play(t, 12));
          await t.tapAt(at + const Offset(65, 0));
          seen.addAll(await play(t, 34));
          final finger = await t.startGesture(at + const Offset(65, 0));
          seen.addAll(await play(t, 14));
          for (var i = 0; i < 12; i++) {
            await finger.moveBy(const Offset(10, 0));
            seen.add(await see(t));
          }
          await finger.up();
          seen.addAll(await play(t, 34));
          // The mark of segments goes out in one place and comes up in another where less is to move.
          expectSteady(
            seen,
            before,
            what: what,
            jump: calm && what == 'segments' ? double.infinity : 5,
            flash: what == 'strip' ? 400 : 200,
          );
        }
      });

      testWidgets('a switch and a slider are pulled and tapped', (t) async {
        const size = Size(340, 100);
        for (final slider in [false, true]) {
          var value = 0.0;
          await ready(t, size: size);
          await t.pumpWidget(
            page(
              Center(
                child: SizedBox(
                  width: 300,
                  child: StatefulBuilder(
                    builder: (context, set) => slider
                        ? GlassSlider(
                            value: value,
                            onChanged: (x) => set(() => value = x),
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: GlassSwitch(
                              value: value > .5,
                              onChanged: (x) => set(() => value = x ? 1 : 0),
                            ),
                          ),
                  ),
                ),
              ),
              size,
              calm: calm,
            ),
          );
          final before = await see(t),
              seen = [before],
              part = find.byType(slider ? GlassSlider : GlassSwitch);
          final at =
              t.getTopLeft(part) + Offset(20, t.getSize(part).height / 2);
          for (final frames in [8, 34]) {
            await t.tapAt(at);
            seen.addAll(await play(t, frames));
          }
          final finger = await t.startGesture(at);
          seen.addAll(await play(t, 10));
          for (var i = 0; i < 10; i++) {
            await finger.moveBy(const Offset(8, 0));
            seen.add(await see(t));
          }
          await finger.up();
          seen.addAll(await play(t, 34));
          expectSteady(seen, before, what: slider ? 'slider' : 'switch');
        }
      });
    });
  }

  testWidgets('glass that is scaled in a group leaves its neighbour as it is', (
    t,
  ) async {
    const size = Size(240, 100);
    await ready(t, size: size);
    await t.pumpWidget(page(const SizedBox(), size));
    final empty = await see(t), seen = <Seen>[];
    for (final k in [.2, .6, 1.0, .5, .9]) {
      await t.pumpWidget(
        page(
          Align(
            alignment: Alignment.centerLeft,
            child: GlassGroup(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Transform.scale(
                    scale: k,
                    child: const Glass(child: button),
                  ),
                  const Glass(child: SizedBox(width: 120, height: 48)),
                ],
              ),
            ),
          ),
          size,
        ),
      );
      seen.add(await see(t));
    }
    for (final s in seen) {
      expect(
        s.changed(empty).right,
        moreOrLessEquals(seen.first.changed(empty).right, epsilon: 1),
      );
      expect(s.changed(empty).height, inInclusiveRange(46, 56));
    }
  });
}
