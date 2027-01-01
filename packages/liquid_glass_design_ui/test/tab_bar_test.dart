import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;
import 'package:liquid_glass_design_ui/src/whole.dart' show RenderWholeWords;

import 'scene.dart';

// What a tab bar does beside its motion, which choice_test looks at.
void main() {
  SceneBinding.instance;
  const names = ['Today', 'Places', 'Glass', 'You'];
  late int index;
  late List<int> told;
  setUp(() {
    index = 1;
    told = [];
  });

  Widget bar({
    bool strip = false,
    bool enabled = true,
    bool obeys = true,
    List<String> words = names,
    GlassKind kind = GlassKind.regular,
    Color icon = const Color(0xFF606060),
  }) => SizedBox(
    width: strip ? null : 400,
    child: StatefulBuilder(
      builder: (context, set) {
        final tabs = [
          for (final word in words)
            GlassTab(
              label: word,
              icon: SizedBox.square(
                dimension: 20,
                child: ColoredBox(color: icon),
              ),
            ),
        ];
        void choose(int i) {
          told.add(i);
          if (obeys) set(() => index = i);
        }

        return strip
            ? GlassTabBar.strip(
                tabs: tabs,
                index: index,
                onChanged: enabled ? choose : null,
                kind: kind,
                semanticLabel: 'Sections',
              )
            : GlassTabBar(
                tabs: tabs,
                index: index,
                onChanged: enabled ? choose : null,
                kind: kind,
                semanticLabel: 'Sections',
              );
      },
    ),
  );
  LensMotion lens(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;
  Rect row(WidgetTester t) => t.getRect(find.byType(LensPane));
  // The middle of a tab on the screen.
  Offset at(WidgetTester t, int i) =>
      row(t).topLeft + Offset(lens(t).room!.middle(i), row(t).height / 2);

  for (final way in TextDirection.values) {
    testWidgets('the keys choose, ${way.name}', (t) async {
      await t.pumpWidget(stage(bar(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      final on = way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
          back = way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight;
      for (final (key, to) in [
        (on, 2),
        (on, 3),
        (on, 0),
        (back, 3),
        (LogicalKeyboardKey.home, 0),
        (LogicalKeyboardKey.end, 3),
      ]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(index, to, reason: '${key.debugName} $told');
        expect(lens(t).middle, closeTo(lens(t).room!.middle(to), .1));
      }
    });
  }

  testWidgets('a screen reader hears a bar of tabs, one of them chosen', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(bar()));
    expect(
      t.getSemantics(find.bySemanticsLabel('Sections')).role,
      SemanticsRole.tabBar,
    );
    for (final (i, word) in names.indexed) {
      final node = t
          .getSemantics(find.bySemanticsLabel(word))
          .getSemanticsData();
      expect(
        (node.role, node.flagsCollection.isSelected),
        (SemanticsRole.tab, i == 1 ? Tristate.isTrue : Tristate.isFalse),
        reason: word,
      );
    }
    t.semantics.tap(find.semantics.byLabel('Glass'));
    await t.pumpAndSettle();
    expect(index, 2);
    heard.dispose();
  });

  testWidgets('the mark goes back if the app leaves the index as it is', (
    t,
  ) async {
    await t.pumpWidget(stage(bar(obeys: false)));
    await t.tapAt(at(t, 3));
    await t.pumpAndSettle();
    expect(told, [3]);
    expect(lens(t).middle, closeTo(lens(t).room!.middle(1), .1));
  });

  testWidgets(
    'the keyboard shows a ring on the mark, which goes along; a finger shows none',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(bar(), color: const Color(0xFFC0C0C0)));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      Offset top() => row(t).topLeft + Offset(lens(t).middle, .5);
      expect((await see(t)).colour(top()), [0, 136, 255]);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(index, 2);
      expect((await see(t)).colour(top()), [0, 136, 255]);
      await t.tapAt(at(t, 0));
      await t.pumpAndSettle();
      expect(
        (await see(t)).colour(top())[0],
        greaterThan(100),
        reason: 'a finger shows none',
      );
    },
  );

  testWidgets(
    'on a desktop as on an iPad a pointer marks no tab, not the chosen one either, and the names keep their size',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        for (final strip in [false, true]) {
          await mouse.moveTo(Offset.zero);
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: platform,
                child: bar(strip: strip),
              ),
              color: const Color(0xFFFFFFFF),
              size: const Size(1024, 768),
            ),
          );
          await t.pumpAndSettle();
          final rest = await see(t);
          for (var i = 0; i < 4; i++) {
            await mouse.moveTo(at(t, i));
            final first = await see(t);
            await t.pumpAndSettle();
            expect(
              (first.changed(rest, by: 0), (await see(t)).changed(rest, by: 0)),
              (Rect.zero, Rect.zero),
              reason: '${platform.name}, strip $strip, tab $i',
            );
          }
        }
      }
    },
  );

  testWidgets(
    'disabled, its tabs are seen at half their strength and no key moves it',
    (t) async {
      await ready(t);
      Future<(int, int)> greens({required bool enabled}) async {
        await t.pumpWidget(
          stage(
            bar(enabled: enabled, icon: const Color(0xFFFF0000)),
            color: const Color(0xFFFFFFFF),
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t), icon = at(t, 3) + const Offset(0, -9);
        return (
          seen.colour(icon)[1],
          seen.colour(at(t, 3) + const Offset(-30, -20))[1],
        );
      }

      final (icon, around) = await greens(enabled: true);
      final (faint, _) = await greens(enabled: false);
      expect(icon, 0);
      expect(faint, closeTo(around / 2, 2));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(told, isEmpty);
      expect(t.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('its names keep their size at any size of text', (t) async {
    await t.pumpWidget(stage(bar()));
    final size = t.getSize(find.text('Today').first);
    await t.pumpWidget(stage(bar(), text: 2));
    await t.pump();
    expect(t.getSize(find.text('Today').first), size);
  });

  testWidgets(
    'where a name has no room, the tabs share the room by their names and none is cut',
    (t) async {
      double sizeOf(RenderWholeWords w) =>
          MatrixUtils.transformRect(
            w.child!.getTransformTo(null),
            Offset.zero & w.child!.size,
          ).width /
          w.child!.size.width;
      await t.pumpWidget(stage(bar()));
      expect(lens(t).room!.widths, isNull);
      const words = ['Photos', 'Places', 'Everything', 'You', 'Me'];
      await t.pumpWidget(stage(bar(words: words)));
      await t.pump();
      final room = lens(t).room!, widths = room.widths!;
      expect(widths[2], greaterThan(widths[0]));
      expect(widths[0], greaterThan(widths[3]));
      expect(
        t.allRenderObjects.whereType<RenderWholeWords>().map(sizeOf),
        everyElement(closeTo(1, 1e-9)),
      );
      for (final (i, word) in words.indexed) {
        final box = t.getRect(find.text(word).first),
            middle = row(t).left + room.middle(i);
        expect(
          box.left,
          greaterThanOrEqualTo(middle - widths[i] / 2),
          reason: word,
        );
        expect(
          box.right,
          lessThanOrEqualTo(middle + widths[i] / 2),
          reason: word,
        );
      }
      expect(
        room.restAt(room.middle(1)).width,
        closeTo(widths[1] + room.rest.width - room.pitch, 1e-9),
      );
      await t.tapAt(at(t, 2));
      await t.pumpAndSettle();
      expect(lens(t).middle, closeTo(room.middle(2), .1));
    },
  );

  testWidgets(
    'a strip is as wide as its names; its mark rises with square corners that round',
    (t) async {
      await t.pumpWidget(stage(Center(child: bar(strip: true))));
      final words = [
        for (final word in names) t.getSize(find.text(word).first).width + 32,
      ];
      expect(
        t.getSize(find.byType(GlassTabBar)),
        Size(words.reduce((a, b) => a + b) + 8, 44),
      );
      final finger = await t.startGesture(at(t, 1));
      await t.pump();
      await t.pump(const Duration(milliseconds: 34));
      final corner = lens(t).corner;
      expect(corner, isNotNull);
      expect(corner, lessThan(lens(t).body.height / 2 - 5));
      await t.pump(const Duration(milliseconds: 400));
      expect(
        lens(t).corner ?? lens(t).body.height / 2,
        closeTo(lens(t).body.height / 2, .5),
      );
      await finger.up();
      await t.pumpAndSettle();
      expect(lens(t).corner, isNull);
    },
  );

  testWidgets('a bar along the bottom rises round', (t) async {
    await t.pumpWidget(stage(bar()));
    final finger = await t.startGesture(at(t, 1));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 17));
      expect(lens(t).corner, isNull);
    }
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'on clear glass its names are white where a setting makes the glass dark',
    (t) async {
      // The first one lies on the bar, the last one under the lens.
      Color ink(String word) => t
          .widget<Text>(
            word == 'Places' ? find.text(word).last : find.text(word).first,
          )
          .style!
          .color!;
      await t.pumpWidget(stage(bar(kind: GlassKind.clear)));
      await t.pumpAndSettle();
      expect(
        (ink('Today'), ink('Places')),
        (const Color(0xFF000000), const Color(0xFF0088FF)),
      );
      await t.pumpWidget(stage(bar(kind: GlassKind.clear), dense: true));
      await t.pumpAndSettle();
      expect(
        (ink('Today'), ink('Places')),
        (const Color(0xFFFFFFFF), const Color(0xFF0091FF)),
      );
      await t.pumpWidget(stage(bar(), dense: true));
      await t.pumpAndSettle();
      expect(ink('Today'), const Color(0xFF000000));
    },
  );
  testWidgets(
    'a tab finds the page\'s text size through pageTextScalerOf, while its names keep theirs; outside a tab bar there is none',
    (t) async {
      TextScaler? page, own, outside;
      final probe = Builder(
        builder: (context) {
          page = GlassTabBar.pageTextScalerOf(context);
          own = MediaQuery.textScalerOf(context);
          return const SizedBox.square(dimension: 24);
        },
      );
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(440, 480),
            textScaler: TextScaler.linear(2),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Column(
                children: [
                  GlassTabBar(
                    tabs: [
                      GlassTab(label: 'A', icon: probe),
                      const GlassTab(label: 'B'),
                    ],
                    index: 0,
                    onChanged: (_) {},
                  ),
                  Builder(
                    builder: (context) {
                      outside = GlassTabBar.pageTextScalerOf(context);
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(page, const TextScaler.linear(2));
      expect(own, TextScaler.noScaling);
      expect(outside, isNull);
    },
  );

  group('along the bottom, two or three tabs', () {
    Rect glass(WidgetTester t) => t.getRect(
      find.descendant(
        of: find.byType(GlassTabBar),
        matching: find.byType(Glass),
      ),
    );
    // A bar in the room an iPhone 402 points wide leaves it, 21 from each side.
    Future<void> show(WidgetTester t, List<String> words) async {
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 360,
            child: GlassTabBar(
              index: 0,
              onChanged: (_) {},
              tabs: [
                for (final word in words)
                  GlassTab(
                    label: word,
                    icon: const SizedBox.square(dimension: 20),
                  ),
              ],
            ),
          ),
          size: const Size(402, 480),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('stand in the middle, each tab 86 wide (Apple: 188 and 274)', (
      t,
    ) async {
      for (final (words, wide) in const [
        (['A', 'B'], 188.3),
        (['A', 'B', 'C'], 274.3),
      ]) {
        await show(t, words);
        final g = glass(t);
        expect(g.width, moreOrLessEquals(wide, epsilon: .01), reason: '$words');
        expect(
          g.center.dx,
          moreOrLessEquals(
            t.getCenter(find.byType(GlassTabBar)).dx,
            epsilon: .01,
          ),
        );
        // The first tab's middle 8.15 + 43 from the bar's start, the next 86 on.
        expect(
          t.getCenter(find.text('A').first).dx - g.left,
          moreOrLessEquals(51.15, epsilon: .01),
        );
        expect(
          t.getCenter(find.text('B').first).dx -
              t.getCenter(find.text('A').first).dx,
          moreOrLessEquals(86, epsilon: .01),
        );
      }
    });

    testWidgets('grow with a long name, all as wide as the widest', (t) async {
      // The test font's letters are 10 wide at 10 points: 130 and 16 on each side.
      await show(t, ['Neighbourhood', 'B']);
      expect(glass(t).width, moreOrLessEquals(16.3 + 2 * 162, epsilon: .01));
    });

    testWidgets('no wider than their room', (t) async {
      await show(t, ['Neighbourhood', 'Favourites', 'Recently']);
      expect(glass(t).width, 360);
    });

    testWidgets('four fill their room', (t) async {
      await show(t, ['A', 'B', 'C', 'D']);
      expect(glass(t).width, 360);
    });
  });

  // On glass of a colour of its own the names are white, or black on a light colour, and the chosen tab lies on a lighter step of the colour
  // that its name reads well on: along the bottom, along the top and upright.
  for (final (look, tint, ink) in [
    ('violet', const Color(0xFF6A3FD0), 255),
    ('yellow', const Color(0xFFFFD60A), 0),
  ]) {
    for (final form in ['bar', 'strip', 'rail']) {
      testWidgets('a ${form} on ${look} glass', (t) async {
        await ready(t, size: const Size(520, 320));
        final tabs = [for (final word in names) GlassTab(label: word)];
        await t.pumpWidget(
          stage(switch (form) {
            'bar' => SizedBox(
              width: 400,
              child: GlassTabBar(
                tabs: tabs,
                index: 1,
                onChanged: (_) {},
                tint: tint,
              ),
            ),
            'strip' => GlassTabBar.strip(
              tabs: tabs,
              index: 1,
              onChanged: (_) {},
              tint: tint,
            ),
            _ => GlassTabBar.rail(
              tabs: tabs,
              index: 1,
              onChanged: (_) {},
              tint: tint,
            ),
          }, size: const Size(520, 320)),
        );
        await t.pumpAndSettle();
        expect(
          t
              .widget<Glass>(
                find
                    .descendant(
                      of: find.byType(GlassTabBar),
                      matching: find.byType(Glass),
                    )
                    .first,
              )
              .tint,
          tint,
        );
        final seen = await see(t);
        double lum(List<int> c) =>
            Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
        // The middle of a name's first letter, which the test's font fills, and the glass just before it.
        (List<int>, List<int>) of(String word) {
          final line = t.getRect(find.text(word).first),
              size = t
                  .renderObject<RenderParagraph>(find.text(word).first)
                  .text
                  .style!
                  .fontSize!;
          return (
            seen.colour(Offset(line.left + size / 2, line.center.dy)),
            seen.colour(Offset(line.left - 3, line.center.dy)),
          );
        }

        final (chosen, mark) = of('Places');
        final (name, pane) = of('You');
        expect(name, everyElement(closeTo(ink, 4)), reason: 'the names');
        expect(
          lum(mark),
          greaterThan(lum(pane) + .02),
          reason: 'a lighter mark',
        );
        final a = lum(chosen), b = lum(mark);
        expect(
          (math.max(a, b) + .05) / (math.min(a, b) + .05),
          greaterThanOrEqualTo(4.5),
          reason: 'the chosen name on its mark',
        );
      });
    }
  }

  for (final (name, make)
      in <(String, Widget Function(VoidCallback again, ValueChanged<int> on))>[
        (
          'a bar',
          (again, on) => SizedBox(
            width: 400,
            child: GlassTabBar(
              tabs: [for (final word in names) GlassTab(label: word)],
              index: 1,
              onChanged: on,
              onChosenAgain: again,
            ),
          ),
        ),
        (
          'a strip',
          (again, on) => GlassTabBar.strip(
            tabs: [for (final word in names) GlassTab(label: word)],
            index: 1,
            onChanged: on,
            onChosenAgain: again,
          ),
        ),
        (
          'a rail',
          (again, on) => GlassTabBar.rail(
            tabs: [for (final word in names) GlassTab(label: word)],
            index: 1,
            onChanged: on,
            onChosenAgain: again,
          ),
        ),
      ]) {
    testWidgets('$name tells of a press on the chosen tab, and of no other', (
      t,
    ) async {
      final heard = t.ensureSemantics();
      var again = 0;
      await t.pumpWidget(stage(make(() => again++, told.add)));
      Offset place(int i) {
        final room = lens(t).room!, box = row(t);
        return room.axis == Axis.vertical
            ? box.topLeft + Offset(box.width / 2, room.middle(i))
            : box.topLeft + Offset(room.middle(i), box.height / 2);
      }

      await t.tapAt(place(1));
      await t.pumpAndSettle();
      expect([again, ...told], [1]);
      await t.tapAt(place(2));
      await t.pumpAndSettle();
      expect([again, ...told], [1, 2]);
      // Pulled away and back again it was not pressed.
      final finger = await t.startGesture(place(1));
      for (final to in [2, 2, 1, 1]) {
        await finger.moveTo(place(to));
        await t.pump(const Duration(milliseconds: 100));
      }
      await finger.up();
      await t.pumpAndSettle();
      expect([again, ...told], [1, 2]);
      // A key and a screen reader press it too; the keyboard's coming to it is no press.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(again, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(again, 2);
      t.semantics.tap(find.semantics.byLabel(names[1]));
      await t.pumpAndSettle();
      expect([again, ...told], [3, 2]);
      heard.dispose();
    });
  }
}
