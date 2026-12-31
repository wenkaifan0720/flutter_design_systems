import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawHaptics, RawHapticsScope;

import 'scene.dart';

// What a switch does beside its motion, which thumb_test looks at.
void main() {
  SceneBinding.instance;
  final it = find.byType(GlassSwitch);

  Widget one({
    bool on = false,
    bool enabled = true,
    void Function(bool on)? told,
    String? label = 'Warm light',
    Color? color,
  }) {
    var now = on;
    return StatefulBuilder(
      builder: (context, set) => GlassSwitch(
        value: now,
        color: color,
        semanticLabel: label,
        onChanged: !enabled
            ? null
            : (on) {
                told?.call(on);
                set(() => now = on);
              },
      ),
    );
  }

  testWidgets('Space and Enter turn it, the Tab key finds it', (t) async {
    final told = <bool>[];
    await t.pumpWidget(stage(one(told: told.add)));
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(told, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(told, [true, false]);
  });

  testWidgets('a screen reader hears what it is, its name and how it stands', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(one(on: true)));
    final node = find.semantics.byLabel('Warm light');
    expect(
      node,
      isSemantics(
        label: 'Warm light',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    t.semantics.tap(node);
    await t.pumpAndSettle();
    expect(node, isSemantics(label: 'Warm light', isToggled: false));
    await t.pumpWidget(stage(one(enabled: false)));
    expect(
      node,
      isSemantics(hasToggledState: true, isEnabled: false, hasTapAction: false),
    );
    // Words beside it name it as one.
    await t.pumpWidget(
      stage(
        MergeSemantics(
          child: Row(children: [const Text('Night'), one(label: null)]),
        ),
      ),
    );
    expect(
      find.semantics.byLabel('Night'),
      isSemantics(label: 'Night', hasToggledState: true, hasTapAction: true),
    );
    heard.dispose();
  });

  testWidgets('a finger finds it 40 points high, and feels it once', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var felt = 0;
    final told = <bool>[];
    await t.pumpWidget(
      stage(
        RawHapticsScope(
          haptics: RawHaptics(thresholdCrossed: () => felt++),
          child: one(told: told.add),
        ),
      ),
    );
    expect(t.getSize(it), const Size(63, 40));
    for (final at in [
      t.getCenter(it),
      t.getRect(it).topCenter + const Offset(0, 1),
      t.getRect(it).bottomCenter - const Offset(0, 1),
    ]) {
      await t.tapAt(at);
      await t.pumpAndSettle();
    }
    expect(told, [true, false, true]);
    expect(felt, 3);
    // Pulled over, it is felt at that point and not again when the finger leaves.
    final finger = await t.startGesture(t.getCenter(it));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(-4, 0));
    }
    expect(felt, 4);
    await finger.up();
    await t.pumpAndSettle();
    expect(told, [true, false, true, false]);
    expect(felt, 4);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on a Mac a press let go beside it leaves it as it was', (
    t,
  ) async {
    final told = <bool>[];
    await t.pumpWidget(stage(GlassSizes.desktop(child: one(told: told.add))));
    final knob = t.getRect(it).centerLeft + const Offset(14, 0);
    // AppKit's, measured: pressed, let go 100 below, it stays; back on it, it turns.
    var hold = await t.startGesture(knob, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 100));
    await hold.moveTo(knob + const Offset(0, 100));
    await t.pump(const Duration(milliseconds: 100));
    await hold.up();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    hold = await t.startGesture(knob, kind: PointerDeviceKind.mouse);
    await hold.moveTo(knob + const Offset(0, 100));
    await t.pump(const Duration(milliseconds: 100));
    await hold.moveTo(knob);
    await t.pump(const Duration(milliseconds: 100));
    await hold.up();
    await t.pumpAndSettle();
    expect(told, [true]);
    // UIKit's, filmed: a finger is never let go of, however far off it is lifted.
    hold = await t.startGesture(knob);
    await hold.moveTo(knob + const Offset(0, 100));
    await t.pump(const Duration(milliseconds: 100));
    await hold.up();
    await t.pumpAndSettle();
    expect(told, [true, false]);
  });

  testWidgets("with an iPad's sizes a mouse turns it too, let go far off", (
    t,
  ) async {
    final told = <bool>[];
    await t.pumpWidget(stage(GlassSizes.touch(child: one(told: told.add))));
    final knob = t.getRect(it).centerLeft + const Offset(14, 0);
    // UIKit's under a mouse, measured on iPadOS 27.2: let go 100 and 280 below, it turns.
    for (final below in [100.0, 280.0]) {
      final hold = await t.startGesture(knob, kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 100));
      await hold.moveTo(knob + Offset(0, below));
      await t.pump(const Duration(milliseconds: 100));
      await hold.up();
      await t.pumpAndSettle();
    }
    expect(told, [true, false]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('disabled, it is seen at half its strength and stays as it is', (
    t,
  ) async {
    await ready(t);
    const page = 232;
    Future<(int, int)> tones({required bool enabled}) async {
      await t.pumpWidget(
        stage(
          one(on: true, enabled: enabled, color: const Color(0xFF000000)),
          color: const Color(0xFFE8E8E8),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t), box = t.getRect(it);
      return (
        seen.colour(box.centerLeft + const Offset(8, 0))[0],
        seen.colour(box.centerRight - const Offset(20, 0))[0],
      );
    }

    final (track, thumb) = await tones(enabled: true);
    final (faintTrack, faintThumb) = await tones(enabled: false);
    expect((track, thumb), (0, 255));
    expect(faintTrack, closeTo((page + track) / 2, 1));
    expect(faintThumb, closeTo((page + thumb) / 2, 1));
    await t.tap(it, warnIfMissed: false);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets(
    'a pointer over it marks nothing before a press, the keyboard shows a ring',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(one(), color: const Color(0xFFC0C0C0)));
      final rest = await see(t),
          box = Rect.fromCenter(center: t.getCenter(it), width: 63, height: 28);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(box.center);
      await t.pumpAndSettle();
      expect(
        (await see(t)).changed(rest, by: 0),
        Rect.zero,
        reason: 'as on an iPad: only a desktop tints the thumb',
      );
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest, by: 0), Rect.zero);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      final ring = await see(t);
      expect(ring.colour(box.topCenter + const Offset(0, .5)), [0, 136, 255]);
      expect(ring.colour(box.topCenter + const Offset(0, 2.5)), [
        143,
        194,
        239,
      ]);
      expect(
        box.inflate(1).contains(ring.changed(rest).topLeft),
        isTrue,
        reason: 'inside',
      );
    },
  );
}
