import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';

import 'scene.dart';

// No part may flash: what a frame shows lies between the one before it and the one after.
void main() {
  SceneBinding.instance;

  Widget page(Widget child, {bool calm = false}) => RawMotionScope(
    mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(440, 480)),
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
      const SizedBox(width: 250, height: 146);
  const button = SizedBox(width: 48, height: 48);

  final opens = <String, Widget Function(bool open)>{
    'a menu': (open) => Align(
      alignment: Alignment.topRight,
      child: GlassUnfold(open: open, content: content, child: button),
    ),
    'a tall menu': (open) => Align(
      alignment: Alignment.topLeft,
      child: GlassUnfold(
        open: open,
        content: (context) => const SizedBox(width: 224, height: 358),
        child: button,
      ),
    ),
    'a popover': (open) => Align(
      alignment: Alignment.topCenter,
      child: GlassPopover(open: open, content: content, child: button),
    ),
    'a sheet': (open) => GlassSheet(
      open: open,
      content: (context) => const SizedBox(height: 220),
      child: button,
    ),
    'a row of buttons': (open) => Center(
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
  };

  for (final calm in [false, true]) {
    group(calm ? 'with less motion' : 'with all motion', () {
      for (final MapEntry(key: what, value: part) in opens.entries) {
        testWidgets('$what opens and closes, also half-way', (t) async {
          await ready(t);
          await t.pumpWidget(page(const SizedBox()));
          final empty = await see(t);
          await t.pumpWidget(page(part(false), calm: calm));
          await film(t, 3);
          var open = false;
          final seen = <Seen>[], turns = <int>[];
          // Seconds are cheap, pictures aren't: it is turned round early and late on its way, and left to finish at the end.
          for (final frames in [44, 9, 5, 14, 11, 46]) {
            open = !open;
            turns.add(seen.length);
            await t.pumpWidget(page(part(open), calm: calm));
            seen.addAll(await film(t, frames));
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
        for (final what in ['tabs', 'strip', 'segments']) {
          var chosen = 0;
          await ready(t);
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
                        width: 400,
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
                                SizedBox(width: 60.0 + 10 * i),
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
              calm: calm,
            ),
          );
          final before = await see(t),
              seen = [before],
              at =
                  t.getTopLeft(find.byType(GlassChoice)) + const Offset(50, 27);
          await t.tapAt(at + const Offset(200, 0));
          seen.addAll(await film(t, 12));
          await t.tapAt(at + const Offset(100, 0));
          seen.addAll(await film(t, 34));
          final finger = await t.startGesture(at + const Offset(100, 0));
          seen.addAll(await film(t, 14));
          for (var i = 0; i < 12; i++) {
            await finger.moveBy(const Offset(15, 0));
            seen.add(await see(t));
          }
          await finger.up();
          seen.addAll(await film(t, 34));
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
        for (final slider in [false, true]) {
          var value = 0.0;
          await ready(t);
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
            seen.addAll(await film(t, frames));
          }
          final finger = await t.startGesture(at);
          seen.addAll(await film(t, 10));
          for (var i = 0; i < 10; i++) {
            await finger.moveBy(const Offset(8, 0));
            seen.add(await see(t));
          }
          await finger.up();
          seen.addAll(await film(t, 34));
          expectSteady(seen, before, what: slider ? 'slider' : 'switch');
        }
      });
    });
  }

  testWidgets('glass that is scaled in a group leaves its neighbour as it is', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(page(const SizedBox()));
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
