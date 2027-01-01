import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Presses that end elsewhere than they began, in motion or at the very edge. A Mac's as AppKit's own controls answer them (macOS 27.3).
void main() {
  Future<void> show(WidgetTester t, Widget child, {bool mac = true}) async {
    await ready(t, size: const Size(800, 400));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: mac ? GlassSizes.desktop(child: child) : child,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  Future<void> after(WidgetTester t, int ms) async {
    for (var i = 0; i < ms; i += 16) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  // Goes the way through [ps] and lets go at once, still in motion, or after it has rested.
  Future<void> cast(
    WidgetTester t,
    List<Offset> ps, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int rest = 0,
  }) async {
    var at = 60;
    Duration now() => Duration(milliseconds: at);
    final hand = await t.createGesture(kind: kind);
    await hand.down(ps.first);
    await t.pump(now());
    for (var i = 1; i < ps.length; i++) {
      for (var k = 1; k <= 8; k++) {
        at += 8;
        await hand.moveTo(
          Offset.lerp(ps[i - 1], ps[i], k / 8)!,
          timeStamp: now(),
        );
        await t.pump(const Duration(milliseconds: 8));
      }
    }
    if (rest > 0) {
      at += rest;
      await t.pump(Duration(milliseconds: rest));
      await hand.moveBy(Offset.zero, timeStamp: now());
    }
    at += 4;
    await hand.up(timeStamp: now());
    await hand.removePointer();
    await after(t, 400);
  }

  group('in a bar', () {
    late String did;
    setUp(() => did = '');
    GlassBarItem item(String name) => GlassBarItem(
      icon: SizedBox(key: ValueKey(name), width: 18, height: 18),
      semanticLabel: name,
      onPressed: () => did += name,
    );
    Widget bar() => Align(
      alignment: Alignment.topCenter,
      child: GlassNavigationBar(
        title: const Text('Title'),
        trailing: [
          GlassButtonGroup(items: [item('a'), item('b'), item('c')]),
          GlassButtonGroup(items: [item('d')]),
        ],
      ),
    );

    for (final (name, mac, kind) in [
      ('a mouse, a Mac', true, PointerDeviceKind.mouse),
      ('a mouse, an iPad', false, PointerDeviceKind.mouse),
      ('a finger', false, PointerDeviceKind.touch),
    ]) {
      testWidgets('$name: every place on the glass presses a button', (
        t,
      ) async {
        await show(t, bar(), mac: mac);
        Future<String> press(Offset at) async {
          did = '';
          final hand = await t.startGesture(at, kind: kind);
          await after(t, 48);
          await hand.up();
          await after(t, 200);
          return did;
        }

        final [glass, lone] = [
          for (final group in find.byType(GlassButtonGroup).evaluate())
            t.getRect(find.byWidget(group.widget)),
        ];
        final middle = glass.center.dy;
        var said = '';
        for (var x = glass.left + 1; x < glass.right; x += 3) {
          final now = await press(Offset(x, middle));
          expect(now, hasLength(1), reason: '${x - glass.left} along it');
          if (!said.endsWith(now)) said += now;
        }
        expect(said, 'abc');
        final b = t.getCenter(find.byKey(const ValueKey('b'))).dx;
        for (final y in [glass.top + 1, glass.bottom - 1]) {
          expect(await press(Offset(b, y)), 'b');
          expect(await press(Offset(lone.center.dx, y)), 'd');
        }
        // Between two glasses there is none.
        expect(
          await press(Offset((glass.right + lone.left) / 2, middle)),
          isEmpty,
        );
        expect(await press(Offset(b, glass.bottom + 3)), isEmpty);
      });
    }

    testWidgets('a Mac\'s button is pressed as far as its glass goes', (
      t,
    ) async {
      await show(t, bar());
      final a = t.getCenter(find.byKey(const ValueKey('a'))),
          b = t.getCenter(find.byKey(const ValueKey('b')));
      for (final (to, says) in [
        (a + const Offset(0, 17), 'a'),
        (a + const Offset(0, 20), ''),
        (a - const Offset(17, 0), 'a'),
        (a - const Offset(20, 0), ''),
        (b, ''),
      ]) {
        did = '';
        await cast(t, [a, to], rest: 100);
        expect(did, says, reason: 'let go ${to - a} from its middle');
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('a slider let go in motion', () {
    late double value;
    late RawRangeValues span;
    Widget sliders() => StatefulBuilder(
      builder: (context, set) => Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 40,
            children: [
              GlassSlider(
                value: value,
                max: 100,
                onChanged: (to) => set(() => value = to),
              ),
              GlassRangeSlider(
                values: span,
                max: 100,
                onChanged: (to) => set(() => span = to),
              ),
            ],
          ),
        ),
      ),
    );
    setUp(() {
      value = 20;
      span = const RawRangeValues(20, 90);
    });
    // Where the knob is at [share] of the way.
    Offset at(WidgetTester t, Type part, double share) {
      final line = t.getRect(find.byType(part)),
          half = GlassSizes.isDesktopOf(t.element(find.byType(part)))
              ? 10.0
              : 19.0;
      return Offset(
        line.left + half + (line.width - 2 * half) * share,
        line.center.dy,
      );
    }

    testWidgets('on a Mac the knob goes with a mouse point for point, and '
        'stays where it is let go of', (t) async {
      await show(t, sliders());
      for (final part in [GlassSlider, GlassRangeSlider]) {
        final from = at(t, part, .2) + const Offset(4, 0);
        for (final by in [2.0, 30.0]) {
          value = 20;
          span = const RawRangeValues(20, 90);
          await show(t, sliders());
          await cast(t, [from, from + Offset(by, 0)], rest: 100);
          expect(
            part == GlassSlider ? value : span.start,
            moreOrLessEquals(20 + by / 2.8, epsilon: .1),
          );
        }
      }
      value = 20;
      span = const RawRangeValues(20, 90);
      await show(t, sliders());
      await cast(t, [at(t, GlassSlider, .2), at(t, GlassSlider, .5)]);
      expect(value, moreOrLessEquals(50, epsilon: .1));
      await cast(t, [at(t, GlassRangeSlider, .2), at(t, GlassRangeSlider, .5)]);
      expect(span.start, moreOrLessEquals(50, epsilon: .1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('under a finger it runs on', (t) async {
      await show(t, sliders(), mac: false);
      await cast(t, [
        at(t, GlassSlider, .2),
        at(t, GlassSlider, .5),
      ], kind: PointerDeviceKind.touch);
      expect(value, greaterThan(55));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('a Mac\'s switch', () {
    late bool on;
    Widget one() => StatefulBuilder(
      builder: (context, set) => Center(
        child: GlassSwitch(value: on, onChanged: (to) => set(() => on = to)),
      ),
    );

    testWidgets('a hand that moves a little in a click turns it', (t) async {
      for (final was in [false, true]) {
        for (final by in const [
          Offset(3, 0),
          Offset(-3, 0),
          Offset(6, 0),
          Offset(-6, 0),
          Offset(0, 6),
        ]) {
          on = was;
          await show(t, one());
          final box = t.getRect(find.byType(GlassSwitch)),
              knob = Offset(
                box.left + box.width * (was ? .75 : .25),
                box.center.dy,
              );
          await cast(t, [knob, knob + by], rest: 100);
          expect(on, !was, reason: '$was, moved by $by');
          await t.pumpWidget(const SizedBox());
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('over the middle and back, or let go beside it, it stays', (
      t,
    ) async {
      on = false;
      await show(t, one());
      final box = t.getRect(find.byType(GlassSwitch)),
          knob = Offset(box.left + box.width * .25, box.center.dy),
          far = Offset(box.left + box.width * .85, box.center.dy);
      await cast(t, [knob, far, knob], rest: 100);
      expect(on, isFalse);
      await cast(t, [knob, knob + const Offset(0, 40)], rest: 100);
      expect(on, isFalse);
      await cast(t, [knob, far], rest: 100);
      expect(on, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
