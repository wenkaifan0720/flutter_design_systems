import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// Bars on every glass style of this package's own: held and pulled, they and their lens swell no nearer than 4 points to the screen's
// edges. Apple's glass moves as measured.
void main() {
  const screen = Size(402, 874);
  const styles = [
    ('ice', GlassStyle.ice),
    ('soap bubble', GlassStyle.soapBubble),
    ('crystal', GlassStyle.crystal),
  ];

  Widget icon() => const SizedBox.square(
    dimension: 22,
    child: ColoredBox(color: Color(0xFF606060)),
  );
  Widget tabBar() => GlassTabBar(
    index: 0,
    onChanged: (_) {},
    tabs: [
      for (final name in ['Today', 'Tasks', 'Projects', 'Time', 'Settings'])
        GlassTab(label: name, icon: icon()),
    ],
  );
  Widget group() => GlassButtonGroup(
    items: [
      GlassBarItem(icon: icon(), onPressed: () {}),
      GlassBarItem(label: const Text('Edit'), onPressed: () {}),
    ],
  );

  // A pane of glass as it is drawn on the screen now, grown and stretched by a finger.
  Rect drawn(WidgetTester t, Finder pane) {
    final box = t.renderObject<RenderProxyBox>(pane),
        to = box.getTransformTo(null);
    if (box.child case final child?) box.applyPaintTransform(child, to);
    return MatrixUtils.transformRect(to, Offset.zero & box.size);
  }

  // The lens of a tab bar as it is drawn on the screen now.
  Rect lens(WidgetTester t) {
    final pane = find.byType(LensPane), box = t.renderObject<RenderBox>(pane);
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      t.widget<LensPane>(pane).motion.rect,
    );
  }

  // How far out the glass of a bar, and its lens, go while a finger holds it, pulls it past either end and lets go.
  Future<(Rect, Rect)> reach(WidgetTester t, Finder pane) async {
    final rest = drawn(t, pane);
    var out = rest;
    final lensed = find.byType(LensPane).evaluate().isNotEmpty;
    void look() {
      out = out.expandToInclude(drawn(t, pane));
      if (lensed) out = out.expandToInclude(lens(t));
    }

    Future<void> frames(int n) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 16));
        look();
      }
    }

    final finger = await t.startGesture(rest.center);
    await frames(60);
    for (final way in [-1.0, 1.0]) {
      for (var i = 0; i < 30; i++) {
        await finger.moveBy(Offset(way * 12, 0));
        await frames(1);
      }
      await frames(30);
      for (var i = 0; i < 30; i++) {
        await finger.moveBy(Offset(-way * 12, 0));
        await frames(1);
      }
    }
    await finger.up();
    await frames(90);
    return (rest, out);
  }

  void expectInside((Rect, Rect) seen, String what) {
    final (rest, out) = seen;
    final edge = (Offset.zero & screen).deflate(4);
    final room = Rect.fromLTRB(
      math.min(edge.left, rest.left),
      math.min(edge.top, rest.top),
      math.max(edge.right, rest.right),
      math.max(edge.bottom, rest.bottom),
    );
    expect(
      out.left >= room.left - .01 &&
          out.top >= room.top - .01 &&
          out.right <= room.right + .01 &&
          out.bottom <= room.bottom + .01,
      isTrue,
      reason: '$what went out to $out, past $room',
    );
  }

  for (final (name, style) in styles) {
    testWidgets(
      '$name: a strip of tabs 4 from the edges swells no nearer than 4 to them',
      (t) async {
        await ready(t, size: screen);
        await t.pumpWidget(
          stage(
            Stack(
              children: [
                Positioned(
                  left: 4,
                  top: 4,
                  child: GlassTabBar.strip(
                    index: 0,
                    onChanged: (_) {},
                    tabs: [
                      for (final name in ['Today', 'Tasks', 'Time'])
                        GlassTab(label: name),
                    ],
                  ),
                ),
              ],
            ),
            style: style,
            size: screen,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final pane = find
            .descendant(
              of: find.byType(GlassTabBar),
              matching: find.byType(GlassPane),
            )
            .first;
        expectInside(await reach(t, pane), 'the strip');
      },
    );

    for (final side in [25.0, 16.0, 4.0]) {
      testWidgets(
        '$name: a tab bar $side from the sides swells no nearer than 4 to the edges',
        (t) async {
          await ready(t, size: screen);
          await t.pumpWidget(
            stage(
              Stack(
                children: [
                  Positioned(
                    left: side,
                    right: side,
                    bottom: 30,
                    child: tabBar(),
                  ),
                ],
              ),
              style: style,
              size: screen,
            ),
          );
          await t.pump(const Duration(seconds: 1));
          final pane = find
              .descendant(
                of: find.byType(GlassTabBar),
                matching: find.byType(GlassPane),
              )
              .first;
          expectInside(await reach(t, pane), 'the tab bar');
        },
      );
    }

    testWidgets(
      "$name: a toolbar and a bar's group by the edge swell no nearer than 4 to it",
      (t) async {
        await ready(t, size: screen);
        await t.pumpWidget(
          stage(
            Stack(
              children: [
                Positioned(left: 16, top: 60, child: group()),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GlassToolbar(
                    children: [group(), const GlassBarSpacer(), group()],
                  ),
                ),
              ],
            ),
            style: style,
            size: screen,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final panes = find.descendant(
          of: find.byType(GlassButtonGroup),
          matching: find.byType(GlassPane),
        );
        for (var i = 0; i < 3; i++) {
          expectInside(await reach(t, panes.at(i)), 'group $i');
        }
      },
    );
  }
}
