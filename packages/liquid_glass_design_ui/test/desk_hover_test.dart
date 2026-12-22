import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;
import 'package:ui_core/ui_core.dart' show RawPlatformScope, RawRangeValues;

import 'scene.dart';

// On a desktop a pointer over a knob or over the button of a menu tints it at once, as it tints any button, and lifts nothing. On an iPad
// nothing marks it before a press. A press lifts it everywhere.
void main() {
  SceneBinding.instance;
  final knobs = <String, Widget>{
    'switch': GlassSwitch(value: false, onChanged: (_) {}),
    'slider': SizedBox(
      width: 300,
      child: GlassSlider(value: .5, onChanged: (_) {}),
    ),
    'range slider': SizedBox(
      width: 300,
      child: GlassRangeSlider(
        values: const RawRangeValues(.2, .8),
        onChanged: (_) {},
      ),
    ),
  };
  Widget on(TargetPlatform platform, Widget part) => RawPlatformScope(
    platform: platform,
    // An iPad's window, not an iPhone's.
    child: stage(
      part,
      color: const Color(0xFFC0C0C0),
      size: const Size(1024, 768),
    ),
  );
  List<LensMotion> lenses(WidgetTester t) => [
    for (final e in find.byType(LensPane).evaluate())
      (e.widget as LensPane).motion,
  ];

  for (final (platform, desk) in [
    (TargetPlatform.macOS, true),
    (TargetPlatform.iOS, false),
  ]) {
    for (final MapEntry(key: name, value: part) in knobs.entries) {
      testWidgets(
        'on ${platform.name} a pointer over a $name ${desk ? 'tints its knob at once and lifts nothing' : 'marks nothing'}',
        (t) async {
          await ready(t);
          await t.pumpWidget(on(platform, part));
          await t.pumpAndSettle();
          final rest = await see(t),
              sizes = [for (final m in lenses(t)) m.body];
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(
            t.getCenter(
              find.byType(
                part is SizedBox ? part.child!.runtimeType : part.runtimeType,
              ),
            ),
          );
          await t.pump();
          final first = lenses(t);
          expect(
            first.map((m) => m.tint).reduce((a, b) => a + b),
            desk ? 1 : 0,
            reason: 'at once',
          );
          await t.pumpAndSettle();
          final over = lenses(t), seen = (await see(t)).changed(rest, by: 0);
          expect([for (final m in over) m.body], sizes);
          if (desk) {
            expect(seen.isEmpty, isFalse);
            expect(over.map((m) => m.tint).reduce((a, b) => a + b), 1);
          } else {
            expect(seen, Rect.zero);
          }
          await mouse.moveTo(Offset.zero);
          await t.pumpAndSettle();
          expect((await see(t)).changed(rest, by: 0), Rect.zero);
          await mouse.removePointer();
        },
      );
    }

    testWidgets(
      'on ${platform.name} a pointer over the button of a menu ${desk ? 'tints it at once and lifts nothing' : 'marks nothing'}',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          on(
            platform,
            GlassMenu(
              semanticLabel: 'More',
              items: [GlassMenuItem(label: 'Copy', onSelected: () {})],
              child: const SizedBox.square(dimension: 44),
            ),
          ),
        );
        await t.pumpAndSettle();
        final rest = await see(t), button = t.getRect(find.byType(GlassMenu));
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(button.center);
        await t.pump();
        final shown = (await see(t, Duration.zero)).changed(rest);
        if (desk) {
          expect(
            button.contains(shown.center) && !shown.isEmpty,
            isTrue,
            reason: 'at once: $shown',
          );
        }
        await t.pumpAndSettle();
        final pose = t
            .widget<GlassPane>(
              find
                  .descendant(
                    of: find.byType(GlassMenu),
                    matching: find.byType(GlassPane),
                  )
                  .first,
            )
            .motion!
            .pose;
        final seen = (await see(t)).changed(rest, by: 0);
        expect((pose.scaleX, pose.scaleY), (1, 1));
        if (desk) {
          expect(
            button.inflate(.5).contains(seen.topLeft) &&
                button.inflate(.5).contains(seen.bottomRight) &&
                !seen.isEmpty,
            isTrue,
            reason: '$seen in $button',
          );
        } else {
          expect(seen, Rect.zero);
        }
        await mouse.moveTo(Offset.zero);
        await t.pumpAndSettle();
        expect((await see(t)).changed(rest, by: 0), Rect.zero);
        await mouse.removePointer();
      },
    );
  }
}
