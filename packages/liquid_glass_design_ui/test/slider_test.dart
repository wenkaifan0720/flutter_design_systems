import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;
import 'package:ui_core/ui_core.dart' show RawHaptics, RawHapticsScope;

import 'scene.dart';

// What a slider does beside its motion, which thumb_test looks at.
void main() {
  SceneBinding.instance;
  const wide = 300.0;
  final it = find.byType(GlassSlider);
  late double value;
  late List<String> told;
  setUp(() {
    value = .5;
    told = [];
  });

  Widget one({bool enabled = true, Color? color}) => SizedBox(
    width: wide,
    child: StatefulBuilder(
      builder: (context, set) => GlassSlider(
        value: value,
        color: color,
        semanticLabel: 'Volume',
        semanticFormatterCallback: (v) => '${(v * 10).round()} of 10',
        onChangeStart: (v) => told.add('start ${v.toStringAsFixed(2)}'),
        onChangeEnd: (v) => told.add('end ${v.toStringAsFixed(2)}'),
        onChanged: !enabled ? null : (v) => set(() => value = v),
      ),
    ),
  );
  // Where the middle of the knob belongs; its outline leans ahead a little while it moves.
  double knob(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion.middle +
      t.getTopLeft(find.byType(LensPane)).dx;
  double placeOf(WidgetTester t, double share) =>
      t.getTopLeft(it).dx + 37 / 2 + share * (wide - 37);

  for (final way in TextDirection.values) {
    testWidgets('the keys move it, ${way.name}', (t) async {
      await t.pumpWidget(stage(one(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(value, .5);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final (key, to) in [
        (
          way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
          .55,
        ),
        (LogicalKeyboardKey.arrowUp, .6),
        (LogicalKeyboardKey.arrowDown, .55),
        (LogicalKeyboardKey.pageUp, .65),
        (LogicalKeyboardKey.end, 1.0),
        (LogicalKeyboardKey.home, 0.0),
      ]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(value, closeTo(to, 1e-9), reason: key.debugName);
        expect(
          knob(t),
          closeTo(placeOf(t, way == TextDirection.ltr ? to : 1 - to), .1),
        );
      }
      expect(told.take(2), ['start 0.50', 'end 0.55']);
    });
  }

  testWidgets('a screen reader hears its name and its value in its own words', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(one()));
    final node = find.semantics.byLabel('Volume');
    expect(
      node,
      isSemantics(
        label: 'Volume',
        value: '5 of 10',
        isSlider: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    t.semantics.decrease(node);
    await t.pumpAndSettle();
    expect(value, closeTo(.45, 1e-9));
    await t.pumpWidget(stage(one(enabled: false)));
    expect(
      node,
      isSemantics(isSlider: true, isEnabled: false, hasIncreaseAction: false),
    );
    heard.dispose();
  });

  testWidgets(
    'a click on the line fetches the knob, which stays with the mouse; a finger takes only the knob',
    (t) async {
      await t.pumpWidget(GlassSizes.touch(child: stage(one())));
      final line = t.getCenter(it), far = Offset(placeOf(t, .9), line.dy);
      await t.tapAt(far);
      await t.pumpAndSettle();
      expect((value, told.length), (.5, 0));
      final mouse = await t.startGesture(far, kind: PointerDeviceKind.mouse);
      expect(value, closeTo(.9, 1e-9));
      // It comes fast but doesn't jump.
      final places = [knob(t)];
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        places.add(knob(t));
      }
      for (var i = 1; i < places.length; i++) {
        expect(places[i], greaterThanOrEqualTo(places[i - 1]));
        expect(places[i] - places[i - 1], lessThan(30));
      }
      expect(places.last, closeTo(far.dx, .1));
      for (var i = 1; i <= 10; i++) {
        await mouse.moveBy(const Offset(-12, 0));
        await t.pump(const Duration(milliseconds: 16));
        expect(knob(t), closeTo(far.dx - 12 * i, .1));
      }
      await mouse.moveBy(Offset.zero, timeStamp: const Duration(seconds: 1));
      await mouse.up(timeStamp: const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(knob(t), closeTo(far.dx - 120, .1));
      expect(told, ['start 0.50', 'end ${value.toStringAsFixed(2)}']);
    },
    // On an iPad a click on the line moves nothing (pad_pointer_test).
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a finger finds it 40 points high, and feels either end once', (
    t,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var felt = 0;
    await t.pumpWidget(
      stage(
        RawHapticsScope(
          haptics: RawHaptics(selectionChanged: () => felt++),
          child: one(),
        ),
      ),
    );
    expect(t.getSize(it), const Size(wide, 40));
    final finger = await t.startGesture(
      Offset(placeOf(t, .5), t.getRect(it).top + 1),
    );
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(12, 0));
    }
    expect((value, felt), (1, 1));
    for (var i = 0; i < 40; i++) {
      await finger.moveBy(const Offset(-12, 0));
    }
    expect((value, felt), (0, 2));
    await finger.up();
    await t.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('disabled, it is seen at half its strength and no key moves it', (
    t,
  ) async {
    await ready(t);
    Future<(int, int)> tones({required bool enabled}) async {
      await t.pumpWidget(
        stage(
          one(enabled: enabled, color: const Color(0xFF000000)),
          color: const Color(0xFFE8E8E8),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      return (
        seen.colour(t.getRect(it).centerLeft + const Offset(40, 0))[0],
        seen.colour(t.getCenter(it))[0],
      );
    }

    expect(await tones(enabled: true), (0, 255));
    final (line, knob) = await tones(enabled: false);
    expect(line, closeTo(232 / 2, 1));
    expect(knob, closeTo((232 + 255) / 2, 1));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect((value, t.binding.hasScheduledFrame), (.5, false));
  });

  testWidgets(
    'a pointer over it marks nothing before a press, the keyboard shows a ring on the knob that goes with it',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(one(), color: const Color(0xFFC0C0C0)));
      final rest = await see(t), middle = t.getCenter(it);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(middle + const Offset(100, 0));
      await t.pumpAndSettle();
      expect(
        (await see(t)).changed(rest, by: 0),
        Rect.zero,
        reason: 'as on an iPad: only a desktop tints the knob',
      );
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest, by: 0), Rect.zero);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.pumpAndSettle();
      final ring = await see(t), top = Offset(knob(t), middle.dy - 12);
      expect(ring.colour(top + const Offset(0, .5)), [0, 136, 255]);
      expect(ring.colour(top + const Offset(0, 2.5)), [143, 194, 239]);
    },
  );
}
