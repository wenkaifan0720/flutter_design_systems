import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A tab bar or a segmented control under a pointer, over a photo, light and dark. One highlight at a time: a press, and the lens until it has
// sunk back into its place, own the look; the mark under the pointer shows again only after, where the pointer is then. On a desktop a click
// moves the choice with no lens; held longer than a click, or dragged, the mouse takes the lens as a finger does. On an iPad a pointer is a
// finger, and marks nothing before its press nor after it. A key or a tap through semantics glides it, with no lens.
void main() {
  SceneBinding.instance;
  final photo = MemoryImage(
    File('example/assets/meadow.jpg').readAsBytesSync(),
  );
  LensMotion motion(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;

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

  Widget strip(ValueChanged<int> chose) {
    var tab = 0;
    return StatefulBuilder(
      builder: (context, set) => GlassTabBar.strip(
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

  // Shows [part] and returns how it looks with nothing over it.
  Future<Seen> show(
    WidgetTester t,
    Widget part,
    TargetPlatform platform,
    bool dark,
  ) async {
    await ready(t);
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
              Positioned(left: 20, top: 200, width: 400, child: part),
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
    return see(t);
  }

  // A pointer that has rested on [at] for a while.
  Future<TestGesture> point(WidgetTester t, Offset at) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(at);
    for (var i = 0; i < 20; i++) {
      await see(t);
    }
    return mouse;
  }

  // Comes down on [at], moves by [along] and back if given, stays [hold] frames, lets go and, if [leaves], goes away: the frames from the press
  // on, the lens's rise in each, and the first frame after the release where the lens is down.
  Future<(List<Seen>, List<double>, int)> press(
    WidgetTester t,
    TestGesture g,
    Offset at, {
    Offset? along,
    int hold = 20,
    bool leaves = false,
  }) async {
    final frames = <Seen>[], rises = <double>[];
    var settled = -1, up = false;
    Future<void> film(int n) async {
      for (var i = 0; i < n; i++) {
        frames.add(await see(t));
        rises.add(motion(t).rise);
        if (up && settled < 0 && motion(t).settled) settled = frames.length - 1;
      }
    }

    await g.down(at);
    if (along != null) {
      for (final step in [
        ...List.filled(6, along / 6),
        ...List.filled(6, -along / 6),
      ]) {
        await g.moveBy(step);
        await film(1);
      }
    }
    await film(hold);
    await g.up();
    if (leaves) await g.removePointer();
    up = true;
    await film(70);
    return (frames, rises, settled);
  }

  // The mark that shows once the lens is down lies on the place under the pointer, and nowhere else.
  void markedOnly(WidgetTester t, Seen marked, Seen bare, Offset at) {
    final mark = marked.changed(bare, by: 2),
        bar = t.getRect(find.byType(LensPane));
    expect(mark, isNot(Rect.zero), reason: 'the mark shows again');
    expect(mark.width, lessThan(bar.width / 2), reason: '$mark is one place');
    expect(
      (mark.center.dx - at.dx).abs(),
      lessThan(mark.width / 2),
      reason: '$mark is under the pointer at $at',
    );
  }

  // As a finger does the same, frame by frame until the lens is down. Then on a desktop the mark shows on the place under the pointer; on an
  // iPad nothing does, before the press or after it.
  Future<void> asFinger(
    WidgetTester t,
    Widget Function(ValueChanged<int>) part,
    TargetPlatform platform,
    bool dark,
    String place, {
    Offset? along,
  }) async {
    final desk = platform == TargetPlatform.macOS;
    await show(t, part((_) {}), platform, dark);
    final at = t.getCenter(find.text(place).first);
    final (touched, _, settled) = await press(
      t,
      await t.createGesture(),
      at,
      along: along,
    );
    expect(settled, greaterThan(0), reason: 'the lens comes down');

    final rest = await show(t, part((_) {}), platform, dark),
        mouse = await point(t, at);
    expect(
      (await see(t)).changed(rest, by: desk ? 2 : 0),
      desk ? isNot(Rect.zero) : Rect.zero,
      reason: desk
          ? 'the pointer marks the place first'
          : 'a resting pointer marks nothing',
    );
    final (pointed, _, _) = await press(t, mouse, at, along: along);
    for (var i = 0; i < (desk ? settled : pointed.length); i++) {
      expect(
        pointed[i].changed(touched[i], by: 2),
        Rect.zero,
        reason: 'frame $i after the press: only the press and the lens show',
      );
    }
    if (desk) {
      markedOnly(t, pointed.last, touched.last, at);
      expect(
        pointed[settled + 2].changed(touched[settled + 2], by: 2),
        isNot(Rect.zero),
        reason: 'it shows as the lens comes down',
      );
    }
    await mouse.removePointer();
  }

  // On a desktop: a pointer that rested on [place] comes down, stays [hold] frames and lets go; then another that comes straight down there,
  // stays as long and goes away as it lets go. The two look alike from the press until the lens is down: the first one's mark went at once.
  // Then only the first shows its mark, on the place under it. Returns the first one's frames and the lens's rise in each, and what was chosen.
  Future<(List<Seen>, List<double>, List<int>)> desk(
    WidgetTester t,
    Widget Function(ValueChanged<int>) part,
    bool dark,
    String place,
    int hold,
  ) async {
    final runs = <List<Seen>>[], settled = <int>[], chosen = <int>[];
    late List<double> rises;
    late Offset at;
    for (final rested in [true, false]) {
      await show(t, part(chosen.add), TargetPlatform.macOS, dark);
      at = t.getCenter(find.text(place).first);
      final mouse = rested
          ? await point(t, at)
          : await t.createGesture(kind: PointerDeviceKind.mouse);
      final (frames, rise, down) = await press(
        t,
        mouse,
        at,
        hold: hold,
        leaves: !rested,
      );
      if (rested) await mouse.removePointer();
      runs.add(frames);
      settled.add(down);
      if (rested) rises = rise;
    }
    expect(settled[0], settled[1]);
    expect(settled[0], greaterThan(0), reason: 'the lens comes down');
    for (var i = 0; i < settled[0]; i++) {
      expect(
        runs[0][i].changed(runs[1][i], by: 2),
        Rect.zero,
        reason: 'frame $i after the press: no mark',
      );
    }
    markedOnly(t, runs[0].last, runs[1].last, at);
    return (runs[0], rises, chosen);
  }

  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    for (final (name, part, place) in [
      ('tab bar', tabs, 'You'),
      ('segmented control', segments, 'Month'),
    ]) {
      testWidgets(
        'on a desktop a click moves a $name with no lens, and no mark until it is down, $look',
        (t) async {
          final (_, rises, chosen) = await desk(t, part, dark, place, 3);
          expect(rises, everyElement(0), reason: 'the lens never rises');
          expect(chosen, [
            if (place == 'You') 3 else 2,
            if (place == 'You') 3 else 2,
          ]);
        },
      );
      testWidgets(
        'on an iPad a pointer on a $name pressed, held and let go is a finger, $look',
        (t) => asFinger(t, part, TargetPlatform.iOS, dark, place),
      );
    }
    testWidgets(
      'on a desktop a mouse held on a tab bar takes the lens after a click\'s time, $look',
      (t) async {
        final (_, rises, _) = await desk(t, tabs, dark, 'You', 30);
        for (var i = 0; i < 14; i++) {
          expect(rises[i], 0, reason: 'frame $i: still a click');
        }
        expect(
          rises.sublist(14, 30).reduce((a, b) => a > b ? a : b),
          greaterThan(.5),
          reason: 'held, the lens rises',
        );
      },
    );
  }
  // As an iPad and an iPhone do, a mouse's press as a finger's: a tab bar's lens goes to the tab pressed while it is
  // held, and the release commits; a segmented control only marks the place pressed, and the release moves the choice there under the lens.
  double middle(WidgetTester t) =>
      t.getRect(find.byType(LensPane)).left + motion(t).middle;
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
          await see(t);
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
          await see(t);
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
          await see(t);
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
          await see(t);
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
              await see(t);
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

  // On an iPad a pointer resting on any place draws a frame identical to rest, the chosen place too, on a tab bar, a strip and a segmented
  // control, light and dark.
  for (final dark in [false, true]) {
    testWidgets(
      'on an iPad a pointer resting on any place marks nothing, ${dark ? 'dark' : 'light'}',
      (t) async {
        for (final (part, names) in [
          (tabs, ['Today', 'Places', 'Glass', 'You']),
          (strip, ['Today', 'Places', 'Glass', 'You']),
          (segments, ['Day', 'Week', 'Month']),
        ]) {
          final rest = await show(t, part((_) {}), TargetPlatform.iOS, dark),
              mouse = await point(t, Offset.zero);
          for (final name in names) {
            await mouse.moveTo(t.getCenter(find.text(name).first));
            await see(t);
            expect(
              (await see(t)).changed(rest, by: 0),
              Rect.zero,
              reason: 'at once on $name',
            );
            for (var i = 0; i < 20; i++) {
              await see(t);
            }
            expect(
              (await see(t)).changed(rest, by: 0),
              Rect.zero,
              reason: 'resting on $name',
            );
          }
          await mouse.removePointer();
        }
      },
    );
  }
}
