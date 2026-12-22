import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/motion.dart';

void main() {
  const pane = Key('pane'), label = Key('label');
  Widget page({
    GlassTouch? touch = const GlassTouch(),
    Size size = const Size(200, 50),
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: GlassScope(
      child: Center(
        child: Glass(
          key: pane,
          touch: touch,
          child: SizedBox.fromSize(key: label, size: size),
        ),
      ),
    ),
  );
  double width(WidgetTester t) =>
      t.getBottomRight(find.byKey(label)).dx -
      t.getTopLeft(find.byKey(label)).dx;

  testWidgets('grows under a finger and comes back to rest', (t) async {
    await t.pumpWidget(page());
    final finger = await t.startGesture(t.getCenter(find.byKey(pane)));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(width(t), moreOrLessEquals(215.4, epsilon: .1));
    await finger.up();
    await t.pumpAndSettle();
    expect(width(t), 200);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('stretches after a finger that pulls at it', (t) async {
    await t.pumpWidget(page(size: const Size(48, 48)));
    final finger = await t.startGesture(t.getCenter(find.byKey(pane)));
    await finger.moveBy(const Offset(0, 200));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    final a = t.getTopLeft(find.byKey(label)),
        b = t.getBottomRight(find.byKey(label));
    expect(b.dy - a.dy, greaterThan(b.dx - a.dx + 4));
    expect((a.dy + b.dy) / 2, greaterThan(302));
    await finger.up();
    await t.pumpAndSettle();
    expect(t.getCenter(find.byKey(label)), const Offset(400, 300));
  });

  testWidgets('stays still without an answer to touch', (t) async {
    await t.pumpWidget(page(touch: null));
    final finger = await t.startGesture(t.getCenter(find.byKey(pane)));
    await t.pump(const Duration(milliseconds: 200));
    expect(width(t), 200);
    await finger.up();
  });

  testWidgets('a list that scrolls takes the finger over', (t) async {
    await t.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: SingleChildScrollView(
            dragStartBehavior: DragStartBehavior.down,
            child: Padding(
              padding: EdgeInsets.only(top: 200, bottom: 1200),
              child: Center(
                child: Glass(
                  key: pane,
                  touch: GlassTouch(),
                  child: SizedBox(key: label, width: 200, height: 50),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final finger = await t.startGesture(t.getCenter(find.byKey(pane)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(width(t), greaterThan(210));
    await finger.moveBy(const Offset(0, -80));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(width(t), 200);
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'the light of a touch falls on what is on the glass, and leaves it',
    (t) async {
      const all = Key('all');
      await t.pumpWidget(
        const RepaintBoundary(
          key: all,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Center(
                child: Glass(
                  key: pane,
                  touch: GlassTouch(),
                  child: ColoredBox(
                    color: Color(0xFF000000),
                    child: SizedBox(key: label, width: 67, height: 35),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<int> tone(Offset at) async {
        final box = t.renderObject<RenderRepaintBoundary>(find.byKey(all));
        final data = await t.runAsync(() async {
          final image = await box.toImage();
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          image.dispose();
          return bytes!;
        });
        return data!.getUint8((at.dy.round() * 800 + at.dx.round()) * 4);
      }

      const middle = Offset(400, 300), side = Offset(375, 300);
      expect(await tone(middle), 0);
      final finger = await t.startGesture(middle);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(await tone(middle), closeTo(108, 3));
      expect(await tone(side), inInclusiveRange(70, 95));
      await finger.up();
      await t.pumpAndSettle();
      expect(await tone(middle), 0);
    },
  );

  testWidgets(
    'the light runs after the finger, stays on the glass and goes out in the middle',
    (t) async {
      final motion = GlassMotion(t)
        ..set(const GlassTouch(), const Size(67, 35));
      motion.press(1, const Offset(33.5, 17.5));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(motion.pose.finger, Offset.zero);
      motion.move(1, const Offset(93.5, 17.5));
      await t.pump(const Duration(milliseconds: 16));
      expect(motion.pose.finger.dx, inExclusiveRange(0, 15));
      await t.pump(const Duration(seconds: 1));
      expect(motion.pose.finger.dx, closeTo(33.5, .01));
      motion.release(1);
      await t.pump(const Duration(milliseconds: 16));
      await t.pump(const Duration(milliseconds: 200));
      expect(motion.pose.finger.dx.abs(), lessThan(12));
      expect(motion.pose.light, greaterThan(.02));
      await t.pumpAndSettle();
      motion.dispose();
    },
  );
}
