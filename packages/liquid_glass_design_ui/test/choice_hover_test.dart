import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/hover.dart' show presentsAsDesktop;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A tab bar or a segmented control under a pointer, over a photo, light and dark. The chosen place is a pill that moves between the places, so
// on no platform does a pointer mark one, before a press, during it or after it. On a desktop a click moves a segmented control's choice with no
// lens; held longer than a click, or dragged, the mouse takes the lens as a finger does, and in a Mac's bar at once. A press on tabs is a finger's on every platform. On an iPad a pointer is a finger. A key or a tap through
// semantics glides it, with no lens.
void main() {
  SceneBinding.instance;
  final photo = MemoryImage(
    File('example/assets/meadow.jpg').readAsBytesSync(),
  );
  LensMotion motion(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;
  double middle(WidgetTester t) =>
      t.getRect(find.byType(LensPane)).left + motion(t).middle;

  Widget tabs(ValueChanged<int> chose) {
    var tab = 0;
    return StatefulBuilder(
      builder: (context, set) => GlassTabBar(
        tabs: const [
          GlassTab(label: 'Today'),
          GlassTab(label: 'Places'),
          GlassTab(label: 'Glass'),
          GlassTab(label: 'You'),
        ],
        index: tab,
        onChanged: (i) => set(() => chose(tab = i)),
      ),
    );
  }

  // Short names: a strip that hasn't them all in the test's own wide letters comes in pages.
  Widget strip(ValueChanged<int> chose) {
    var tab = 0;
    return StatefulBuilder(
      builder: (context, set) => GlassTabBar.strip(
        tabs: const [
          GlassTab(label: 'Day'),
          GlassTab(label: 'Map'),
          GlassTab(label: 'Art'),
          GlassTab(label: 'You'),
        ],
        index: tab,
        onChanged: (i) => set(() => chose(tab = i)),
      ),
    );
  }

  // Upright at the side of the window.
  Widget rail(ValueChanged<int> chose) {
    var tab = 0;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: StatefulBuilder(
        builder: (context, set) => GlassTabBar.rail(
          tabs: const [
            GlassTab(label: 'Today'),
            GlassTab(label: 'Places'),
            GlassTab(label: 'Glass'),
            GlassTab(label: 'You'),
          ],
          index: tab,
          onChanged: (i) => set(() => chose(tab = i)),
        ),
      ),
    );
  }

  Widget segments(ValueChanged<int> chose) {
    var day = 0;
    return StatefulBuilder(
      builder: (context, set) => GlassSegmentedControl<int>(
        value: day,
        onChanged: (i) => set(() => chose(day = i)),
        children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
      ),
    );
  }

  // Shows [part] with nothing over it, in a window that is no higher than it needs: drawing takes most of the time.
  Future<void> show(
    WidgetTester t,
    Widget part,
    TargetPlatform platform,
    bool dark, {
    bool upright = false,
  }) async {
    await ready(t, size: Size(440, upright ? 300 : 210));
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      stage(
        RawPlatformScope(
          platform: platform,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image(image: photo, fit: BoxFit.cover),
              ),
              Positioned(
                left: 20,
                top: upright ? 10 : 110,
                width: 400,
                child: part,
              ),
            ],
          ),
        ),
        brightness: dark ? Brightness.dark : Brightness.light,
        // An iPad's window: as an iPhone nothing answers a pointer.
        size: const Size(1024, 768),
      ),
    );
    await t.runAsync(() => precacheImage(photo, t.element(find.byType(Image))));
    await t.pumpAndSettle();
  }

  // A pointer that has rested on [at] for a while.
  Future<TestGesture> point(WidgetTester t, Offset at) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(at);
    for (var i = 0; i < 20; i++) {
      await pass(t);
    }
    return mouse;
  }

  // Comes down on [at], moves by [along] and back if given, stays [hold] frames, lets go and, if [leaves], goes away. Of each frame from the
  // press on where the lens is and how far it has risen; and pictures of the first three after the press and after the release, of some
  // on the way and of the last: a mark comes in over several frames, or stays.
  Future<_Film> press(
    WidgetTester t,
    TestGesture g,
    Offset at, {
    Offset? along,
    int hold = 20,
    bool leaves = false,
  }) async {
    final film = _Film();
    Future<void> shoot(int n, bool Function(int i) looks) async {
      for (var i = 0; i < n; i++) {
        if (looks(i)) {
          film.pictures[film.rises.length] = await see(t);
        } else {
          await pass(t);
        }
        film.rises.add(motion(t).rise);
        film.middles.add(motion(t).middle);
      }
    }

    bool some(int i, int of) =>
        i < 3 || i == of - 1 || const {5, 9, 14, 22, 34, 50}.contains(i);
    await g.down(at);
    if (along != null) {
      for (final (n, step) in [
        ...List.filled(6, along / 6),
        ...List.filled(6, -along / 6),
      ].indexed) {
        await g.moveBy(step);
        await shoot(1, (_) => n % 3 == 0);
      }
    }
    await shoot(hold, (i) => some(i, hold));
    await g.up();
    if (leaves) await g.removePointer();
    await shoot(70, (i) => some(i, 70));
    return film;
  }

  // Every frame of [one] is [other]'s: the lens in all, and the pictures by no more than [by].
  void same(_Film one, _Film other, {required int by, required String reason}) {
    for (var i = 0; i < one.rises.length; i++) {
      final why = 'frame $i after the press: $reason';
      expect(one.rises[i], closeTo(other.rises[i], 1e-6), reason: why);
      expect(one.middles[i], closeTo(other.middles[i], 1e-6), reason: why);
      if (one.pictures[i] case final picture?) {
        expect(
          picture.changed(other.pictures[i]!, by: by),
          Rect.zero,
          reason: why,
        );
      }
    }
  }

  // As a finger does the same, frame by frame, and nothing else shows before the press or after it.
  Future<void> asFinger(
    WidgetTester t,
    Widget Function(ValueChanged<int>) part,
    TargetPlatform platform,
    bool dark,
    String place, {
    Offset? along,
  }) async {
    final upright = identical(part, rail);
    await show(t, part((_) {}), platform, dark, upright: upright);
    final rest = await see(t), at = t.getCenter(find.text(place).first);
    final touched = await press(t, await t.createGesture(), at, along: along);
    await show(t, part((_) {}), platform, dark, upright: upright);
    final mouse = await point(t, at);
    expect(
      (await see(t)).changed(rest, by: 0),
      Rect.zero,
      reason: 'a resting pointer marks nothing',
    );
    final pointed = await press(t, mouse, at, along: along);
    same(pointed, touched, by: 2, reason: 'only the press and the lens show');
    await mouse.removePointer();
  }

  // On a desktop: a pointer that rested on [place] comes down, stays [hold] frames and lets go, and stays there; then another comes straight
  // down there, stays as long and goes away as it lets go. The two look alike in every frame. Returns the lens's rise in each, and what was
  // chosen.
  Future<(List<double>, List<int>)> desk(
    WidgetTester t,
    Widget Function(ValueChanged<int>) part,
    bool dark,
    String place,
    int hold,
  ) async {
    final runs = <_Film>[], chosen = <int>[];
    for (final rested in [true, false]) {
      await show(
        t,
        part(chosen.add),
        TargetPlatform.macOS,
        dark,
        upright: identical(part, rail),
      );
      final at = t.getCenter(find.text(place).first);
      final mouse = rested
          ? await point(t, at)
          : await t.createGesture(kind: PointerDeviceKind.mouse);
      runs.add(await press(t, mouse, at, hold: hold, leaves: !rested));
      if (rested) await mouse.removePointer();
    }
    same(runs[0], runs[1], by: 0, reason: 'no mark');
    return (runs[0].rises, chosen);
  }

  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    testWidgets(
      'on a desktop a click moves a segmented control with no lens, and the pointer left there marks nothing, $look',
      (t) async {
        final (rises, chosen) = await desk(t, segments, dark, 'Month', 3);
        expect(rises, everyElement(0), reason: 'the lens never rises');
        expect(chosen, [2, 2]);
      },
    );
    testWidgets(
      'on a desktop a mouse held on the chosen segment takes the lens after a click\'s time, $look',
      (t) async {
        final (rises, _) = await desk(t, segments, dark, 'Day', 30);
        for (var i = 0; i < 14; i++) {
          expect(rises[i], 0, reason: 'frame $i: still a click');
        }
        expect(
          rises.sublist(14, 30).reduce(math.max),
          greaterThan(.5),
          reason: 'held, the lens rises',
        );
      },
    );
    for (final (name, part) in [
      ('tab bar', tabs),
      ('strip of tabs', strip),
      ('rail', rail),
    ]) {
      testWidgets(
        'on a desktop a mouse press on a $name is a finger\'s: the lens rises at once and moves, and the pointer left there marks nothing, $look',
        (t) async {
          await asFinger(t, part, TargetPlatform.macOS, dark, 'You');
          final (rises, chosen) = await desk(t, part, dark, 'You', 3);
          expect(
            rises.take(3).reduce(math.max),
            greaterThan(0),
            reason: 'the lens rises at once',
          );
          expect(rises.reduce(math.max), greaterThan(.5));
          expect(chosen, [3, 3]);
        },
      );
    }
    for (final (name, part, place) in [
      ('tab bar', tabs, 'You'),
      ('segmented control', segments, 'Month'),
    ]) {
      testWidgets(
        'on an iPad a pointer on a $name pressed, held and let go is a finger, $look',
        (t) => asFinger(t, part, TargetPlatform.iOS, dark, place),
      );
    }
  }
  // In a Mac's bar the lens comes to a pressed segment at once and stays while it is held (a film of a toolbar's on macOS 27.3); the release
  // chooses. In an iPad's bar a segment waits for the release, as on a page.
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    final desktop = platform == TargetPlatform.macOS;
    testWidgets(
      'a mouse press on a segment in ${desktop ? "a Mac's bar brings the lens at once" : "an iPad's bar only marks it"}',
      (t) async {
        final chosen = <int>[];
        await show(
          t,
          GlassToolbar(children: [segments(chosen.add)]),
          platform,
          false,
        );
        final from = middle(t),
            at = t.getCenter(find.text('Month').first),
            mouse = await point(t, at);
        await mouse.down(at);
        final rises = <double>[];
        for (var i = 0; i < 20; i++) {
          await pass(t);
          rises.add(motion(t).rise);
        }
        expect(chosen, isEmpty, reason: 'nothing is chosen until the release');
        expect(
          middle(t),
          moreOrLessEquals(desktop ? at.dx : from, epsilon: 12),
        );
        expect(
          rises.take(3).reduce(math.max),
          desktop ? greaterThan(0) : 0,
          reason: 'the lens rises at once or not at all',
        );
        expect(rises.last, desktop ? greaterThan(.9) : 0);
        await mouse.up();
        await t.pumpAndSettle();
        expect(chosen, [2]);
        expect(motion(t).rise, 0);
        expect(middle(t), moreOrLessEquals(at.dx, epsilon: 12));
      },
    );
  }

  // As an iPad and an iPhone do, a mouse's press as a finger's: a tab bar's lens goes to the tab pressed while it is
  // held, and the release commits; a segmented control only marks the place pressed, and the release moves the choice there under the lens.
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets(
      'on an iPad a ${kind.name} press on another tab moves the lens there before the release, which commits',
      (t) async {
        final chosen = <int>[];
        await show(t, tabs(chosen.add), TargetPlatform.iOS, false);
        final at = t.getCenter(find.text('Glass').first),
            g = await t.createGesture(kind: kind);
        await g.down(at);
        final rises = <double>[];
        for (var i = 0; i < 20; i++) {
          await pass(t);
          rises.add(motion(t).rise);
        }
        expect(
          middle(t),
          moreOrLessEquals(at.dx, epsilon: 12),
          reason: 'held, the lens is on the tab pressed',
        );
        expect(rises.reduce(math.max), greaterThan(.5), reason: 'as a lens');
        expect(chosen, isEmpty, reason: 'nothing is chosen until the release');
        await g.up();
        await t.pumpAndSettle();
        expect(chosen, [2]);
        expect(middle(t), moreOrLessEquals(at.dx, epsilon: 12));
      },
    );
    testWidgets(
      'on an iPad a ${kind.name} press on another segment only marks it; the release moves the choice there under the lens',
      (t) async {
        final chosen = <int>[];
        await show(t, segments(chosen.add), TargetPlatform.iOS, false);
        final from = middle(t),
            at = t.getCenter(find.text('Month').first),
            g = await t.createGesture(kind: kind);
        await g.down(at);
        for (var i = 0; i < 30; i++) {
          await pass(t);
          expect(motion(t).rise, 0, reason: 'frame $i held: no lens');
          expect(
            middle(t),
            moreOrLessEquals(from, epsilon: .5),
            reason: 'frame $i held: the choice stays',
          );
        }
        expect(chosen, isEmpty);
        await g.up();
        final rises = <double>[];
        for (var i = 0; i < 40; i++) {
          await pass(t);
          rises.add(motion(t).rise);
        }
        expect(chosen, [2]);
        expect(
          rises.reduce(math.max),
          greaterThan(.5),
          reason: 'it moves as a lens',
        );
        await t.pumpAndSettle();
        expect(middle(t), moreOrLessEquals(at.dx, epsilon: 12));
      },
    );
    testWidgets(
      'on an iPad a ${kind.name} dragging the chosen segment scrubs it along, and the release commits',
      (t) async {
        final chosen = <int>[];
        await show(t, segments(chosen.add), TargetPlatform.iOS, false);
        final day = t.getCenter(find.text('Day').first),
            month = t.getCenter(find.text('Month').first),
            g = await t.createGesture(kind: kind);
        await g.down(day);
        final seen = <double>[];
        for (var i = 1; i <= 12; i++) {
          await g.moveTo(Offset.lerp(day, month, i / 12)!);
          await pass(t);
          seen.add(middle(t));
        }
        expect(
          seen.last,
          greaterThan(seen.first + 100),
          reason: 'held, it follows',
        );
        expect(chosen, isEmpty);
        await g.up();
        await t.pumpAndSettle();
        expect(chosen, [2]);
      },
    );
  }

  // No finger, no lens: a key or a tap through semantics (a click on the web comes this way when semantics is on) glides the choice flat, as a
  // click does, on an iPad as on a desktop.
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    for (final (name, part, place, to) in [
      ('tab bar', tabs, 'You', 3),
      ('strip of tabs', strip, 'You', 3),
      ('segmented control', segments, 'Month', 2),
    ]) {
      for (final key in [false, true]) {
        testWidgets(
          'a $name moved by ${key ? 'an arrow key' : 'a tap through its semantics'} glides with no lens on ${platform.name}',
          (t) async {
            final semantics = key ? null : t.ensureSemantics(),
                chosen = <int>[];
            await show(t, part(chosen.add), platform, false);
            final from = motion(t).middle;
            if (key) {
              await t.sendKeyEvent(LogicalKeyboardKey.tab);
              await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
              if (chosen.isEmpty) {
                await t.sendKeyEvent(LogicalKeyboardKey.space);
              }
            } else {
              final node = t.getSemantics(find.text(place).first);
              expect(
                node.getSemanticsData().hasAction(SemanticsAction.tap),
                isTrue,
              );
              t.binding.performSemanticsAction(
                SemanticsActionEvent(
                  type: SemanticsAction.tap,
                  nodeId: node.id,
                  viewId: t.view.viewId,
                ),
              );
            }
            final rises = <double>[], middles = <double>[];
            for (var i = 0; i < 40; i++) {
              await pass(t);
              rises.add(motion(t).rise);
              middles.add(motion(t).middle);
            }
            expect(chosen, [if (key) 1 else to]);
            expect(rises, everyElement(0), reason: 'the lens never rises');
            final end = middles.last;
            expect(end, greaterThan(from + 20));
            expect(
              middles[2],
              allOf(greaterThan(from), lessThan(end - 1)),
              reason: 'it slides',
            );
            expect(
              middles.reduce(math.max),
              lessThanOrEqualTo(end + .5),
              reason: 'and does not overshoot',
            );
            semantics?.dispose();
          },
        );
      }
    }
  }
  testWidgets(
    'on a desktop a mouse dragged along a tab bar is a finger',
    (t) => asFinger(
      t,
      tabs,
      TargetPlatform.macOS,
      false,
      'Places',
      along: const Offset(100, 0),
    ),
  );
  testWidgets(
    'on a desktop a mouse dragged along a segmented control is a finger',
    (t) => asFinger(
      t,
      segments,
      TargetPlatform.macOS,
      true,
      'Week',
      along: const Offset(100, 0),
    ),
  );
  testWidgets(
    'on an iPad a pointer dragged along a tab bar is a finger',
    (t) => asFinger(
      t,
      tabs,
      TargetPlatform.iOS,
      false,
      'Glass',
      along: const Offset(100, 0),
    ),
  );
  testWidgets(
    'on an iPad a pointer on a tab bar pressed, dragged off and back and let go is a finger',
    (t) => asFinger(
      t,
      tabs,
      TargetPlatform.iOS,
      false,
      'Glass',
      along: const Offset(0, -90),
    ),
  );

  // A pointer that rests on any place, the chosen one too, draws a frame identical to rest; so does one left where it clicked, against the
  // same place chosen with no pointer there. On a phone's bar, a strip with Show Sidebar and one without, and a segmented control, on regular
  // and clear glass. Linux goes by the same code as Windows in all of it, as the test after these holds.
  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.iOS,
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        'on ${platform.name} a pointer resting on any place marks nothing, nor after a click there, ${dark ? 'dark' : 'light'}',
        (t) async {
          // Short, as the strip's above.
          const names = ['Day', 'Map', 'Art', 'You'];
          final parts =
              <(String, Widget Function(int, ValueChanged<int>), List<String>)>[
                for (final kind in GlassKind.values) ...[
                  (
                    '${kind.name} bar',
                    (i, go) => GlassTabBar(
                      kind: kind,
                      tabs: [for (final name in names) GlassTab(label: name)],
                      index: i,
                      onChanged: go,
                    ),
                    names,
                  ),
                  for (final sidebar in [false, true])
                    (
                      '${kind.name} strip${sidebar ? ' with Show Sidebar' : ''}',
                      (i, go) => GlassTabBar.strip(
                        kind: kind,
                        tabs: [for (final name in names) GlassTab(label: name)],
                        index: i,
                        onChanged: go,
                        onShowSidebar: sidebar ? () {} : null,
                      ),
                      names,
                    ),
                  (
                    '${kind.name} rail',
                    (i, go) => Align(
                      alignment: AlignmentDirectional.topStart,
                      child: GlassTabBar.rail(
                        kind: kind,
                        tabs: [for (final name in names) GlassTab(label: name)],
                        index: i,
                        onChanged: go,
                      ),
                    ),
                    names,
                  ),
                ],
                (
                  'segmented control',
                  (i, go) => GlassSegmentedControl<int>(
                    value: i,
                    onChanged: go,
                    children: const {
                      0: Text('Day'),
                      1: Text('Week'),
                      2: Text('Month'),
                    },
                  ),
                  ['Day', 'Week', 'Month'],
                ),
              ];
          for (final (what, part, names) in parts) {
            Widget at(int first) {
              var chosen = first;
              return StatefulBuilder(
                key: UniqueKey(),
                builder: (context, set) =>
                    part(chosen, (i) => set(() => chosen = i)),
              );
            }

            final upright = what.endsWith('rail');
            // Each place chosen, with no pointer anywhere. The first is shown last and stays.
            final rests = <int, Seen>{};
            for (var i = names.length - 1; i >= 0; i--) {
              await show(t, at(i), platform, dark, upright: upright);
              rests[i] = await see(t);
            }
            final mouse = await point(t, Offset.zero),
                spots = [
                  for (final name in names) t.getCenter(find.text(name).first),
                  if (find
                      .bySemanticsLabel('Show Sidebar')
                      .evaluate()
                      .isNotEmpty)
                    t.getCenter(find.bySemanticsLabel('Show Sidebar')),
                ];
            for (final (i, spot) in spots.indexed) {
              await mouse.moveTo(spot);
              for (var n = 0; n < 12; n++) {
                await pass(t);
              }
              expect(
                (await see(t)).changed(rests[0]!, by: 0),
                Rect.zero,
                reason: '$what: resting on ${names.elementAtOrNull(i)}',
              );
            }
            for (var i = names.length - 1; i >= 0; i--) {
              await mouse.moveTo(spots[i]);
              await mouse.down(spots[i]);
              await pass(t);
              await mouse.up();
              await t.pumpAndSettle();
              // The glass keeps the picture of the page that it took on the way.
              expect(
                (await see(t)).changed(rests[i]!, by: 2),
                Rect.zero,
                reason: '$what: left on ${names[i]} after a click',
              );
            }
            await mouse.removePointer();
          }
        },
      );
    }
  }

  testWidgets('Linux presents as a desktop, as Windows does', (t) async {
    for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
      late bool desktop;
      await t.pumpWidget(
        RawPlatformScope(
          platform: platform,
          child: Builder(
            builder: (context) {
              desktop = presentsAsDesktop(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(desktop, isTrue, reason: platform.name);
    }
  });
}

// A press as it went: of each frame how far the lens has risen and where its middle is, and pictures of some.
class _Film {
  final rises = <double>[], middles = <double>[];
  final pictures = <int, Seen>{};
}
