import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLayer;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;

import 'scene.dart';

// A tab bar that stands upright at the side of a window: its tabs one under another, and the lens going up and down them as a bar's goes
// along it. What the bars along the bottom and the top do is in tab_bar_test and choice_test.
void main() {
  SceneBinding.instance;
  const names = ['Today', 'Places', 'Glass', 'You'];
  late int index;
  late List<int> told;
  setUp(() {
    index = 1;
    told = [];
  });

  // An icon in the colour its tab gives it.
  Widget icon() => Builder(
    builder: (context) => SizedBox.square(
      dimension: 20,
      child: ColoredBox(color: IconTheme.of(context).color!),
    ),
  );

  Widget rail({
    List<String> words = names,
    bool enabled = true,
    Color? tint,
    Color? color,
    Widget? leading,
    Widget? trailing,
    double? height,
    GlassShape? shape,
  }) => SizedBox(
    height: height,
    child: StatefulBuilder(
      builder: (context, set) => GlassTabBar.rail(
        tabs: [for (final word in words) GlassTab(label: word, icon: icon())],
        index: index,
        onChanged: enabled ? (i) => set(() => told.add(index = i)) : null,
        tint: tint,
        color: color,
        leading: leading,
        trailing: trailing,
        shape: shape,
        semanticLabel: 'Sections',
      ),
    ),
  );

  LensMotion lens(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;
  Rect room(WidgetTester t) => t.getRect(find.byType(LensPane));
  // The middle of a tab on the screen.
  Offset at(WidgetTester t, int i) =>
      room(t).topLeft + Offset(room(t).width / 2, lens(t).room!.middle(i));

  testWidgets(
    'stands upright: its tabs one under another, as high as each other, and as wide as its longest name',
    (t) async {
      await t.pumpWidget(stage(rail()));
      expect(lens(t).room!.axis, Axis.vertical);
      // The test's font draws a name 12 points wide a letter: "Places" is 72, and 12 on each side. The chosen tab's mark is 8 higher than
      // its place, as a tab bar's is 13.1 wider than its 86, with half of that before the first tab and after the last.
      expect(room(t).size, const Size(96, 4 * 54 + 8));
      expect(lens(t).rect.size, const Size(96, 54 + 8));
      expect(
        t.getSize(find.byType(GlassTabBar)),
        const Size(96 + 8, 4 * 54 + 8 + 8),
      );
      final middles = [
        for (final word in names) t.getCenter(find.text(word).first),
      ];
      for (var i = 1; i < names.length; i++) {
        expect(middles[i].dx, closeTo(middles[0].dx, 1e-9), reason: names[i]);
        expect(
          middles[i].dy - middles[i - 1].dy,
          closeTo(54, 1e-9),
          reason: names[i],
        );
      }
      for (final (words, wide) in [
        (['Me', 'Us'], 72.0),
        (['Neighbourhoods', 'Us'], 120.0),
      ]) {
        await t.pumpWidget(stage(rail(words: words)));
        expect(room(t).width, wide, reason: '$words');
      }
    },
  );

  testWidgets('with a Mac\'s sizes it is smaller, and grows less', (t) async {
    Future<void> show(List<String> words, {double text = 1}) => t.pumpWidget(
      stage(
        GlassSizes.desktop(child: rail(words: words)),
        text: text,
      ),
    );
    await show(names);
    // "Places" is 66, and 10 on each side.
    expect(room(t).size, const Size(86, 4 * 44 + 7));
    expect(lens(t).rect.size, const Size(86, 44 + 7));
    for (final (words, wide) in [
      (['Me', 'Us'], 60.0),
      (['Neighbourhoods', 'Us'], 104.0),
    ]) {
      await show(words);
      expect(room(t).width, wide, reason: '$words');
    }
    // Its names stop at 14, their icons and tabs with them.
    await show(names, text: 3);
    expect(room(t).size, const Size(6 * 14 + 20, 4 * 53 + 8));
    final name = t.getRect(find.text('Glass').first);
    expect(name.height, closeTo(14 * 1.2, .5));
    expect(name.bottom, lessThan(room(t).top + 4 + 3 * 53 - 2));

    // Its lens grows by as much less as its tabs are lower.
    await show(names);
    final finger = await t.startGesture(at(t, 1));
    await t.pump();
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final risen = lens(t).rect;
    expect(risen.width, closeTo(86 + 16 * 44 / 54, .1));
    expect(risen.height, closeTo(44 + 7 + 16.6 * 44 / 54, .1));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'is a capsule with something at both its ends and up to three tabs, else round about its first and last tab',
    (t) async {
      GlassShape shape() => t
          .widget<Glass>(
            find
                .descendant(
                  of: find.byType(GlassTabBar),
                  matching: find.byType(Glass),
                )
                .first,
          )
          .shape;
      const end = SizedBox.square(dimension: 32);
      for (final count in [2, 3, 4]) {
        for (final (leading, trailing) in [
          (end, end),
          (end, null),
          (null, end),
          (null, null),
        ]) {
          await t.pumpWidget(
            stage(
              rail(
                words: names.sublist(0, count),
                leading: leading,
                trailing: trailing,
              ),
            ),
          );
          expect(
            shape(),
            count < 4 && leading != null && trailing != null
                ? const GlassShape.capsule()
                : const GlassShape.rounded(35),
            reason: '$count tabs, $leading, $trailing',
          );
        }
      }
    },
  );

  testWidgets(
    'what lies above its tabs and at its foot stays where it is, at the foot of the room it is given',
    (t) async {
      const mark = Key('mark'), me = Key('me');
      await t.pumpWidget(
        stage(
          rail(
            leading: const SizedBox(key: mark, width: 32, height: 32),
            trailing: const SizedBox(key: me, width: 32, height: 32),
            height: 440,
          ),
        ),
      );
      final bar = t.getRect(find.byType(GlassTabBar));
      Rect of(Key key) => t.getRect(find.byKey(key));
      expect(bar.height, 440);
      expect(of(mark).top, bar.top + 4 + 10);
      expect(of(mark).center.dx, bar.center.dx);
      expect(room(t).top, of(mark).bottom + 10);
      expect(of(me).bottom, bar.bottom - 4 - 10);
      expect(of(me).center.dx, bar.center.dx);
      final before = (of(mark), of(me));
      await t.tapAt(at(t, 3));
      await t.pumpAndSettle();
      expect(told, [3]);
      expect((of(mark), of(me)), before);
    },
  );

  testWidgets(
    'its names follow the text size up to 15 points, and it grows with them, every name whole',
    (t) async {
      for (final (text, size, place) in [
        (1.1, 13.2, 58.0),
        (2.0, 15.0, 64.0),
      ]) {
        await t.pumpWidget(stage(rail(), text: text));
        final words = t.renderObject<RenderParagraph>(
          find.text('Places').first,
        );
        expect(
          words.text.style!.fontSize,
          closeTo(size, 1e-9),
          reason: '$text',
        );
        expect(words.textScaler, TextScaler.noScaling);
        expect(
          room(t).size.width,
          closeTo((6 * size).ceilToDouble() + 24, 1e-9),
          reason: '$text',
        );
        expect(
          room(t).size.height,
          closeTo(4 * place + (place * 13.1 / 86).roundToDouble(), 1e-9),
          reason: '$text',
        );
        expectWordsWhole(t, find.byType(GlassTabBar), reason: '$text');
      }
    },
  );

  testWidgets(
    'a tap chooses, and the lens goes down the rail to it and no further',
    (t) async {
      await t.pumpWidget(stage(rail()));
      final r = lens(t).room!, from = lens(t).middle;
      await t.tapAt(at(t, 3));
      final middles = <Offset>[], bottoms = <double>[];
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 16));
        middles.add(lens(t).rect.center);
        bottoms.add(lens(t).rect.bottom);
      }
      expect(told, [3]);
      for (final m in middles) {
        expect(m.dx, closeTo(r.size.width / 2, 1e-9));
      }
      expect(middles[3].dy, greaterThan(from));
      expect(
        bottoms.reduce(math.max),
        lessThanOrEqualTo(r.size.height + 3 + 1e-9),
      );
      await t.pumpAndSettle();
      expect(lens(t).rect.center.dy, closeTo(r.middle(3), 1e-6));
    },
  );

  for (final way in TextDirection.values) {
    testWidgets('down and up choose, left and right do not, ${way.name}', (
      t,
    ) async {
      await t.pumpWidget(stage(rail(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final (key, to) in [
        (LogicalKeyboardKey.arrowDown, 2),
        (LogicalKeyboardKey.arrowDown, 3),
        (LogicalKeyboardKey.arrowDown, 0),
        (LogicalKeyboardKey.arrowUp, 3),
        (LogicalKeyboardKey.arrowLeft, 3),
        (LogicalKeyboardKey.arrowRight, 3),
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

  testWidgets(
    'a finger pulls the lens down it, and the release chooses where it is',
    (t) async {
      await t.pumpWidget(stage(rail()));
      final r = lens(t).room!, finger = await t.startGesture(at(t, 0));
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(const Offset(0, 54 * 3 / 20));
        await t.pump(const Duration(milliseconds: 16));
        expect(lens(t).rect.center.dx, closeTo(r.size.width / 2, 1e-9));
      }
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(
        lens(t).rect.center.dy,
        closeTo(r.middle(3), 3),
        reason: 'under the finger',
      );
      expect(told, isEmpty, reason: 'it is chosen when the finger leaves');
      await finger.up();
      await t.pumpAndSettle();
      expect(told, [3]);
      expect(lens(t).middle, closeTo(r.middle(3), .1));
    },
  );

  // The chosen icon, drawn in red on a grey rail: how far it reaches down the rail's middle and across it, from [from] down: a held lens
  // reaches its neighbour's name, which it shows in red too.
  Rect glyph(Seen seen, double x, {double from = 0}) {
    bool red(double x, double y) {
      final c = seen.colour(Offset(x, y));
      return c[0] - math.max(c[1], c[2]) > 60;
    }

    var top = from;
    while (!red(x, top)) {
      top++;
    }
    var bottom = top;
    while (red(x, bottom)) {
      bottom++;
    }
    final y = ((top + bottom) / 2).floorToDouble();
    var left = x, right = x;
    while (red(left - 1, y)) {
      left--;
    }
    while (red(right, y)) {
      right++;
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  for (final (tab, what) in [(0, 'first'), (1, 'second'), (3, 'last')]) {
    testWidgets(
      'pressed, the $what tab stands out of the glass on both sides and its name and icon get larger, whole and in the middle of the lens',
      (t) async {
        index = tab;
        await ready(t);
        await t.pumpWidget(
          stage(
            rail(
              color: const Color(0xFFFF0000),
              leading: const SizedBox.square(dimension: 32),
              trailing: const SizedBox.square(dimension: 32),
            ),
          ),
        );
        await t.pumpAndSettle();
        final middle = room(t).center.dx,
            place = at(t, tab).dy,
            rest = glyph(await see(t), middle),
            finger = await t.startGesture(at(t, tab));
        await t.pump();
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        final risen = glyph(await see(t), middle, from: rest.top - 4),
            rect = lens(t).rect,
            r = lens(t).room!,
            along = r.middle(tab),
            high = (54 + 8 + 16.6) / 2;
        // As a bar's lens grows: 16 across, so 4 past the glass on each side, and a little more where it presses against an end.
        final past = tab == 1 ? 8.0 : 9.89;
        expect(rect.left, closeTo(-past, .1));
        expect(rect.right, closeTo(r.size.width + past, .1));
        // 16.6 along, but no further than 3 past the ends.
        expect(rect.top, closeTo(math.max(along - high, -3), .1));
        expect(
          rect.bottom,
          closeTo(math.min(along + high, r.size.height + 3), .1),
        );
        // The glass that they lie on has grown a little too.
        final page = t
                .renderObject<RenderBox>(find.byType(LensPane))
                .getTransformTo(null),
            larger = 1.16 * page.getMaxScaleOnAxis();
        expect(risen.width / rest.width, closeTo(larger, .06));
        expect(risen.height / rest.height, closeTo(larger, .06));
        expect(
          risen.center.dy - MatrixUtils.transformPoint(page, rect.center).dy,
          closeTo((rest.center.dy - place) * larger, 1.2),
          reason: 'as far from the middle of the lens as from its place',
        );
        await finger.up();
        await t.pumpAndSettle();
        expect(glyph(await see(t), middle), rest);
      },
    );
  }

  testWidgets('a finger sideways does not move it', (t) async {
    await t.pumpWidget(stage(rail()));
    final r = lens(t).room!, finger = await t.startGesture(at(t, 2));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(8, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(lens(t).rect.center.dy, closeTo(r.middle(2), 1));
    await finger.up();
    await t.pumpAndSettle();
    expect(told, [2]);
  });

  for (final (end, from, by) in [('last', 3, 80.0), ('first', 0, -80.0)]) {
    testWidgets(
      'pulled past the $end tab the lens presses against the end: no more than 3 points past it, shorter and wider',
      (t) async {
        await t.pumpWidget(stage(rail()));
        final r = lens(t).room!, finger = await t.startGesture(at(t, from));
        final reach = <double>[];
        double past() {
          final rect = lens(t).rect;
          return math.max(-rect.top, rect.bottom - r.size.height);
        }

        for (var i = 0; i < 20; i++) {
          await finger.moveBy(Offset(0, by / 20));
          await t.pump(const Duration(milliseconds: 16));
          reach.add(past());
        }
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
          reach.add(past());
        }
        expect(reach.reduce(math.max), lessThanOrEqualTo(3 + 1e-6));
        expect(reach.last, closeTo(3, .01), reason: 'it presses there');
        final stretch = lens(t).stretch;
        expect(stretch.height, lessThan(.99), reason: 'shorter along the rail');
        expect(stretch.width, greaterThan(1.01), reason: 'wider across it');
        await finger.up();
        await t.pumpAndSettle();
        expect(told, [from]);
        expect(lens(t).stretch, const Size(1, 1));
      },
    );
  }

  testWidgets(
    'a quick flick goes on to where the finger leaves, and stops at the end',
    (t) async {
      await t.pumpWidget(stage(rail()));
      final r = lens(t).room!;
      await t.flingFrom(at(t, 0), const Offset(0, 260), 3000);
      final reach = <double>[];
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 16));
        reach.add(lens(t).rect.bottom - r.size.height);
      }
      expect(told, [3]);
      expect(reach.reduce(math.max), lessThanOrEqualTo(3 + 1e-6));
      expect(lens(t).middle, closeTo(r.middle(3), .1));
    },
  );

  testWidgets(
    'a screen reader hears tabs one under another, one of them chosen',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(rail()));
      final group = t.getSemantics(find.bySemanticsLabel('Sections'));
      expect(group.role, SemanticsRole.tabBar);
      final order = <String>[];
      void walk(SemanticsNode node) {
        if (node.label.isNotEmpty && node != group) order.add(node.label);
        for (final child in node.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        )) {
          walk(child);
        }
      }

      walk(group);
      expect(order, names, reason: 'read from the top down');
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
    },
  );

  testWidgets('right to left its tabs still run down, and the lens with them', (
    t,
  ) async {
    await t.pumpWidget(stage(rail()));
    final ltr = [for (final word in names) t.getCenter(find.text(word).first)];
    await t.pumpWidget(stage(rail(), way: TextDirection.rtl));
    await t.pumpAndSettle();
    expect([for (final word in names) t.getCenter(find.text(word).first)], ltr);
    expect(lens(t).room!.rtl, isFalse);
    await t.tapAt(at(t, 0));
    await t.pumpAndSettle();
    expect(told, [0]);
    expect(lens(t).rect.center.dy, closeTo(lens(t).room!.middle(0), .1));
  });

  testWidgets('without an answer neither a tap nor a key chooses', (t) async {
    await t.pumpWidget(stage(rail(enabled: false)));
    final r = lens(t).room!;
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(lens(t).middle, closeTo(r.middle(1), 1e-9));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(t.binding.hasScheduledFrame, isFalse);
    expect(told, isEmpty);
  });

  group('its outline', () {
    // As it is painted.
    double round(WidgetTester t) =>
        t.layers.whereType<GlassLayer>().single.laws.radius;
    const more = ['Today', 'Places', 'Glass', 'You', 'Mail', 'Files'];
    Widget box(double height) => SizedBox.square(dimension: height);

    for (final words in [more.sublist(0, 2), more.sublist(0, 3), names, more]) {
      for (final ends in [false, true]) {
        final own = ends && words.length <= 3 ? 52.0 : 35.0;
        testWidgets(
          '${words.length} tabs ${ends ? 'with a mark and a picture' : 'alone'}: a card\'s corners only in a place that makes it higher than it is',
          (t) async {
            Widget at(double? height) => stage(
              rail(
                words: words,
                leading: ends ? box(32) : null,
                trailing: ends ? box(28) : null,
                height: height,
              ),
              size: const Size(440, 700),
            );
            await ready(t, size: const Size(440, 700));
            await t.pumpWidget(at(null));
            final held = t.getSize(find.byType(GlassTabBar)).height;
            expect(round(t), own);
            // The very frame that gives it another height draws it with its other corners, up and down.
            for (final (height, corner) in [
              (held, own),
              (held + 1, 26.0),
              (660.0, 26.0),
              (held, own),
            ]) {
              await t.pumpWidget(at(height));
              expect(round(t), corner, reason: '${height - held} higher');
            }
          },
        );
      }
    }

    testWidgets('follows what it holds in a place that keeps its height', (
      t,
    ) async {
      Widget at(double mark) => stage(
        rail(leading: box(mark), height: 400),
        size: const Size(440, 480),
      );
      await t.pumpWidget(at(32));
      expect(round(t), 26);
      // 8 round the tabs' 224, and 20 round what stands above them.
      await t.pumpWidget(at(400 - 8 - 224 - 20));
      expect(round(t), 35);
      await t.pumpWidget(at(32));
      expect(round(t), 26);
    });

    testWidgets("with a Mac's sizes, stretched, is that of a Mac's cards", (
      t,
    ) async {
      for (final (height, corner) in [(null, 29.5), (460.0, 12.0)]) {
        await t.pumpWidget(
          stage(
            GlassSizes.desktop(child: rail(height: height)),
            size: const Size(440, 480),
          ),
        );
        expect(round(t), corner);
      }
    });

    testWidgets('is the one given, at any height', (t) async {
      for (final height in [null, 440.0]) {
        await t.pumpWidget(
          stage(rail(height: height, shape: const GlassShape.rounded(18))),
        );
        expect(round(t), 18);
      }
    });
  });

  // The least contrast of the points inside [ink] against what lies under them, seen where the words and icons are drawn clear.
  double least(Seen seen, Seen under, Rect ink) {
    double lum(List<int> c) =>
        Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
    var worst = double.infinity;
    for (var y = ink.top.ceil(); y < ink.bottom.floor(); y++) {
      for (var x = ink.left.ceil(); x < ink.right.floor(); x++) {
        final p = Offset(x + .5, y + .5),
            a = lum(seen.colour(p)),
            b = lum(under.colour(p));
        worst = math.min(
          worst,
          (math.max(a, b) + .05) / (math.min(a, b) + .05),
        );
      }
    }
    return worst;
  }

  for (final dark in [false, true]) {
    for (final photo in ['meadow', 'night', 'cliffs', '']) {
      testWidgets(
        'over ${photo.isEmpty ? 'a plain page' : 'a photo of $photo'}, ${dark ? 'dark' : 'light'}, the chosen name and icon hold 4.5:1 on their mark',
        (t) async {
          await ready(t, size: const Size(320, 420));
          final image = photo.isEmpty
              ? null
              : MemoryImage(
                  File('example/assets/$photo.jpg').readAsBytesSync(),
                );
          Future<Seen> show({Color? color}) async {
            await t.pumpWidget(
              stage(
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (image != null)
                      Positioned.fill(
                        child: Image(image: image, fit: BoxFit.cover),
                      ),
                    rail(color: color),
                  ],
                ),
                brightness: dark ? Brightness.dark : Brightness.light,
                color: dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
                size: const Size(320, 420),
              ),
            );
            if (image != null) {
              await t.runAsync(
                () => precacheImage(image, t.element(find.byType(Image))),
              );
            }
            await t.pumpAndSettle();
            return see(t);
          }

          final seen = await show(),
              // The same with the chosen name and icon drawn clear: the mark they lie on.
              under = await show(
                color: const Color(0x00000000),
              ),
              line = t.getRect(find.text('Places').first),
              // The test's font fills a square of its size, in the middle of a line 1.2 times as high.
              words = Rect.fromCenter(
                center: line.center,
                width: line.width,
                height: line.height / 1.2,
              ),
              // The chosen tab's icon, above its name.
              glyph = find
                  .byType(ColoredBox)
                  .evaluate()
                  .map((e) => t.getRect(find.byWidget(e.widget)))
                  .firstWhere(
                    (r) =>
                        r.size == const Size(20, 20) &&
                        r.bottom <= line.top &&
                        r.bottom > line.top - 12,
                  ),
              name = least(seen, under, words),
              mark = least(seen, under, glyph);
          expect(name, greaterThanOrEqualTo(4.5), reason: 'the name');
          expect(mark, greaterThanOrEqualTo(4.5), reason: 'the icon');
        },
      );
    }
  }
  group("the chosen tab's mark", () {
    // How much higher than its place the mark is, as a tab bar's is wider than its 86, in whole points.
    double over(double place) => (place * 13.1 / 86).roundToDouble();
    Rect mark(WidgetTester t) => lens(t).rect.shift(room(t).topLeft);
    // A tab's icon fills the size its rail gives it, in a slot a point larger on each side at the usual size of text.
    Widget filled() => Builder(
      builder: (context) => SizedBox.square(
        dimension: IconTheme.of(context).size,
        child: ColoredBox(color: IconTheme.of(context).color!),
      ),
    );
    Rect iconOver(WidgetTester t, Rect line) => find
        .byType(ColoredBox)
        .evaluate()
        .map((e) => t.getRect(find.byWidget(e.widget)))
        .firstWhere(
          (r) =>
              r.width == r.height &&
              r.width >= 20 &&
              r.bottom <= line.top &&
              r.bottom > line.top - 8 &&
              (r.center.dx - line.center.dx).abs() < 1,
        );

    for (final desk in [false, true]) {
      for (final count in [2, 3]) {
        for (final text in [1.0, 1.4]) {
          for (final way in TextDirection.values) {
            testWidgets(
              "is higher than its place by a tab bar's share, with as much room above its icon as under its name: $count tabs between a mark and a picture, ${desk ? "a Mac's" : "a finger's"} sizes, text $text, ${way.name}",
              (t) async {
                final words = names.sublist(0, count);
                for (var chosen = 0; chosen < count; chosen++) {
                  index = chosen;
                  Widget part = GlassTabBar.rail(
                    tabs: [
                      for (final word in words)
                        GlassTab(label: word, icon: filled()),
                    ],
                    index: chosen,
                    onChanged: (_) {},
                    leading: const SizedBox.square(dimension: 32),
                    trailing: const SizedBox.square(dimension: 28),
                    semanticLabel: 'Sections',
                  );
                  if (desk) part = GlassSizes.desktop(child: part);
                  await t.pumpWidget(stage(part, text: text, way: way));
                  await t.pumpAndSettle();
                  final place =
                      t.getCenter(find.text(words[1]).first).dy -
                      t.getCenter(find.text(words[0]).first).dy;
                  final m = mark(t),
                      line = t.getRect(find.text(words[chosen]).first);
                  expect(
                    m.height,
                    closeTo(place + over(place), 1e-6),
                    reason: 'tab $chosen',
                  );
                  expect(m.width, room(t).width, reason: 'tab $chosen');
                  expect(
                    m.center.dy,
                    closeTo(room(t).top + lens(t).room!.middle(chosen), 1e-6),
                    reason: 'tab $chosen, on its place',
                  );
                  // The icon's slot: a point larger on each side, by as much more as the text is larger.
                  final icon = iconOver(t, line),
                      slot = icon.inflate(icon.width / (desk ? 20 : 24));
                  expect(
                    (slot.top - m.top) - (m.bottom - line.bottom),
                    closeTo(0, .5),
                    reason:
                        'tab $chosen: ${slot.top - m.top} above its icon, ${m.bottom - line.bottom} under its name',
                  );
                  expectWordsWhole(
                    t,
                    find.byType(GlassTabBar),
                    reason: 'tab $chosen',
                  );
                }
              },
            );
          }
        }
      }

      testWidgets(
        "lies as far from the rail's end as from its sides at the first tab and the last, and grows from its own height held and pulled, ${desk ? "a Mac's" : "a finger's"} sizes",
        (t) async {
          for (final chosen in [0, 3]) {
            index = chosen;
            final part = desk ? GlassSizes.desktop(child: rail()) : rail();
            await t.pumpWidget(stage(part));
            await t.pumpAndSettle();
            final glass = t.getRect(find.byType(GlassTabBar)), m = mark(t);
            final side = m.left - glass.left;
            expect(glass.right - m.right, closeTo(side, 1e-6));
            expect(
              chosen == 0 ? m.top - glass.top : glass.bottom - m.bottom,
              closeTo(side, 1e-6),
              reason: 'tab $chosen',
            );
          }
          // Held, and pulled along the rail, it grows from its own height by as much as a tab bar's does along it.
          index = 1;
          final part = desk ? GlassSizes.desktop(child: rail()) : rail();
          await t.pumpWidget(stage(part));
          await t.pumpAndSettle();
          final rest = lens(t).rect.height, place = desk ? 44.0 : 54.0;
          final finger = await t.startGesture(at(t, 1));
          for (var i = 0; i < 40; i++) {
            await t.pump(const Duration(milliseconds: 16));
          }
          expect(
            lens(t).rect.height,
            closeTo(rest + 16.6 * place / 54, .1),
            reason: 'held',
          );
          for (var i = 0; i < 6; i++) {
            await finger.moveBy(Offset(0, place / 12));
            await t.pump(const Duration(milliseconds: 16));
            expect(
              lens(t).rect.height,
              greaterThan(rest + 8 * place / 54),
              reason: 'pulled, frame $i',
            );
          }
          await finger.up();
          await t.pumpAndSettle();
        },
      );
    }
  });
}
