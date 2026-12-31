import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart';

import 'scene.dart';

// A Mac draws its own switch and slider: Apple's sizes and colours, measured in AppKit's and SwiftUI's drawing on macOS 27 (doc/provenance.md).
void main() {
  SceneBinding.instance;
  const view = Size(320, 140), grey = Color(0xFF808080);

  // [part] on a page of [page], as a Mac or as an iPhone presents it, drawn three pixels a point.
  Future<Seen> show(
    WidgetTester t,
    Widget part, {
    required bool mac,
    Brightness brightness = Brightness.light,
    Color page = grey,
    GlassStyle? style,
  }) async {
    await ready(t, size: view);
    t.view
      ..devicePixelRatio = 3
      ..physicalSize = view * 3;
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: view,
          devicePixelRatio: 3,
          platformBrightness: brightness,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            style: style,
            child: ColoredBox(
              color: page,
              child: Center(
                child: SizedBox(
                  width: 240,
                  child: Center(
                    child: mac
                        ? GlassSizes.desktop(child: part)
                        : GlassSizes.touch(child: part),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return see(t);
  }

  // The box, in points, round the pixels of [seen] that are [like].
  Rect box(Seen seen, bool Function(List<int> c) like) {
    var l = seen.width, top = seen.height, r = -1, b = -1;
    for (var y = 0; y < seen.height; y++) {
      for (var x = 0; x < seen.width; x++) {
        if (!like(seen.colour(Offset(x.toDouble(), y.toDouble())))) continue;
        if (x < l) l = x;
        if (x > r) r = x;
        if (y < top) top = y;
        if (y > b) b = y;
      }
    }
    return r < 0
        ? Rect.zero
        : Rect.fromLTRB(l / 3, top / 3, (r + 1) / 3, (b + 1) / 3);
  }

  List<int> at(Seen seen, Offset p) => seen.colour(p * 3);
  bool white(List<int> c) => c.every((v) => v >= 250);
  bool near(List<int> c, Color to, [int by = 3]) =>
      (c[0] - (to.r * 255).round()).abs() <= by &&
      (c[1] - (to.g * 255).round()).abs() <= by &&
      (c[2] - (to.b * 255).round()).abs() <= by;
  Matcher about(double v, [double by = .7]) => closeTo(v, by);

  Widget switched(bool on) => GlassSwitch(value: on, onChanged: (_) {});

  for (final mac in [false, true]) {
    final name = mac ? 'a Mac' : 'an iPhone';
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark,
          mode = dark ? 'dark' : 'light';
      testWidgets('on ${name} a switch is drawn as there, ${mode}', (t) async {
        final on = mac
            ? const Color(0xFF007AFF)
            : (dark ? const Color(0xff30d158) : const Color(0xff34c759));
        var seen = await show(
          t,
          switched(true),
          mac: mac,
          brightness: brightness,
        );
        final track = box(seen, (c) => near(c, on, 4)), knob = box(seen, white);
        expect(
          track.size.width,
          about(mac ? 54 : 63),
          reason: 'track ${track}',
        );
        expect(
          track.size.height,
          about(mac ? 24 : 28),
          reason: 'track ${track}',
        );
        expect(knob.size.width, about(mac ? 32 : 37), reason: 'knob ${knob}');
        expect(knob.size.height, about(mac ? 20 : 24), reason: 'knob ${knob}');
        expect(track.right - knob.right, about(2), reason: 'in from the end');
        expect(knob.top - track.top, about(2), reason: 'in from the top');
        // Off, the track over a white page in the light and a black one in the dark, where the knob isn't.
        seen = await show(
          t,
          switched(false),
          mac: mac,
          brightness: brightness,
          page: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        );
        final pane = t.getRect(find.byType(LensPane));
        final off = at(
          seen,
          Offset(pane.right - pane.height / 2, pane.center.dy),
        );
        final want = mac ? (dark ? 25 : 230) : (dark ? 68 : 197);
        expect(off[0], closeTo(want, 3), reason: 'off ${off}');
      });

      testWidgets('on ${name} a slider is drawn as there, ${mode}', (t) async {
        final seen = await show(
          t,
          GlassSlider(value: .5, onChanged: (_) {}),
          mac: mac,
          brightness: brightness,
        );
        final accent = mac
            ? const Color(0xFF007AFF)
            : dark
            ? GlassAccent.blue.dark
            : GlassAccent.blue.light;
        final knob = box(seen, white),
            line = box(seen, (c) => near(c, accent, 4));
        expect(knob.size.width, about(mac ? 20 : 37), reason: 'knob ${knob}');
        expect(knob.size.height, about(mac ? 16 : 24), reason: 'knob ${knob}');
        expect(line.size.height, about(6, .5), reason: 'line ${line}');
        expect(knob.center.dy, about(line.center.dy, .5));
      });
    }

    testWidgets(
      'on ${name} a slider of steps ${mac ? 'shows each as a dot under its line' : 'shows none'}',
      (t) async {
        for (final brightness in Brightness.values) {
          final dark = brightness == Brightness.dark;
          for (final step in [null, 1.0]) {
            final seen = await show(
              t,
              GlassSlider(
                value: 4,
                min: 0,
                max: 5,
                step: step,
                onChanged: (_) {},
              ),
              mac: mac,
              brightness: brightness,
              page: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
            );
            final pane = t.getRect(find.byType(LensPane)),
                knob = mac ? 20.0 : 37.0,
                y = pane.center.dy + 7;
            for (var i = 0; i < 4; i++) {
              final x = pane.left + knob / 2 + i / 5 * (pane.width - knob);
              final c = at(seen, Offset(x, y));
              final page = dark ? 0 : 255, dot = dark ? 64 : 189;
              expect(
                c[0],
                closeTo(mac && step != null ? dot : page, 4),
                reason:
                    'step ${step}, dot ${i} at ${x}, ${c}, ${dark ? 'dark' : 'light'}',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'on ${name} a range slider of steps ${mac ? 'shows its dots, and its knobs are a slider\'s' : 'shows none'}',
      (t) async {
        final seen = await show(
          t,
          GlassRangeSlider(
            values: const RawRangeValues(2, 4),
            min: 0,
            max: 5,
            step: 1,
            onChanged: (_) {},
          ),
          mac: mac,
          page: const Color(0xFFFFFFFF),
        );
        final pane = t.getRect(find.byType(LensPane).first),
            knob = mac ? 20.0 : 37.0,
            line = box(
              seen,
              (c) => near(
                c,
                mac ? const Color(0xFF007AFF) : GlassAccent.blue.light,
                4,
              ),
            );
        final first = at(
          seen,
          Offset(pane.left + knob / 2, line.center.dy + 7),
        );
        expect(
          first[0],
          closeTo(mac ? 189 : 255, 4),
          reason: 'the first dot ${first}',
        );
        final left = t
            .widgetList<LensPane>(find.byType(LensPane))
            .first
            .motion
            .rect;
        expect(left.width * (mac ? 20 / 28 : 1), about(knob, .3));
      },
    );

    testWidgets(
      'held on ${name}, a switch\'s knob ${mac ? 'turns to glass 2.5 points past its track' : 'rises into a lens'}, and a slider\'s ${mac ? 'turns to glass where it is' : 'too'}',
      (t) async {
        await show(t, switched(false), mac: mac);
        var pane = t.getRect(find.byType(LensPane));
        final by = mac ? 24 / 28 : 1.0;
        var finger = await t.startGesture(
          Offset(pane.left + (mac ? 18 : 20.5), pane.center.dy),
          kind: mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        for (var i = 0; i < 25; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        var motion = t.widget<LensPane>(find.byType(LensPane)).motion;
        expect(motion.glass, greaterThan(.9));
        if (mac) {
          expect(
            motion.rect.width * by,
            about(41, .6),
            reason: '${motion.rect}',
          );
          expect(
            motion.rect.height * by,
            about(29, .6),
            reason: '${motion.rect}',
          );
        } else {
          expect(motion.rect.width, greaterThan(55));
        }
        await finger.up();
        await t.pumpAndSettle();

        await show(t, GlassSlider(value: .5, onChanged: (_) {}), mac: mac);
        pane = t.getRect(find.byType(LensPane));
        finger = await t.startGesture(
          pane.center,
          kind: mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        for (var i = 0; i < 25; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        motion = t.widget<LensPane>(find.byType(LensPane)).motion;
        expect(motion.glass, greaterThan(.9));
        final drawn = motion.rect.size * (mac ? 20 / 28 : 1.0);
        if (mac) {
          expect(drawn.width, about(20, .3));
          expect(drawn.height, about(16, .3));
        } else {
          expect(drawn.width, greaterThan(50));
        }
        await finger.up();
        await t.pumpAndSettle();
      },
    );
  }

  testWidgets(
    'pulled on a Mac, a switch turns as its knob passes the middle, and stays as it is let go',
    (t) async {
      final calls = <bool>[];
      Future<void> pull(double way) async {
        await show(
          t,
          GlassSwitch(value: false, onChanged: calls.add),
          mac: true,
        );
        final pane = t.getRect(find.byType(LensPane));
        final finger = await t.startGesture(
          Offset(pane.left + 18, pane.center.dy),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 1; i <= 12; i++) {
          await finger.moveBy(Offset(way / 12, 0));
          await t.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await t.pumpAndSettle();
      }

      // Past the middle of its way of 18 points, and not as far.
      await pull(12);
      expect(calls, [true]);
      calls.clear();
      await pull(7);
      expect(calls, isEmpty, reason: 'it was let go on the side it was on');
      // A click turns it.
      await t.tapAt(
        t.getCenter(find.byType(LensPane)),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(calls, [true]);
    },
  );

  for (final style in [GlassStyle.soapBubble, GlassStyle.ice]) {
    testWidgets(
      'on a Mac, held in a style of its own, a switch and a slider still answer',
      (t) async {
        for (final part in [
          switched(false),
          GlassSlider(value: .5, onChanged: (_) {}),
        ]) {
          final rest = await show(t, part, mac: true, style: style);
          final pane = t.getRect(find.byType(LensPane));
          final finger = await t.startGesture(
            part is GlassSwitch
                ? Offset(pane.left + 18, pane.center.dy)
                : pane.center,
            kind: PointerDeviceKind.mouse,
          );
          for (var i = 0; i < 25; i++) {
            await t.pump(const Duration(milliseconds: 16));
          }
          final held = await see(t);
          expect(
            held.changed(rest).isEmpty,
            isFalse,
            reason: '${part.runtimeType}',
          );
          await finger.up();
          await t.pumpAndSettle();
        }
      },
    );
  }
}
