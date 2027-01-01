import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

void main() {
  SceneBinding.instance;

  testWidgets(
    "its shadow is a rounded box's, which every phone blurs at once",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          const SizedBox(
            width: 300,
            child: GlassCard(child: Text('Ridge path')),
          ),
        ),
      );
      // The blur of another outline is made anew in every frame, in passes of its own.
      expect(
        find.byType(GlassCard),
        paints..rrect(color: const Color(0x22000000)),
      );
      expect(
        find.byType(GlassCard),
        isNot(
          paints..something(
            (method, arguments) =>
                method == #drawPath &&
                (arguments[1] as Paint).maskFilter != null,
          ),
        ),
      );
    },
  );
  const page = Color(0xFFF2F2F7);
  Widget trail({
    VoidCallback? onPressed,
    bool enabled = true,
    String? semanticLabel,
  }) => SizedBox(
    width: 300,
    child: GlassCard(
      onPressed: onPressed,
      enabled: enabled,
      semanticLabel: semanticLabel,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text('Ridge path'), Text('Along the ridge to the lookout.')],
      ),
    ),
  );

  testWidgets(
    'a white card on the page, black in the dark, with a shadow under it; its words sit 16 points in',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(trail(), color: page));
      final card = t.getRect(find.byType(GlassCard));
      expect(
        t.getTopLeft(find.text('Ridge path')) - card.topLeft,
        const Offset(16, 16),
      );
      var seen = await see(t);
      expect(seen.colour(card.bottomCenter - const Offset(0, 6)), [
        255,
        255,
        255,
      ]);
      final under = seen.colour(card.bottomCenter + const Offset(0, 6));
      expect(
        under[0],
        lessThan(236),
        reason: 'the shadow darkens the page under it: $under',
      );
      expect(
        seen.colour(card.topLeft + const Offset(1, 1))[0],
        lessThan(245),
        reason: 'the corner is rounded off: the page shows there, not the card',
      );
      await t.pumpWidget(
        stage(
          trail(),
          color: const Color(0xFF000000),
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      seen = await see(t);
      expect(seen.colour(card.bottomCenter - const Offset(0, 6)), [28, 28, 30]);
    },
  );

  testWidgets('without its shadow it looks as a list\'s card does', (t) async {
    await ready(t);
    Widget pair(Widget child) => stage(
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 300, child: child),
      ),
      color: page,
    );
    await t.pumpWidget(
      pair(
        // As much room over and under it as a list's card has.
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 17.5),
          child: GlassCard(
            shadow: false,
            padding: EdgeInsets.zero,
            child: SizedBox(height: 80, width: 300),
          ),
        ),
      ),
    );
    final card = t.getRect(find.byType(GlassCard)), alone = await see(t);
    await t.pumpWidget(
      pair(
        const GlassListSection(
          margin: EdgeInsets.zero,
          children: [SizedBox(height: 80)],
        ),
      ),
    );
    final listed = await see(t);
    var most = 0;
    for (var x = card.left - 10; x < card.right + 10; x++) {
      for (var y = card.top - 10; y < card.bottom + 30; y++) {
        final a = alone.colour(Offset(x, y)), b = listed.colour(Offset(x, y));
        for (var i = 0; i < 3; i++) {
          most = math.max(most, (a[i] - b[i]).abs());
        }
      }
    }
    expect(
      most,
      lessThan(8),
      reason: 'up to 6 where a corner is smoothed; a shadow makes it over 20',
    );
  });

  testWidgets(
    'one that presses: on a desktop a wash under a pointer, deeper while pressed; a tap, Enter and Space press it',
    (t) async {
      await ready(t);
      var presses = 0;
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: stage(trail(onPressed: () => presses++), color: page),
        ),
      );
      final card = t.getRect(find.byType(GlassCard)),
          spot = card.center + const Offset(120, 0);
      expect((await see(t)).colour(spot), [255, 255, 255]);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(spot);
      await t.pumpAndSettle();
      expect(
        (await see(t)).colour(spot)[0],
        closeTo(245, 1),
        reason: '4 % of black',
      );
      await mouse.down(spot);
      await t.pumpAndSettle();
      expect(
        (await see(t)).colour(spot)[0],
        closeTo(230, 1),
        reason: '10 % of black',
      );
      await mouse.up();
      await t.pumpAndSettle();
      expect(presses, 1);
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      expect((await see(t)).colour(spot), [255, 255, 255]);
      await mouse.removePointer();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).colour(card.centerLeft - const Offset(2, 0));
      expect(
        ring[2],
        greaterThan(ring[0] + 100),
        reason: 'the accent ring at its edge: $ring',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(presses, 3);
    },
  );

  testWidgets(
    'one that can not be used is at half its strength and takes no press',
    (t) async {
      var presses = 0;
      await t.pumpWidget(
        stage(trail(onPressed: () => presses++, enabled: false), color: page),
      );
      await t.pumpAndSettle();
      await t.tap(find.byType(GlassCard));
      expect(presses, 0);
      final faint = t.layers
          .whereType<OpacityLayer>()
          .map((l) => l.alpha)
          .where((a) => a != null && a < 255);
      expect(faint.single, 128);
    },
  );

  testWidgets(
    'a screen reader hears its words, as one button when it presses; or its name alone',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(trail(), color: page));
      expect(
        t.getSemantics(find.byType(GlassCard)),
        matchesSemantics(label: 'Ridge path\nAlong the ridge to the lookout.'),
      );
      await t.pumpWidget(stage(trail(onPressed: () {}), color: page));
      expect(
        t.getSemantics(find.byType(GlassCard)),
        matchesSemantics(
          label: 'Ridge path\nAlong the ridge to the lookout.',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await t.pumpWidget(
        stage(
          trail(onPressed: () {}, semanticLabel: 'Ridge path, 5.8 km'),
          color: page,
        ),
      );
      expect(
        t.getSemantics(find.byType(GlassCard)).label,
        'Ridge path, 5.8 km',
      );
      heard.dispose();
    },
  );

  testWidgets(
    'its content is clipped to its corners, and right to left it lays out from the right',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          const SizedBox(
            width: 200,
            height: 120,
            child: GlassCard(
              padding: EdgeInsets.zero,
              child: ColoredBox(
                color: Color(0xFFFF0000),
                child: SizedBox.expand(),
              ),
            ),
          ),
          color: page,
        ),
      );
      final card = t.getRect(find.byType(GlassCard)), seen = await see(t);
      expect(seen.colour(card.center), [255, 0, 0]);
      expect(
        seen.colour(card.topLeft + const Offset(1, 1)),
        isNot([255, 0, 0]),
        reason: 'the corner is clipped',
      );
      await t.pumpWidget(stage(trail(), color: page, way: TextDirection.rtl));
      final rtl = t.getRect(find.byType(GlassCard));
      expect(rtl.right - t.getTopRight(find.text('Ridge path')).dx, 16);
    },
  );
}
