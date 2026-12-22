import 'dart:ui' show PictureRecorder, SemanticsFlag, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart';

void main() {
  const frame = Duration(milliseconds: 16);

  Widget page(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    bool still = false,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: direction,
      child: GlassScope(child: child),
    ),
  );

  Rect lens(WidgetTester t) {
    final pane = find.byType(LensPane);
    return t.widget<LensPane>(pane).motion.rect.shift(t.getTopLeft(pane));
  }

  Future<void> pull(
    WidgetTester t,
    TestGesture finger,
    double way, {
    int steps = 10,
    Duration each = frame,
  }) async {
    for (var i = 1; i <= steps; i++) {
      await finger.moveBy(Offset(way / steps, 0), timeStamp: each * i);
      await t.pump(each);
    }
  }

  group('switch', () {
    late bool on;
    late List<bool> calls;
    setUp(() {
      on = false;
      calls = [];
    });
    Widget one({
      bool alive = true,
      bool obey = true,
      TextDirection direction = TextDirection.ltr,
      bool still = false,
    }) => page(
      Center(
        child: StatefulBuilder(
          builder: (context, set) => GlassSwitch(
            value: on,
            onChanged: alive
                ? (x) {
                    calls.add(x);
                    if (obey) set(() => on = x);
                  }
                : null,
          ),
        ),
      ),
      direction: direction,
      still: still,
    );
    Offset at(WidgetTester t) => t.getCenter(find.byType(GlassSwitch));

    testWidgets('a tap turns it, and then nothing moves', (t) async {
      await t.pumpWidget(one());
      final off = lens(t);
      for (final way in [22.0, 0.0]) {
        await t.tapAt(at(t));
        await t.pumpAndSettle();
        expect(
          lens(t),
          rectMoreOrLessEquals(off.shift(Offset(way, 0)), epsilon: .02),
        );
      }
      expect(calls, [true, false]);
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('pulled far enough it turns under the finger, and back again', (
      t,
    ) async {
      await t.pumpWidget(one());
      final finger = await t.startGesture(at(t));
      await pull(t, finger, 40);
      await t.pump(const Duration(milliseconds: 300));
      await finger.moveBy(const Offset(-30, 0));
      await t.pump(const Duration(milliseconds: 300));
      await finger.up();
      await t.pumpAndSettle();
      expect(calls, isEmpty, reason: 'it is as it was');
      final again = await t.startGesture(at(t));
      await pull(t, again, 40);
      await again.up();
      await t.pumpAndSettle();
      expect(calls, [true]);
    });

    for (final (way, turned) in [(22.0, false), (30.0, true)]) {
      testWidgets(
        'pulled $way points, ${turned ? 'it has turned: pulled back it is as it was' : "it hasn't turned yet: it turns when the finger leaves"}',
        (t) async {
          await t.pumpWidget(one());
          final finger = await t.startGesture(at(t));
          await pull(t, finger, way, steps: way.toInt());
          await pull(t, finger, -20, steps: 20);
          await finger.up();
          await t.pumpAndSettle();
          expect(calls, turned ? isEmpty : [true]);
        },
      );
    }

    for (final direction in TextDirection.values) {
      testWidgets(
        'its colour comes and goes along the track in ${direction.name}',
        (t) async {
          await t.pumpWidget(one(direction: direction));
          // How green the track is there, without the thumb over it.
          Future<int> green(double x) async {
            final recorder = PictureRecorder(), size = GlassSwitch.size;
            t
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(GlassSwitch),
                    matching: find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter != null,
                    ),
                  ),
                )
                .painter!
                .paint(Canvas(recorder), size);
            return (await t.runAsync(() async {
              final image = await recorder.endRecording().toImage(
                size.width.ceil(),
                size.height.ceil(),
              );
              final bytes = (await image.toByteData())!,
                  i = (size.height ~/ 2 * image.width + x.floor()) * 4;
              image.dispose();
              return bytes.getUint8(i + 1) - bytes.getUint8(i);
            }))!;
          }

          final wide = GlassSwitch.size.width;
          final (near, far) = direction == TextDirection.ltr
              ? (2.0, wide - 2)
              : (wide - 2, 2.0);
          for (final before in [2, 148]) {
            expect(
              await green(near),
              moreOrLessEquals(before.toDouble(), epsilon: 3),
            );
            expect(
              await green(far),
              moreOrLessEquals(before.toDouble(), epsilon: 3),
            );
            await t.tapAt(at(t));
            await t.pump();
            await t.pump(const Duration(milliseconds: 130));
            expect(await green(near), greaterThan(await green(far) + 8));
            await t.pumpAndSettle();
          }
        },
      );
    }

    for (final (what, way) in [
      ('a little', const Offset(12, 0)),
      ('the wrong way', const Offset(-40, 0)),
    ]) {
      testWidgets('pulled $what it still turns when the finger leaves', (
        t,
      ) async {
        await t.pumpWidget(one());
        final finger = await t.startGesture(at(t));
        await finger.moveBy(way);
        await t.pump(const Duration(milliseconds: 200));
        expect(calls, isEmpty);
        await finger.up();
        await t.pumpAndSettle();
        expect(calls, [true]);
      });
    }

    testWidgets('goes back when the app keeps its value', (t) async {
      await t.pumpWidget(one(obey: false));
      final rest = lens(t);
      await t.tapAt(at(t));
      await t.pumpAndSettle();
      expect(calls, [true]);
      expect(lens(t), rectMoreOrLessEquals(rest, epsilon: .02));
    });

    testWidgets('a list that scrolls under the finger leaves it as it is', (
      t,
    ) async {
      await t.pumpWidget(
        page(
          ListView(
            children: [
              Align(child: GlassSwitch(value: false, onChanged: calls.add)),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      await t.drag(find.byType(GlassSwitch), const Offset(0, -80));
      await t.pumpAndSettle();
      expect(calls, isEmpty);
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets(
        'on something that can be dragged, it is the switch that a ${kind.name} pulls',
        (t) async {
          var moved = Offset.zero;
          await t.pumpWidget(
            page(
              Center(
                child: GestureDetector(
                  onPanUpdate: (d) => moved += d.delta,
                  child: GlassSwitch(value: false, onChanged: calls.add),
                ),
              ),
            ),
          );
          final finger = await t.startGesture(at(t), kind: kind);
          for (var i = 0; i < 40; i++) {
            await finger.moveBy(const Offset(1, 0));
            await t.pump(frame);
          }
          await finger.up();
          await t.pumpAndSettle();
          expect(moved, Offset.zero);
          expect(calls, [true]);
        },
      );
    }

    testWidgets('is on at the left in right-to-left text', (t) async {
      await t.pumpWidget(one(direction: TextDirection.rtl));
      final off = lens(t), finger = await t.startGesture(at(t));
      await pull(t, finger, -40);
      await finger.up();
      await t.pumpAndSettle();
      expect(calls, [true]);
      expect(lens(t).left, moreOrLessEquals(off.left - 22, epsilon: .02));
    });

    testWidgets('without an answer it stays still', (t) async {
      await t.pumpWidget(one(alive: false));
      await t.tapAt(at(t));
      await t.pump();
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('without animations it is there at once', (t) async {
      await t.pumpWidget(one(still: true));
      final off = lens(t);
      await t.tapAt(at(t));
      await t.pump();
      await t.pump();
      expect(calls, [true]);
      expect(
        lens(t),
        rectMoreOrLessEquals(off.shift(const Offset(22, 0)), epsilon: .02),
      );
    });

    testWidgets('is heard as a switch', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(one());
      expect(
        t.getSemantics(find.byType(GlassSwitch)),
        isSemantics(
          hasToggledState: true,
          isToggled: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      t.semantics.tap(find.semantics.byFlag(SemanticsFlag.hasToggledState));
      await t.pumpAndSettle();
      expect(calls, [true]);
      expect(
        t.getSemantics(find.byType(GlassSwitch)).flagsCollection.isToggled,
        Tristate.isTrue,
      );
      handle.dispose();
    });
  });

  group('slider', () {
    const wide = 300.0;
    late double value;
    late List<String> calls;
    setUp(() {
      value = 50;
      calls = [];
    });
    Widget one({
      bool alive = true,
      bool obey = true,
      TextDirection direction = TextDirection.ltr,
      bool still = false,
    }) => page(
      Center(
        child: SizedBox(
          width: wide,
          child: StatefulBuilder(
            builder: (context, set) => GlassSlider(
              value: value,
              min: 20,
              max: 120,
              onChanged: alive
                  ? (x) {
                      calls.add('to');
                      if (obey) set(() => value = x);
                    }
                  : null,
              onChangeStart: (_) => calls.add('start'),
              onChangeEnd: (x) => calls.add('end ${x.round()}'),
            ),
          ),
        ),
      ),
      direction: direction,
      still: still,
    );

    testWidgets(
      'its knob lies at the value, and only the knob takes a finger',
      (t) async {
        await t.pumpWidget(one());
        final left = t.getTopLeft(find.byType(GlassSlider)).dx;
        expect(
          lens(t).center.dx,
          moreOrLessEquals(left + 18.5 + .3 * (wide - 37), epsilon: .01),
        );
        await t.tapAt(lens(t).center + const Offset(40, 0));
        await t.pump();
        expect(calls, isEmpty);
        expect(t.binding.hasScheduledFrame, isFalse);
      },
    );

    testWidgets('is as wide as it may be where nothing sets its width', (
      t,
    ) async {
      await t.pumpWidget(
        page(
          Center(
            child: SizedBox(
              width: wide,
              height: 100,
              child: Align(child: GlassSlider(value: 0, onChanged: (_) {})),
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(GlassSlider)).width, wide);
    });

    testWidgets(
      'follows the finger after ten points, and the line is the whole way',
      (t) async {
        await t.pumpWidget(one());
        final finger = await t.startGesture(lens(t).center);
        await pull(t, finger, 9);
        expect(calls, ['start']);
        await pull(t, finger, 61);
        expect(value, moreOrLessEquals(50 + 60 / wide * 100, epsilon: .01));
        await t.pump(const Duration(milliseconds: 300));
        await finger.up(timeStamp: const Duration(seconds: 1));
        await t.pumpAndSettle();
        expect(calls.last, 'end 70');
        expect(calls.where((c) => c.startsWith('end')), hasLength(1));
      },
    );

    testWidgets('thrown it runs on, and says where it will rest', (t) async {
      await t.pumpWidget(one());
      final finger = await t.startGesture(lens(t).center);
      await pull(t, finger, 60, steps: 5);
      final before = value;
      await finger.up(timeStamp: frame * 5);
      // 750 points per second for .083 seconds.
      expect(
        value,
        moreOrLessEquals(before + 750 * .083 / wide * 100, epsilon: .1),
      );
      await t.pumpAndSettle();
      final left = t.getTopLeft(find.byType(GlassSlider)).dx;
      expect(
        lens(t).center.dx,
        moreOrLessEquals(
          left + 18.5 + (value - 20) / 100 * (wide - 37),
          epsilon: .02,
        ),
      );
    });

    testWidgets('past the end it gives way a little, and comes back', (
      t,
    ) async {
      await t.pumpWidget(one());
      final right = t.getTopRight(find.byType(GlassSlider)).dx - 18.5,
          finger = await t.startGesture(lens(t).center);
      await pull(t, finger, 400);
      await t.pump(const Duration(milliseconds: 500));
      expect(value, 120);
      expect(lens(t).center.dx, inExclusiveRange(right + 5, right + 25));
      await finger.up(timeStamp: const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(lens(t).center.dx, moreOrLessEquals(right, epsilon: .02));
      expect(calls.last, 'end 120');
    });

    testWidgets('goes back when the app keeps its value', (t) async {
      await t.pumpWidget(one(obey: false));
      final rest = lens(t), finger = await t.startGesture(rest.center);
      await pull(t, finger, 80);
      expect(lens(t).center.dx, greaterThan(rest.center.dx + 40));
      await finger.up();
      await t.pumpAndSettle();
      expect(lens(t), rectMoreOrLessEquals(rest, epsilon: .02));
    });

    testWidgets('goes to a new value by itself, but not from under a finger', (
      t,
    ) async {
      await t.pumpWidget(one());
      final from = lens(t).center.dx;
      value = 120;
      await t.pumpWidget(one());
      await t.pump(frame);
      expect(lens(t).center.dx, lessThan(from + 60));
      await t.pumpAndSettle();
      final end = lens(t).center, finger = await t.startGesture(end);
      await t.pump(const Duration(milliseconds: 300));
      value = 20;
      await t.pumpWidget(one());
      await t.pump(const Duration(milliseconds: 300));
      expect(lens(t).center.dx, moreOrLessEquals(end.dx, epsilon: .5));
      await finger.up();
      await t.pumpAndSettle();
      expect(lens(t).center.dx, lessThan(from));
    });

    testWidgets('runs from the right in right-to-left text', (t) async {
      await t.pumpWidget(one(direction: TextDirection.rtl));
      final right = t.getTopRight(find.byType(GlassSlider)).dx;
      expect(
        lens(t).center.dx,
        moreOrLessEquals(right - 18.5 - .3 * (wide - 37), epsilon: .01),
      );
      final finger = await t.startGesture(lens(t).center);
      await pull(t, finger, -70);
      expect(value, moreOrLessEquals(70, epsilon: .01));
      await finger.up();
      await t.pumpAndSettle();
    });

    testWidgets('without an answer it stays still', (t) async {
      await t.pumpWidget(one(alive: false));
      await t.dragFrom(lens(t).center, const Offset(80, 0));
      await t.pump();
      expect(calls, isEmpty);
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('is heard as a slider that can be stepped', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(one());
      final node = find.semantics.byValue('30%');
      expect(
        node,
        isSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          value: '30%',
          increasedValue: '35%',
          decreasedValue: '25%',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      t.semantics.increase(node);
      await t.pumpAndSettle();
      expect(value, moreOrLessEquals(55));
      handle.dispose();
    });
  });
}
