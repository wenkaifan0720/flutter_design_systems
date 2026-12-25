import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart'
    show RawHaptics, RawHapticsScope, RawPlatformScope;

import 'scene.dart';

// A value set on a scale that slides under a fixed place, as Photos' straighten scale.
void main() {
  SceneBinding.instance;
  const wide = 360.0;
  final it = find.byType(GlassRuler);
  late double value;
  late List<String> told;
  late int felt;
  setUp(() {
    value = 0;
    told = [];
    felt = 0;
  });

  // Photos' straighten scale: -45 to 45, marks 2.25 apart (9 points on a phone), a dot at 0.
  Widget one({
    bool enabled = true,
    Axis axis = Axis.horizontal,
    double? step,
    bool desk = false,
  }) {
    Widget ruler = SizedBox(
      width: axis == Axis.horizontal ? wide : null,
      height: axis == Axis.vertical ? wide : null,
      child: StatefulBuilder(
        builder: (context, set) => GlassRuler(
          value: value,
          min: -45,
          max: 45,
          step: step,
          origin: 0,
          axis: axis,
          semanticLabel: 'Straighten',
          onChangeStart: (v) => told.add('start ${v.toStringAsFixed(2)}'),
          onChangeEnd: (v) => told.add('end ${v.toStringAsFixed(2)}'),
          onChanged: !enabled ? null : (v) => set(() => value = v),
        ),
      ),
    );
    ruler = RawHapticsScope(
      haptics: RawHaptics(selectionChanged: () => felt++),
      child: ruler,
    );
    return desk
        ? RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: GlassSizes.desktop(child: ruler),
          )
        : GlassSizes.touch(child: ruler);
  }

  Ring ring(WidgetTester t) =>
      t.widget<Ring>(find.descendant(of: it, matching: find.byType(Ring)));

  for (final way in TextDirection.values) {
    testWidgets(
      'a finger pulls the scale a point for a point and feels each mark passed, ${way.name}',
      (t) async {
        await t.pumpWidget(stage(one(), way: way));
        final finger = await t.startGesture(t.getCenter(it));
        // Pulled against the way its values grow, the higher ones come under the place: 90 points are ten marks.
        final back = way == TextDirection.ltr ? -1.0 : 1.0;
        await finger.moveBy(Offset(back * 20, 0));
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(Offset(back * 9, 0));
        }
        await t.pump();
        // A drag starts once the finger has gone a little way, so the first points it moves are not counted.
        expect(value, closeTo(22.5 + 20 / 9 * 2.25, 2.25 * 2));
        // Each mark passed is felt once: the first 20 points pass two in one go, then each 9 one more.
        expect(felt, 1 + 10);
        await finger.up();
        await t.pumpAndSettle();
        expect(told.first, 'start 0.00');
        expect(told.last, startsWith('end '));
      },
    );
  }

  testWidgets(
    'let go nearly still, it stays; thrown, it runs on and stops dead at an end',
    (t) async {
      await t.pumpWidget(stage(one()));
      final finger = await t.startGesture(t.getCenter(it));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(-10, 0));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pump(const Duration(milliseconds: 300));
      final held = value;
      await finger.up();
      await t.pumpAndSettle();
      expect(value, held);
      expect(told.last, 'end ${held.toStringAsFixed(2)}');
      told.clear();
      await t.fling(it, const Offset(-200, 0), 4000);
      final seen = <double>[];
      for (var i = 0; i < 120; i++) {
        await t.pump(const Duration(milliseconds: 16));
        seen.add(value);
      }
      await t.pumpAndSettle();
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i], greaterThanOrEqualTo(seen[i - 1]));
      }
      expect(value, 45);
      expect(told, ['start ${held.toStringAsFixed(2)}', 'end 45.00']);
    },
  );

  testWidgets(
    'a wheel slides it, half a point for a point, and nothing under it scrolls',
    (t) async {
      await t.pumpWidget(stage(one()));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await t.sendEventToBinding(mouse.hover(t.getCenter(it)));
      await t.sendEventToBinding(mouse.scroll(const Offset(0, 36)));
      await t.pump();
      // 36 points of scroll down are 18 points of scale, as a page scrolled down goes on: two marks up.
      expect(value, closeTo(4.5, 1e-9));
      // Two marks passed in one go are felt once.
      expect(felt, 1);
    },
  );

  for (final way in TextDirection.values) {
    testWidgets(
      'the keys move it and show the ring, a press does not, ${way.name}',
      (t) async {
        await t.pumpWidget(stage(one(step: 1), way: way));
        final mouse = await t.startGesture(
          t.getCenter(it),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.up();
        await t.pump();
        expect(ring(t).shown, isFalse);
        expect(Focus.of(t.element(find.byType(Ring))).hasFocus, isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pump();
        expect(ring(t).shown, isTrue);
        for (final (key, to) in [
          (
            way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft,
            2.0,
          ),
          (LogicalKeyboardKey.arrowDown, 1.0),
          (LogicalKeyboardKey.end, 45.0),
          (LogicalKeyboardKey.home, -45.0),
        ]) {
          await t.sendKeyEvent(key);
          await t.pump();
          expect(value, closeTo(to, 1e-9), reason: key.debugName);
        }
      },
    );
  }

  testWidgets('upright, its values grow upwards', (t) async {
    await t.pumpWidget(stage(one(axis: Axis.vertical)));
    expect(t.getSize(it).width, 28 + 6 + 14);
    final finger = await t.startGesture(t.getCenter(it));
    await finger.moveBy(const Offset(0, 20));
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(const Offset(0, 9));
    }
    await finger.up();
    await t.pump();
    // Pulled down, the higher marks above come under the place.
    expect(value, greaterThan(8));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    final before = value;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(value, closeTo(before + 2.25, 1e-9));
  });

  testWidgets(
    "a screen reader hears it as a slider, with the last step passed",
    (t) async {
      final heard = t.ensureSemantics();
      value = 3.4;
      await t.pumpWidget(stage(one(step: 1)));
      final node = find.semantics.byLabel('Straighten');
      expect(
        node,
        isSemantics(
          label: 'Straighten',
          value: '3',
          isSlider: true,
          isFocusable: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      t.semantics.increase(node);
      await t.pump();
      expect(value, closeTo(4.4, 1e-9));
      value = -1.5;
      await t.pumpWidget(stage(one(step: 1)));
      expect(node, isSemantics(value: '-2'));
      await t.pumpWidget(stage(one(enabled: false)));
      expect(
        node,
        isSemantics(isSlider: true, isEnabled: false, hasIncreaseAction: false),
      );
      heard.dispose();
    },
  );

  testWidgets("off, it is faint and doesn't answer", (t) async {
    await t.pumpWidget(stage(one(enabled: false)));
    await t.drag(it, const Offset(-90, 0));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(value, 0);
    expect(felt, 0);
    expect(told, isEmpty);
  });

  testWidgets("a phone's is 40 points high, a Mac's three quarters of that", (
    t,
  ) async {
    await t.pumpWidget(stage(one()));
    expect(t.getSize(it), const Size(wide, 40));
    await t.pumpWidget(stage(one(desk: true)));
    expect(t.getSize(it), const Size(wide, 21 + 4.5 + 6));
    // On a Mac a point of pull is a seventh of a mark.
    final mouse = await t.startGesture(
      t.getCenter(it),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(-20, 0));
    final from = value;
    await mouse.moveBy(const Offset(-70, 0));
    await mouse.up();
    expect(value - from, closeTo(22.5, 1e-9));
  });
}
