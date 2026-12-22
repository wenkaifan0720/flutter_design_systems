import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);

  Future<Offset> middle(WidgetTester t) async =>
      t.getCenter(find.byType(CustomPaint).last);

  testWidgets('clear: a grey ring and the page inside it', (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(GlassCheckCircle(value: false, onChanged: (_) {}), color: white),
    );
    final seen = await see(t), c = await middle(t);
    expect(seen.colour(c), [255, 255, 255]);
    // On the ring, 1.5 points wide just inside the edge of 11: the tertiary grey over white.
    final ring = seen.colour(c + const Offset(0, -10.4));
    expect(ring[0], inInclusiveRange(185, 210));
    expect(ring[2], inInclusiveRange(185, 212));
    expect(seen.colour(c + const Offset(0, -12.5)), [255, 255, 255]);
  });

  testWidgets(
    'checked: a disc of the accent with a white checkmark, in light and dark',
    (t) async {
      await ready(t);
      for (final (brightness, page, blue) in [
        (Brightness.light, white, [0x00, 0x88, 0xFF]),
        (Brightness.dark, black, [0x00, 0x91, 0xFF]),
      ]) {
        await t.pumpWidget(
          stage(
            GlassCheckCircle(value: true, onChanged: (_) {}),
            color: page,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t), c = await middle(t);
        expect(
          seen.colour(c + const Offset(0, -7)),
          blue,
          reason: '$brightness',
        );
        expect(
          seen.colour(c + const Offset(-1.5, 4.3)),
          everyElement(greaterThan(240)),
          reason: '$brightness: the checkmark',
        );
        expect(
          seen.colour(c + const Offset(0, -12.5)),
          [page.r, page.g, page.b].map((v) => (v * 255).round()).toList(),
        );
      }
    },
  );

  testWidgets('a tap turns it; it grows from its middle', (t) async {
    await ready(t);
    var value = false;
    final turns = <bool>[];
    await t.pumpWidget(
      stage(
        StatefulBuilder(
          builder: (context, setState) => GlassCheckCircle(
            value: value,
            onChanged: (next) {
              turns.add(next);
              setState(() => value = next);
            },
          ),
        ),
        color: white,
      ),
    );
    await t.tap(find.byType(GlassCheckCircle));
    await t.pump();
    final half = await see(t, const Duration(milliseconds: 60)),
        c = await middle(t);
    // Part of the way: the middle is blue already, the edge not yet.
    expect(half.colour(c + const Offset(0, -2))[0], lessThan(40));
    expect(half.colour(c + const Offset(0, -10.4))[0], greaterThan(150));
    await t.pumpAndSettle();
    expect(turns, [true]);
    await t.tap(find.byType(GlassCheckCircle));
    await t.pumpAndSettle();
    expect(turns, [true, false]);
  });

  testWidgets(
    'it takes a finger anywhere in 44 points, and grows with the text',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(GlassCheckCircle(value: false, onChanged: (_) {})),
      );
      expect(t.getSize(find.byType(GlassCheckCircle)), const Size(44, 44));
      expect(t.getSize(find.byType(CustomPaint).last), const Size(22, 22));
      // As Apple's list draws it beside body text of each size: in step with the text up to 23 points, then 28.4 at 28 and 41.8 at 53.
      for (final (body, across) in [
        (22.1, 22 * 1.3),
        (23.0, 22 * 23 / 17),
        (28.0, 28.4),
        (40.0, 32.0),
        (53.0, 41.8),
      ]) {
        await t.pumpWidget(
          stage(
            GlassCheckCircle(value: false, onChanged: (_) {}),
            text: body / 17,
          ),
        );
        expect(
          t.getSize(find.byType(CustomPaint).last).width,
          closeTo(across, .01),
          reason: 'beside $body points of text',
        );
      }
    },
  );

  testWidgets(
    'a screen reader hears a checkbox, checked or not, and can turn it',
    (t) async {
      final semantics = t.ensureSemantics();
      await ready(t);
      var value = false;
      await t.pumpWidget(
        stage(
          StatefulBuilder(
            builder: (context, setState) => GlassCheckCircle(
              value: value,
              semanticLabel: 'Done',
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      final node = find.semantics.byLabel('Done');
      expect(
        t.getSemantics(find.byType(GlassCheckCircle)),
        matchesSemantics(
          label: 'Done',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      t.semantics.tap(node);
      await t.pumpAndSettle();
      expect(value, isTrue);
      expect(
        t
            .getSemantics(find.byType(GlassCheckCircle))
            .getSemanticsData()
            .flagsCollection
            .isChecked,
        CheckedState.isTrue,
      );
      await t.pumpWidget(
        stage(
          const GlassCheckCircle(
            value: true,
            semanticLabel: 'Done',
            onChanged: null,
          ),
        ),
      );
      expect(
        t
            .getSemantics(find.byType(GlassCheckCircle))
            .getSemanticsData()
            .flagsCollection
            .isEnabled,
        Tristate.isFalse,
      );
      semantics.dispose();
    },
  );

  testWidgets('Space turns it from the keyboard, with the ring shown', (
    t,
  ) async {
    await ready(t);
    final turns = <bool>[];
    await t.pumpWidget(
      stage(
        GlassCheckCircle(value: false, autofocus: true, onChanged: turns.add),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(turns, [true]);
  });

  testWidgets(
    'the keyboard ring lies round the disc, clear of it, so a checked one shows it too',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          GlassCheckCircle(value: true, autofocus: true, onChanged: (_) {}),
          color: white,
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final c = t.getCenter(find.byType(GlassCheckCircle)), seen = await see(t);
      // The disc's edge is 11 from the middle; the ring's accent 14 to 15 out, its pale band 12 to 13.
      expect(seen.colour(c + const Offset(14.5, 0))[2], greaterThan(200));
      expect(seen.colour(c + const Offset(14.5, 0))[0], lessThan(60));
      expect(seen.colour(c + const Offset(12.5, 0))[0], greaterThan(120));
      expect(seen.colour(c + const Offset(9, 0)), [0, 0x88, 0xFF]);
    },
  );

  testWidgets("one that can't be used is faint and takes no tap", (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(const GlassCheckCircle(value: true, onChanged: null), color: white),
    );
    await t.pumpAndSettle();
    final seen = await see(t), c = await middle(t);
    // Half the blue over white.
    expect(
      seen.colour(c + const Offset(0, -7)),
      [128, 196, 255].map((v) => inInclusiveRange(v - 3, v + 3)).toList(),
    );
    await t.tap(find.byType(GlassCheckCircle), warnIfMissed: false);
  });

  testWidgets(
    'done, as Reminders: a wider grey ring when clear; checked, a ring of the accent round a dot of it, in light and dark',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          GlassCheckCircle(
            value: false,
            onChanged: (_) {},
            style: GlassCheckCircleStyle.completion,
          ),
          color: white,
        ),
      );
      var seen = await see(t), c = await middle(t);
      // 1.8 points wide: grey at 9.6 from the middle, where the chosen circle's ring of 1.5 has not begun.
      expect(
        seen.colour(c + const Offset(0, -9.6))[0],
        inInclusiveRange(185, 215),
      );
      expect(seen.colour(c), [255, 255, 255]);
      for (final (brightness, page, blue) in [
        (Brightness.light, white, [0x00, 0x88, 0xFF]),
        (Brightness.dark, black, [0x00, 0x91, 0xFF]),
      ]) {
        await t.pumpWidget(
          stage(
            GlassCheckCircle(
              value: true,
              onChanged: (_) {},
              style: GlassCheckCircleStyle.completion,
            ),
            color: page,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        seen = await see(t);
        c = await middle(t);
        final ground = [
          page.r,
          page.g,
          page.b,
        ].map((v) => (v * 255).round()).toList();
        expect(
          seen.colour(c),
          blue,
          reason: '$brightness: the dot, with no checkmark',
        );
        expect(
          seen.colour(c + const Offset(0, -4.3)),
          blue,
          reason: '$brightness',
        );
        expect(
          seen.colour(c + const Offset(0, -8.4)),
          ground,
          reason: '$brightness: the gap',
        );
        final ring = seen.colour(c + const Offset(0, -10.1));
        expect(ring[0], lessThan(30), reason: '$brightness: the ring');
        expect(ring[2], greaterThan(235), reason: '$brightness: the ring');
      }
    },
  );
}
