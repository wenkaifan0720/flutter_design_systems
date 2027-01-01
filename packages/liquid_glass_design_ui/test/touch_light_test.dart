import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/motion.dart';

import 'scene.dart';

// Glass under a finger turns a little lighter all over. That comes and goes so softly that nobody sees a step, whatever the finger does.
void main() {
  SceneBinding.instance;
  const size = Size(480, 140), wide = 440.0;

  Widget icon() => const SizedBox.square(dimension: 20);
  final parts = <String, Widget Function()>{
    'a button': () => GlassButton(onPressed: () {}, child: const Text('Open')),
    'a chip': () => GlassChip(
      label: const Text('Mine'),
      selected: true,
      onSelected: (_) {},
    ),
    'a group of buttons': () => GlassButtonGroup(
      items: [
        for (final word in ['Save', 'Send', 'Share'])
          GlassBarItem(semanticLabel: word, icon: icon(), onPressed: () {}),
      ],
    ),
    'a tab bar': () => GlassTabBar(
      tabs: [
        for (final word in ['Projects', 'Calendar', 'Settings', 'Library'])
          GlassTab(label: word, icon: icon()),
      ],
      index: 0,
      onChanged: (_) {},
    ),
    // Without the keyboard: this is about the light alone, and a field that types needs an Overlay and has a caret.
    'a search field': () =>
        GlassSearchField(focusNode: FocusNode(canRequestFocus: false)),
  };

  // What a finger does after it has come down. Each is done in the light and in the dark, on a page and over a photo.
  final gestures =
      <
        String,
        Future<void> Function(
          TestGesture finger,
          Future<void> Function(int) film,
        )
      >{
        'clicks': (finger, film) async {
          await film(4);
          await finger.up();
        },
        'holds, pulls away and lets go': (finger, film) async {
          await film(20);
          await finger.moveBy(const Offset(0, 30));
          await film(6);
          await finger.moveBy(const Offset(0, 60));
          await film(12);
          await finger.up();
        },
      };

  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final dark in [false, true]) {
      for (final photo in [false, true]) {
        testWidgets(
          '$name, ${dark ? 'dark' : 'light'}, over ${photo ? 'a photo' : 'a page'}',
          (t) async {
            await ready(t, size: size);
            final image = MemoryImage(
              File('example/assets/meadow.jpg').readAsBytesSync(),
            );
            final MapEntry(key: what, value: go) = gestures.entries.elementAt(
              dark == photo ? 0 : 1,
            );
            await t.pumpWidget(
              stage(
                Stack(
                  key: UniqueKey(),
                  alignment: Alignment.center,
                  children: [
                    if (photo)
                      Positioned.fill(
                        child: Image(image: image, fit: BoxFit.cover),
                      ),
                    SizedBox(
                      width: wide,
                      child: Center(
                        child: SizedBox(width: wide, child: part()),
                      ),
                    ),
                  ],
                ),
                brightness: dark ? Brightness.dark : Brightness.light,
                color: dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
                size: size,
              ),
            );
            if (photo) {
              await t.runAsync(
                () => precacheImage(image, t.element(find.byType(Image))),
              );
            }
            await t.pumpAndSettle();
            final rest = await see(t),
                box = t.getRect(find.byType(Glass).first);
            // Past the reach of the light around the finger, and clear of the rim.
            final far = Rect.fromLTRB(
              box.center.dx + 2.8 * .854 * box.shortestSide,
              box.top + 14,
              box.right - 26,
              box.bottom - 14,
            );
            expect(far.width, greaterThan(20), reason: '$box');
            var before = rest, most = 0, total = 0, at = '';
            // Words move as the glass grows: only where it is plain does every point keep its place.
            final plain = [
              for (var y = far.top; y < far.bottom; y += 2)
                for (var x = far.left; x < far.right; x += 2)
                  if ([
                    for (final to in const [
                      Offset(8, 0),
                      Offset(-8, 0),
                      Offset(4, 4),
                      Offset(-4, -4),
                      Offset(0, 8),
                      Offset(0, -8),
                    ])
                      (rest.at(Offset(x, y) + to) - rest.at(Offset(x, y)))
                          .abs(),
                  ].every((d) => d < 12))
                    Offset(x, y),
            ];
            expect(plain.length, greaterThan(20), reason: '$box');
            final film = (int count) async {
              for (var i = 0; i < count; i++) {
                // At rest one looks as the next.
                if (!t.binding.hasScheduledFrame) return;
                final now = await see(t);
                for (final p in plain) {
                  final a = before.colour(p),
                      b = now.colour(p),
                      c = rest.colour(p);
                  for (var k = 0; k < 3; k++) {
                    if ((a[k] - b[k]).abs() > most) {
                      most = (a[k] - b[k]).abs();
                      at = '$i $p $a $b';
                    }
                    total = math.max(total, (b[k] - c[k]).abs());
                  }
                }
                before = now;
              }
            };
            final finger = await t.startGesture(
              box.centerLeft + const Offset(40, 0),
              kind: PointerDeviceKind.touch,
            );
            await go(finger, film);
            await film(70);
            await t.pumpAndSettle();
            final after = await see(t);
            // The chosen chip has a colour of its own, which takes the light twice as strongly.
            expect(
              most,
              lessThanOrEqualTo(name == 'a chip' ? 5 : 3),
              reason: 'a finger $what: of $total, frame $at',
            );
            expect(total, greaterThan(2), reason: 'a finger $what');
            // What the page looks like under it is taken anew as it grows, and comes out a level off.
            expect(
              after.changed(rest, by: 1),
              Rect.zero,
              reason: 'a finger $what',
            );
          },
        );
      }
    }
  }

  testWidgets('it comes and goes by steps nobody sees, in glass of any size', (
    t,
  ) async {
    for (final (answers, sizes) in [
      (TouchLaws.new, [44.0, 60.0, 156.0, 300.0]),
      (OpenTouchLaws.new, [300.0]),
      (SheetTouchLaws.new, [120.0, 500.0]),
    ]) {
      for (final high in sizes) {
        for (final held in [1, 3, 60]) {
          final motion = GlassMotion(t, answers)
            ..set(const GlassTouch(), Size(math.max(high, 90), high));
          var before = motion.pose.lift;
          Future<void> film(int count) async {
            for (var i = 0; i < count; i++) {
              await t.pump(const Duration(microseconds: 16667));
              expect(
                (motion.pose.lift - before).abs() * 255,
                lessThan(2),
                reason: '$high high, held for $held frames',
              );
              before = motion.pose.lift;
            }
          }

          motion.press(1, const Offset(20, 20));
          await film(held);
          motion.release(1);
          // As a field does that takes the keyboard on a click: what is under way isn't cut.
          final grown = motion.pose.scaleX;
          motion.set(null, Size(math.max(high, 90), high));
          expect(motion.pose.scaleX, grown);
          await film(90);
          await t.pumpAndSettle();
          expect(motion.pose, same(GlassPose.rest));
          motion.dispose();
        }
      }
    }
  });

  testWidgets('it fades from under a finger that has opened something', (
    t,
  ) async {
    final motion = GlassMotion(t)
      ..set(const GlassTouch(), const Size(44, 44))
      ..press(1, const Offset(20, 20));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final full = motion.pose.light;
    motion.quiet();
    var before = full;
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(microseconds: 16667));
      expect(motion.pose.light, lessThanOrEqualTo(before));
      expect(before - motion.pose.light, lessThan(full / 2));
      before = motion.pose.light;
    }
    expect(motion.pose.light, lessThan(full * .02));
    motion.release(1);
    await t.pumpAndSettle();
    motion.dispose();
  });
}
