import 'package:flutter/foundation.dart';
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

  final button = find.byType(GlassButton);
  Rect pane(WidgetTester t) => t.getRect(find.byType(Glass));

  testWidgets(
    'a tap, Enter and Space do what it is for, a long press something else',
    (t) async {
      var taps = 0, longs = 0;
      await t.pumpWidget(
        stage(
          GlassButton(
            onPressed: () => taps++,
            onLongPress: () => longs++,
            child: const Text('Save'),
          ),
        ),
      );
      await t.tap(button);
      expect(taps, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 3);
      await t.longPress(button);
      expect((taps, longs), (3, 1));
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'a screen reader hears its name, what it is and whether it is on',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(
        stage(GlassButton(onPressed: () {}, child: const Text('Save'))),
      );
      expect(
        t.getSemantics(find.text('Save')),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      await t.pumpWidget(
        stage(const GlassButton(onPressed: null, child: Text('Save'))),
      );
      expect(
        t.getSemantics(find.text('Save')),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      await t.pumpWidget(
        stage(
          GlassButton.round(
            onPressed: () {},
            semanticLabel: 'Close',
            icon: const SizedBox.square(dimension: 22),
          ),
        ),
      );
      expect(
        find.semantics.byLabel('Close'),
        isSemantics(label: 'Close', isButton: true, hasTapAction: true),
      );
      heard.dispose();
    },
  );

  testWidgets('off, or not there, it answers nothing', (t) async {
    final heard = t.ensureSemantics();
    var taps = 0;
    for (final it in [
      const GlassButton(onPressed: null, child: Text('Save')),
      GlassButton(
        onPressed: () => taps++,
        shown: false,
        child: const Text('Save'),
      ),
    ]) {
      await t.pumpWidget(stage(it));
      await t.pumpAndSettle();
      await t.tap(button, warnIfMissed: false);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(Focus.of(t.element(find.text('Save'))).hasPrimaryFocus, isFalse);
    }
    expect(taps, 0);
    expect(find.semantics.byLabel('Save'), findsNothing);
    heard.dispose();
  });

  testWidgets("its sizes are Apple's, and a finger has at least 40 points", (
    t,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    for (final (size, height) in const [
      (GlassButtonSize.small, 25.0),
      (GlassButtonSize.medium, 31.0),
      (GlassButtonSize.large, 47.0),
    ]) {
      await t.pumpWidget(
        stage(
          GlassButton(onPressed: () {}, size: size, child: const Text('Save')),
        ),
      );
      // The test's letters are as high as their size, a real font's lines a fifth higher.
      expect(pane(t).height, height);
      expect(t.getSize(button).height, height < 40 ? 40 : height);
    }
    await t.pumpWidget(
      stage(
        GlassButton.round(
          onPressed: () {},
          semanticLabel: 'Close',
          icon: const SizedBox.shrink(),
        ),
      ),
    );
    expect(pane(t).size, const Size.square(44));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('with text at 200 % it grows, and cuts no word', (t) async {
    for (final words in const [
      'Save',
      'Share this photo with everyone in the group',
    ]) {
      await t.pumpWidget(
        stage(
          GlassButton(
            onPressed: () {},
            icon: const SizedBox.square(dimension: 20),
            child: Text(words),
          ),
        ),
      );
      final before = pane(t).size;
      await t.pumpWidget(
        stage(
          GlassButton(
            onPressed: () {},
            icon: const SizedBox.square(dimension: 20),
            child: Text(words),
          ),
          text: 2,
        ),
      );
      final text = t.renderObject<RenderParagraph>(find.text(words)),
          glass = pane(t);
      expect(glass.height, greaterThan(before.height + 10));
      expect(text.didExceedMaxLines, isFalse);
      expect(
        text.size.width,
        greaterThanOrEqualTo(text.getMinIntrinsicWidth(double.infinity)),
      );
      expect(
        glass.contains(t.getTopLeft(find.text(words))) &&
            glass.contains(t.getBottomRight(find.text(words))),
        isTrue,
      );
    }
    Widget round(double text) => stage(
      GlassButton.round(
        onPressed: () {},
        semanticLabel: 'Close',
        icon: const SizedBox.shrink(),
      ),
      text: text,
    );
    await t.pumpWidget(round(2));
    expect(pane(t).size, const Size.square(66));
  });

  testWidgets('a word without room gets smaller and stays whole', (t) async {
    Widget it(double width) => stage(
      SizedBox(
        width: width,
        child: GlassButton(
          onPressed: () {},
          child: const Text('Share photographs'),
        ),
      ),
      text: 2,
    );
    await t.pumpWidget(it(440));
    // Two lines: the words are 170 and 374 points wide.
    expect(t.getSize(find.byType(RichText)).height, 68);
    for (final width in [420.0, 300.0, 120.0]) {
      await t.pumpWidget(it(width));
      final words = find.byType(RichText), glass = pane(t);
      expect(
        t.renderObject<RenderBox>(words).size.height,
        68,
        reason: '$width',
      );
      expect(t.getSize(button).width, width);
      expect(
        glass.contains(t.getTopLeft(words)) &&
            glass.contains(t.getBottomRight(words)),
        isTrue,
        reason: '$width',
      );
      expect(t.getCenter(words).dx, closeTo(glass.center.dx, .5));
    }
    // An icon gets smaller with them.
    const icon = Key('icon');
    await t.pumpWidget(
      stage(
        SizedBox(
          width: 120,
          child: GlassButton(
            onPressed: () {},
            icon: const SizedBox.square(key: icon, dimension: 40),
            child: const Text('Share'),
          ),
        ),
        text: 2,
      ),
    );
    expect(
      t.getRect(find.byKey(icon)).width / 40,
      closeTo(t.getRect(find.byType(RichText)).width / 170, .001),
    );
    expect(t.getRect(find.byKey(icon)).width, inExclusiveRange(15, 25));
    expect(t.takeException(), isNull);
  });

  for (final rtl in [false, true]) {
    testWidgets(
      'larger than its icon and words, it has them in its middle together${rtl ? ', right to left' : ''}',
      (t) async {
        const icon = Key('icon');
        for (final (what, symbol) in [
          ('words alone', null),
          (
            'an icon and words',
            const SizedBox(key: icon, width: 20, height: 20),
          ),
        ]) {
          for (final size in [const Size(320, 34), const Size(320, 90)]) {
            await t.pumpWidget(
              stage(
                Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: SizedBox.fromSize(
                    size: size,
                    child: GlassButton(
                      onPressed: () {},
                      icon: symbol,
                      child: const Text('Stop'),
                    ),
                  ),
                ),
              ),
            );
            await t.pump();
            expect(pane(t).size, size, reason: what);
            var held = t.getRect(find.text('Stop'));
            if (symbol != null) {
              final sign = t.getRect(find.byKey(icon));
              expect(sign.center.dx < held.center.dx, !rtl, reason: what);
              held = held.expandToInclude(sign);
            }
            expect(held.width, lessThan(120), reason: what);
            expect(held.center.dx, closeTo(pane(t).center.dx, .01));
            expect(held.center.dy, closeTo(pane(t).center.dy, .01));
          }
        }
      },
    );
  }

  testWidgets('from right to left the icon comes first on the right', (
    t,
  ) async {
    const icon = SizedBox.square(key: Key('icon'), dimension: 20);
    for (final way in TextDirection.values) {
      await t.pumpWidget(
        stage(
          GlassButton(onPressed: () {}, icon: icon, child: const Text('Save')),
          way: way,
        ),
      );
      final i = t.getCenter(find.byKey(const Key('icon'))).dx,
          w = t.getCenter(find.text('Save')).dx;
      expect(i < w, way == TextDirection.ltr);
    }
  });

  testWidgets(
    'the keyboard shows where it is by two rings along the edge, a finger leaves none',
    (t) async {
      await ready(t);
      Widget it(GlassAccent? accent) => stage(
        GlassButton(
          onPressed: () {},
          shape: const GlassShape.rounded(20),
          size: GlassButtonSize.large,
          child: const SizedBox(width: 100, height: 20),
        ),
        accent: accent,
      );
      await t.pumpWidget(it(null));
      final rest = await see(t), box = pane(t);
      await t.tap(button);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      final ring = await see(t);
      for (final (at, way) in [
        (box.topCenter, const Offset(0, 1)),
        (box.bottomCenter, const Offset(0, -1)),
        (box.centerLeft, const Offset(1, 0)),
        (box.centerRight, const Offset(-1, 0)),
      ]) {
        expect(ring.colour(at + way * 1.0 - way / 2), [
          0,
          136,
          255,
        ], reason: '$at');
        expect(ring.colour(at + way * 3.0 - way / 2), [
          143,
          194,
          239,
        ], reason: '$at');
        expect(
          ring.colour(at + way * 5.5),
          rest.colour(at + way * 5.5),
          reason: '$at',
        );
      }
      expect(
        box.contains(ring.changed(rest).topLeft) &&
            box.contains(ring.changed(rest).bottomRight - const Offset(1, 1)),
        isTrue,
      );
      await t.pumpWidget(it(GlassAccent.from(const Color(0xFFFF6000))));
      expect((await see(t)).colour(box.topCenter + const Offset(0, .5)), [
        255,
        96,
        0,
      ]);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(
        (await see(t)).colour(box.topCenter + const Offset(0, .5)),
        rest.colour(box.topCenter + const Offset(0, .5)),
      );
    },
  );

  testWidgets(
    'on a desktop a pointer darkens all of it at once; on an iPad nothing; off, nothing',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final desk = platform == TargetPlatform.macOS;
        for (final on in [true, false]) {
          await mouse.moveTo(Offset.zero);
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: platform,
                child: GlassButton(
                  key: ValueKey((platform, on)),
                  onPressed: on ? () {} : null,
                  size: GlassButtonSize.large,
                  child: const SizedBox(width: 60, height: 20),
                ),
              ),
              color: const Color(0xFFFFFFFF),
              size: const Size(1024, 768),
            ),
          );
          await t.pumpAndSettle();
          final rest = await see(t),
              box = pane(t),
              side = box.center + Offset(box.width / 2 - 12, 0);
          await mouse.moveTo(box.center);
          final first = await see(t);
          await t.pumpAndSettle();
          final over = await see(t);
          if (!on || !desk) {
            expect(
              (first.changed(rest, by: 0), over.changed(rest, by: 0)),
              (Rect.zero, Rect.zero),
              reason: '${on ? 'on' : 'off'} on $platform',
            );
            continue;
          }
          // Black at 4.6 %: about 11 levels under glass that is all but white.
          expect(rest.at(side) - over.at(side), inInclusiveRange(9, 13));
          expect(
            over.changed(rest, by: 2),
            rectMoreOrLessEquals(box, epsilon: 1.1),
          );
          expect(first.at(side), over.at(side), reason: 'at once');
          await mouse.moveTo(Offset.zero);
          expect(
            (await see(t)).changed(rest, by: 0),
            Rect.zero,
            reason: 'gone at once',
          );
        }
      }
    },
  );

  testWidgets("off, its dye is gone, as on Apple's", (t) async {
    await ready(t);
    // Apple's blue and yellow button of 34 points when they are off, over 232 and 32.
    for (final (brightness, over, dye, tone) in const [
      (Brightness.light, 0xFFE8E8E8, 0xFF0088FF, 215),
      (Brightness.light, 0xFFE8E8E8, 0xFFFFCC00, 217),
      (Brightness.dark, 0xFF202020, 0xFF0091FF, 80),
      (Brightness.dark, 0xFF202020, 0xFFFFD60A, 110),
    ]) {
      await t.pumpWidget(
        stage(
          GlassButton(
            onPressed: null,
            tint: Color(dye),
            child: const SizedBox(width: 42, height: 20),
          ),
          color: Color(over),
          brightness: brightness,
        ),
      );
      await t.pumpAndSettle();
      final seen = (await see(t)).colour(pane(t).center);
      for (final c in seen) {
        expect(
          c,
          closeTo(tone, 6),
          reason: '$brightness, ${Color(dye)}: $seen, Apple $tone',
        );
      }
    }
  });

  testWidgets('its words can be read on every glass', (t) async {
    Color ink() =>
        DefaultTextStyle.of(t.element(find.text('Save'))).style.color!;
    Future<Color> on({
      Brightness brightness = Brightness.light,
      GlassKind kind = GlassKind.regular,
      Color? tint,
      bool? dense,
      bool contrast = false,
      bool off = false,
    }) async {
      await t.pumpWidget(
        stage(
          GlassButton(
            key: UniqueKey(),
            onPressed: off ? null : () {},
            kind: kind,
            tint: tint,
            child: const Text('Save'),
          ),
          brightness: brightness,
          dense: dense,
          contrast: contrast,
        ),
      );
      return ink();
    }

    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    expect(await on(), black);
    expect(await on(brightness: Brightness.dark), white);
    expect(await on(tint: const Color(0xFF0088FF)), white);
    expect(await on(kind: GlassKind.clear), black);
    // Clear glass is dark then.
    expect(await on(kind: GlassKind.clear, dense: true), white);
    expect(await on(kind: GlassKind.clear, contrast: true), white);
    expect((await on(off: true)).a, closeTo(.32, .01));
    expect((await on(off: true, contrast: true)).a, closeTo(.44, .01));
  });

  testWidgets(
    'off, a tinted button keeps a grey as dark as its tint, as Apple\'s in the light; light tints keep the plain grey, and the accent nearly so',
    (t) async {
      await ready(t);
      Future<double> fill(
        Color tint, {
        Brightness brightness = Brightness.light,
        bool contrast = false,
        GlassAccent? accent,
      }) async {
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 120,
              height: 44,
              child: GlassButton(
                onPressed: null,
                brightness: brightness,
                tint: tint,
                child: const SizedBox(width: 60, height: 20),
              ),
            ),
            color: const Color(0xFFE8E8E8),
            contrast: contrast,
            accent: accent,
          ),
        );
        await t.pumpAndSettle();
        return (await see(t)).at(const Offset(220, 240));
      }

      // Apple's, measured with fixed colours: red 190, purple 197, grey 213, black 153; yellow, green, orange as plain, 219.
      for (final (tint, want) in const [
        (Color(0xFFFF383C), 190.0),
        (Color(0xFFAF52DE), 197.0),
        (Color(0xFF8E8E93), 213.0),
        (Color(0xFF1C1C1E), 153.0),
      ]) {
        expect(await fill(tint), closeTo(want, 1.5), reason: '$tint');
      }
      final plain = await fill(const Color(0xFFFFCC00));
      expect(plain, closeTo(219, 1));
      expect(await fill(const Color(0xFF34C759)), plain);
      // The page's accent keeps nearly the plain grey, 215 on Apple's; the same blue as a brand colour on a page with another accent doesn't.
      expect(await fill(const Color(0xFF0088FF)), closeTo(215, 1.5));
      expect(
        await fill(
          const Color(0xFF0088FF),
          accent: GlassAccent.from(const Color(0xFF34C759)),
        ),
        closeTo(199, 1.5),
      );
      // With more contrast Apple's are 5 lighter.
      expect(
        await fill(const Color(0xFFFF383C), contrast: true),
        closeTo(195, 1.5),
      );
    },
  );
}
