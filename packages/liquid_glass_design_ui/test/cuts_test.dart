import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/concentric.dart' show ShapeCut;
import 'package:liquid_glass_design_ui/src/squircle.dart';
import 'package:liquid_glass_design_ui/src/tone.dart' show Toned;

import 'pixels.dart';
import 'scene.dart';

// A browser's graphics chip cuts to a box with the same round corner all round, and leaves the cut out for what lies well inside. For any other
// outline Skia paints a picture on the processor, in every frame.
void main() {
  SceneBinding.instance;
  final own = Squircle.own, round = Squircle.round;
  void browser() {
    Squircle.own = true;
    Squircle.round = true;
  }

  tearDown(() {
    Squircle.own = own;
    Squircle.round = round;
  });

  // Round all round, but for the hair of [Squircle.edge], or square.
  bool even(RRect box) {
    final radii = [
      for (final r in [
        box.tlRadius,
        box.trRadius,
        box.blRadius,
        box.brRadius,
      ]) ...[r.x, r.y],
    ];
    return radii.reduce(math.max) - radii.reduce(math.min) < .005;
  }

  RRect sheet(double head, double foot) => RRect.fromLTRBAndCorners(
    10,
    20,
    310,
    420,
    topLeft: Radius.circular(head),
    topRight: Radius.circular(head),
    bottomLeft: Radius.circular(foot),
    bottomRight: Radius.circular(foot),
  );

  for (final (head, foot) in const [
    (37.0, 53.0),
    (53.0, 37.0),
    (38.0, 0.0),
    (0.0, 38.0),
  ]) {
    test('cuts: corners of $head at the head and $foot at the foot', () {
      final box = sheet(head, foot), parts = Squircle.parts(box);
      expect(parts, hasLength(2));
      expect(parts, everyElement(predicate(even)));
      // Of two boxes with the same sides Skia makes one again, whose corners are uneven. A square one is cut hard and stays by itself.
      expect(parts.last.left, isNot(parts.first.left));
      expect(parts.last.right, isNot(parts.first.right));
      for (var x = 9.25; x < 312; x += 1.5) {
        for (var y = 19.25; y < 422; y += 1.5) {
          final at = Offset(x, y);
          expect(
            parts.every((part) => part.contains(at)),
            box.contains(at),
            reason: '$at',
          );
        }
      }
    });
  }

  test('cuts: a box as round all round stays one box', () {
    browser();
    final box = sheet(20, 20);
    expect(Squircle.parts(box), [Squircle.edge(box)]);
    expect(even(Squircle.edge(box)), isTrue);
  });

  test('cuts: a box round at one side is cut hard at the other', () {
    browser();
    const r = Radius.circular(9), none = Radius.zero;
    for (final (tl, tr, bl, br) in [
      (r, r, none, none),
      (none, none, r, r),
      (r, none, r, none),
      (none, r, none, r),
    ]) {
      final box = RRect.fromLTRBAndCorners(
        0,
        0,
        90,
        40,
        topLeft: tl,
        topRight: tr,
        bottomLeft: bl,
        bottomRight: br,
      );
      final [round, square] = Squircle.parts(box);
      expect((round.isRect, square.isRect), (false, true));
      for (var x = -3.25; x < 94; x += .5) {
        for (var y = -3.25; y < 44; y += .5) {
          final at = Offset(x, y);
          expect(
            round.contains(at) && square.contains(at),
            box.contains(at),
            reason: '$at of $box',
          );
        }
      }
    }
  });

  // What Skia makes of a round box on the screen: it reads the radii anew from the points where the corners end, in 32 bits.
  test('cuts: a round box asks for one shader wherever it lies', () {
    browser();
    final random = math.Random(1), bits = Float32List(1);
    double float(double v) => (bits..[0] = v)[0];
    // Whether the four are the same, whether two and two are, or neither.
    int kind(RRect box, double scale, Offset at) {
      double x(double v) => float(float(v) * scale + float(at.dx));
      double y(double v) => float(float(v) * scale + float(at.dy));
      final wide = {
            for (final r in [box.tlRadiusX, box.blRadiusX])
              x(float(box.left) + float(r)) - x(box.left),
            for (final r in [box.trRadiusX, box.brRadiusX])
              x(box.right) - x(float(box.right) - float(r)),
          },
          high = {
            for (final r in [box.tlRadiusY, box.trRadiusY])
              y(float(box.top) + float(r)) - y(box.top),
            for (final r in [box.blRadiusY, box.brRadiusY])
              y(box.bottom) - y(float(box.bottom) - float(r)),
          };
      return wide.length + high.length;
    }

    final plain = <int>{}, edge = <int>{};
    for (var i = 0; i < 2000; i++) {
      final at = Offset(random.nextDouble() * 900, random.nextDouble() * 2400),
          r = 6 + random.nextDouble() * 40,
          box = RRect.fromRectAndRadius(
            Offset(random.nextDouble() * 20, random.nextDouble() * 20) &
                Size(
                  100 + random.nextDouble() * 300,
                  90 + random.nextDouble() * 500,
                ),
            Radius.circular(r),
          );
      plain.add(kind(box, 3, at));
      edge.add(kind(Squircle.edge(box), 3, at));
    }
    expect(edge, {4});
    // Without that hair it is now this one and now that.
    expect(plain.length, greaterThan(1));
  });

  testWidgets('cuts: a sheet is cut to the same picture in two steps', (
    t,
  ) async {
    final box = sheet(24, 60).shift(const Offset(-10, -20));
    const it = ValueKey('it');
    Widget page(Widget Function(Widget) cut) => Center(
      child: RepaintBoundary(
        key: it,
        child: SizedBox(
          width: 300,
          height: 400,
          child: cut(const ColoredBox(color: Color(0xFF3366CC))),
        ),
      ),
    );
    browser();
    await t.pumpWidget(
      page((what) => ClipPath(clipper: _To(box), child: what)),
    );
    final before = await pixelsOf(t, find.byKey(it));
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      page(
        (what) => ShapeCut(
          shape: GlassShape.rounded(box.tlRadiusX, bottom: box.blRadiusX),
          child: what,
        ),
      ),
    );
    expect(find.byType(RoundClip), findsOneWidget);
    final after = await pixelsOf(t, find.byKey(it));
    var off = 0;
    for (var i = 0; i < before.length; i++) {
      off = math.max(off, (before[i] - after[i]).abs());
    }
    // Skia's edges on the processor, as tests have them, go in quarters of a pixel.
    expect(off, lessThan(33));
  });

  // The lens over a chosen place hides the grey sign that lies there.
  bool holes(WidgetTester t) => t.layers.whereType<ClipPathLayer>().any(
    (clip) => clip.clipPath!.fillType == PathFillType.evenOdd,
  );
  int apart(WidgetTester t) => t.layers.whereType<ColorFilterLayer>().length;

  Widget segments(int value) => stage(
    SizedBox(
      width: 330,
      child: RepaintBoundary(
        key: const ValueKey('it'),
        child: GlassSegmentedControl<int>(
          value: value,
          semanticLabel: 'Span',
          onChanged: (_) {},
          children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
        ),
      ),
    ),
  );

  for (final web in const [false, true]) {
    final where = web ? 'in a browser' : 'in an app';
    testWidgets('cuts: a lens at rest cuts no sign, $where', (t) async {
      if (web) browser();
      await t.pumpWidget(segments(0));
      await t.pumpAndSettle();
      expect((holes(t), apart(t)), (false, 0));
      await t.pumpWidget(segments(2));
      var cut = 0, frames = 0;
      while (t.binding.hasScheduledFrame && frames < 200) {
        await t.pump(const Duration(milliseconds: 16));
        frames++;
        // A browser takes it out of a layer, which its graphics chip can do.
        expect(web ? holes(t) : apart(t) > 0, isFalse);
        if (web ? apart(t) > 0 : holes(t)) cut++;
      }
      // Only while its edge crosses a word.
      expect(cut, inExclusiveRange(2, frames * .8));
      expect((holes(t), apart(t)), (false, 0));
    });
  }

  testWidgets('cuts: a browser shows the same as the lens glides', (t) async {
    final shown = <List<List<int>>>[];
    for (final web in const [false, true]) {
      Squircle.round = web;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(segments(0));
      await t.pumpAndSettle();
      await t.pumpWidget(segments(2));
      shown.add([
        for (var i = 0; i < 12; i++)
          await () async {
            await t.pump(const Duration(milliseconds: 32));
            return pixelsOf(t, find.byKey(const ValueKey('it')));
          }(),
      ]);
    }
    for (var i = 0; i < 12; i++) {
      final a = shown[0][i], b = shown[1][i];
      var many = 0;
      for (var k = 0; k < a.length; k++) {
        if ((a[k] - b[k]).abs() > 24) many++;
      }
      expect(many, lessThan(40), reason: 'frame $i');
    }
  });

  testWidgets(
    'cuts: a browser shows the same as the tab bar folds with its lens up',
    (t) async {
      const it = ValueKey('it'), size = Size(402, 700);
      final shown = <List<List<int>>>[];
      var layered = 0;
      for (final web in const [false, true]) {
        if (web) browser();
        final page = ScrollController();
        addTearDown(page.dispose);
        Widget app(int index) => stage(
          SizedBox.fromSize(
            size: size,
            child: RepaintBoundary(
              key: it,
              child: Stack(
                children: [
                  ListView.builder(
                    controller: page,
                    itemCount: 80,
                    itemBuilder: (context, i) =>
                        SizedBox(height: 68, child: Text('Track ${i + 1}')),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: GlassTabBar(
                      index: index,
                      onChanged: (_) {},
                      controller: page,
                      shrinksOnScroll: true,
                      tabs: [
                        for (final name in const [
                          'Listen',
                          'Browse',
                          'Library',
                        ])
                          GlassTab(
                            label: name,
                            icon: const SizedBox.square(
                              dimension: 24,
                              child: ColoredBox(color: Color(0xFF336699)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          size: size,
        );
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(app(0));
        await t.pumpAndSettle();
        final finger = await t.startGesture(const Offset(200, 400));
        await finger.moveBy(const Offset(0, -30));
        await t.pumpWidget(app(2));
        final frames = <List<int>>[];
        for (var i = 0; i < 24; i++) {
          await finger.moveBy(const Offset(0, -12));
          await t.pump(const Duration(milliseconds: 16));
          if (web) {
            expect(t.layers.whereType<ClipPathLayer>(), isEmpty);
            if (apart(t) > 0) layered++;
          }
          if (i.isEven) frames.add(await pixelsOf(t, find.byKey(it)));
        }
        shown.add(frames);
        await finger.up();
        await t.pumpAndSettle();
      }
      expect(layered, greaterThan(3));
      for (var i = 0; i < shown[0].length; i++) {
        final a = shown[0][i], b = shown[1][i];
        var many = 0;
        for (var k = 0; k < a.length; k++) {
          if ((a[k] - b[k]).abs() > 24) many++;
        }
        expect(many, lessThan(60), reason: 'frame $i');
      }
    },
  );

  testWidgets('cuts: words that take their tone from the glass stay on it', (
    t,
  ) async {
    browser();
    Widget toned(int value) => stage(
      SizedBox(
        width: 330,
        child: GlassSegmentedControl<int>(
          value: value,
          semanticLabel: 'Span',
          onChanged: (_) {},
          children: const {
            0: Toned(on: true, child: Text('Day')),
            1: Toned(on: true, child: Text('Week')),
            2: Toned(on: true, child: Text('Month')),
          },
        ),
      ),
    );
    await t.pumpWidget(toned(0));
    await t.pumpAndSettle();
    await t.pumpWidget(toned(2));
    var cut = 0;
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(apart(t), 0);
      if (holes(t)) cut++;
    }
    expect(cut, greaterThan(2));
  });

  // A label may paint more than its words. Beside it the same, drawn by what holds nothing: that the lens has always seen.
  final swatches = <String, (Widget, Widget)>{
    'on a colour': (
      const SizedBox(
        width: 84,
        height: 20,
        child: ColoredBox(
          color: Color(0xFF30B0C7),
          child: Center(child: Text('i', style: TextStyle(fontSize: 9))),
        ),
      ),
      const SizedBox(
        width: 84,
        height: 20,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: ColoredBox(color: Color(0xFF30B0C7))),
            Text('i', style: TextStyle(fontSize: 9)),
          ],
        ),
      ),
    ),
    'with a shadow': (
      const DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Color(0xFFFF2D55), spreadRadius: 9)],
        ),
        child: SizedBox(width: 24, height: 6),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 3, vertical: 3),
        child: SizedBox(
          width: 18,
          height: 0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -12,
                right: -12,
                top: -12,
                bottom: -12,
                child: ColoredBox(color: Color(0xFFFF2D55)),
              ),
            ],
          ),
        ),
      ),
    ),
  };
  for (final MapEntry(key: name, value: (label, same)) in swatches.entries) {
    for (final web in const [false, true]) {
      testWidgets(
        'cuts: a label $name is cut as a whole, ${web ? 'in a '
                  'browser' : 'in an app'}',
        (t) async {
          if (web) browser();
          final shown = <List<List<int>>>[];
          for (final what in [label, same]) {
            Widget page(int value) => stage(
              SizedBox(
                width: 330,
                child: RepaintBoundary(
                  key: const ValueKey('it'),
                  child: GlassSegmentedControl<int>(
                    value: value,
                    semanticLabel: 'Span',
                    onChanged: (_) {},
                    children: {0: what, 1: what, 2: what},
                  ),
                ),
              ),
            );
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(page(0));
            await t.pumpAndSettle();
            await t.pumpWidget(page(2));
            final frames = <List<int>>[];
            for (var i = 0; i < 24; i++) {
              await t.pump(const Duration(milliseconds: 16));
              frames.add(await pixelsOf(t, find.byKey(const ValueKey('it'))));
            }
            shown.add(frames);
          }
          for (var i = 0; i < 24; i++) {
            final a = shown[0][i], b = shown[1][i];
            var many = 0;
            for (var k = 0; k < a.length; k++) {
              if ((a[k] - b[k]).abs() > 24) many++;
            }
            expect(many, lessThan(40), reason: 'frame $i');
          }
        },
      );
    }
  }

  testWidgets('cuts: a badge on the chosen tab asks for none', (t) async {
    await t.pumpWidget(
      stage(
        SizedBox(
          width: 372,
          child: GlassTabBar(
            index: 0,
            onChanged: (_) {},
            tabs: [
              for (final (i, name) in const ['Now', 'Do', 'All', 'Say'].indexed)
                GlassTab(
                  icon: GlassBadge(
                    count: i == 0 ? 12 : 0,
                    semanticLabel: 'questions',
                    place: GlassBadgePlace.icon,
                    child: const Icon(IconData(0x41)),
                  ),
                  label: name,
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('12'), findsWidgets);
    expect(holes(t), isFalse);
  });

  // How far two pictures are from each other at most.
  int apartBy(Uint8List a, Uint8List b) {
    expect(a.length, b.length);
    var off = 0;
    for (var i = 0; i < a.length; i++) {
      off = math.max(off, (a[i] - b[i]).abs());
    }
    return off;
  }

  const it = ValueKey('it');
  Widget seen(Widget child, [TextDirection way = TextDirection.ltr]) => stage(
    RepaintBoundary(
      key: it,
      child: ColoredBox(color: const Color(0xFFE8E0C8), child: child),
    ),
    way: way,
  );

  for (final (name, layers, part) in [
    (
      'a face and its presence dot',
      1,
      const GlassAvatar(
        initials: 'AL',
        size: 80,
        color: Color(0xFFFF8800),
        presenceColor: Color(0xFF34C759),
      ),
    ),
    (
      'four faces side by side and the count of the rest',
      1,
      GlassAvatarGroup(
        max: 4,
        children: [
          for (final (name, hue) in const [
            ('AL', 0xFFFF8800),
            ('BO', 0xFF0088FF),
            ('CY', 0xFF8844CC),
            ('DI', 0xFF22AA66),
            ('ED', 0xFFCC2244),
          ])
            GlassAvatar(initials: name, color: Color(hue)),
        ],
      ),
    ),
    (
      'two faces with dots side by side',
      3,
      const GlassAvatarGroup(
        children: [
          GlassAvatar(
            initials: 'AL',
            color: Color(0xFFFF8800),
            presenceColor: Color(0xFF34C759),
          ),
          GlassAvatar(
            initials: 'BO',
            color: Color(0xFF0088FF),
            presenceColor: Color(0xFF34C759),
          ),
        ],
      ),
    ),
  ]) {
    testWidgets('cuts: $name look the same in a browser', (t) async {
      await ready(t);
      for (final way in TextDirection.values) {
        Squircle.round = false;
        await t.pumpWidget(seen(part, way));
        expect(apart(t), 0);
        final before = await pixelsOf(t, find.byKey(it));
        await t.pumpWidget(const SizedBox());
        Squircle.round = true;
        await t.pumpWidget(seen(part, way));
        // Nothing but whole circles is cut out by an outline.
        expect(apart(t), layers);
        final after = await pixelsOf(t, find.byKey(it));
        await t.pumpWidget(const SizedBox());
        // As above, in quarters of a pixel.
        expect(apartBy(before, after), lessThan(33), reason: '$way');
      }
    });
  }

  testWidgets(
    "cuts: a row on a colour of its own keeps to the card's corners",
    (t) async {
      const size = Size(402, 400);
      await ready(t, size: size);
      final shown = <Uint8List>[];
      for (final web in const [false, true]) {
        if (web) browser();
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            size: size,
            Overlay.wrap(
              child: RepaintBoundary(
                key: it,
                child: ColoredBox(
                  color: const Color(0xFFE8E0C8),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: GlassListSection(
                      children: [
                        for (final name in const ['One', 'Two', 'Three'])
                          ColoredBox(
                            color: const Color(0xFFCC2244),
                            child: GlassListRow(title: Text(name)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // By an outline in an app alone.
        final outline = paints..clipPath();
        expect(find.byType(GlassListSection), web ? isNot(outline) : outline);
        shown.add(await pixelsOf(t, find.byKey(it)));
      }
      final [app, page] = shown;
      // Round corners in place of Apple's are less than half a point off, and the edges go in quarters of a pixel.
      const contrast = 0xE0 - 0x22;
      expect(apartBy(app, page), lessThan(contrast * .75));
    },
  );

  // Each of these casts a shadow round itself alone, as it may be see-through, and moves or grows meanwhile.
  const orange = ColoredBox(color: Color(0xFFFF9500)),
      green = SizedBox(
        width: 180,
        height: 120,
        child: ColoredBox(color: Color(0xFF34C759)),
      ),
      from = ValueKey('from'),
      phone = Size(402, 700);
  final nav = GlobalKey<NavigatorState>(), open = ValueNotifier(false);
  tearDownAll(open.dispose);
  for (final (name, size, page, opens)
      in <(String, Size, Widget, Future<void> Function(WidgetTester t))>[
        (
          'what a context menu lifts',
          phone,
          Center(
            child: GlassContextMenu(
              items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
              preview: const SizedBox(width: 260, height: 200, child: orange),
              child: const KeyedSubtree(key: from, child: green),
            ),
          ),
          (t) async {
            final finger = await t.startGesture(t.getCenter(find.byKey(from)));
            await t.pump();
            await t.pump(const Duration(milliseconds: 780));
            await finger.up();
          },
        ),
        (
          'a page that comes out of a card',
          phone,
          const Align(
            alignment: Alignment(-.6, .4),
            child: GlassSource(
              key: from,
              shape: GlassShape.rounded(20),
              child: green,
            ),
          ),
          (t) async {
            unawaited(
              nav.currentState!.push(
                GlassPageRoute<void>(from: from, builder: (_) => orange),
              ),
            );
          },
        ),
        (
          "a sheet's card on an iPad",
          const Size(700, 760),
          ValueListenableBuilder(
            valueListenable: open,
            builder: (context, open, _) => GlassSheet(
              open: open,
              onOpenChanged: (_) {},
              heights: const [1],
              content: (context) => const SizedBox.expand(),
              child: orange,
            ),
          ),
          (t) async => open.value = true,
        ),
      ]) {
    testWidgets('cuts: $name looks the same in a browser', (t) async {
      await ready(t, size: size);
      final shown = <List<Seen>>[];
      for (final web in const [false, true]) {
        if (web) browser();
        open.value = false;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(GlassApp(navigatorKey: nav, home: page));
        await t.pumpAndSettle();
        await opens(t);
        await t.pump();
        final film = <Seen>[];
        for (var i = 0; i < 12; i++) {
          film.add(await see(t, const Duration(milliseconds: 33)));
          if (web) expect(t.layers.whereType<ClipPathLayer>(), isEmpty);
        }
        shown.add(film);
      }
      final [app, web] = shown;
      expect(app.first.changed(app.last), isNot(Rect.zero));
      for (var i = 0; i < app.length; i++) {
        final a = app[i].rgba, b = web[i].rgba;
        var many = 0;
        for (var k = 0; k < a.length; k++) {
          if ((a[k] - b[k]).abs() > 24) many++;
        }
        // Round corners in place of Apple's, along the edge alone.
        expect(many, lessThan(a.length / 1000), reason: 'frame $i');
      }
    });
  }

  // As an app cuts a picture of its own.
  for (final (name, corners, clipper) in [
    ('the same corners', const BorderRadius.all(Radius.circular(26)), null),
    (
      'corners at one side',
      const BorderRadiusDirectional.horizontal(start: Radius.circular(26)),
      null,
    ),
    ('a clipper', BorderRadius.zero, _Slides(ValueNotifier(12))),
  ]) {
    testWidgets('cuts: an app cuts by $name as Flutter does', (t) async {
      const it = ValueKey('it');
      Future<Uint8List> seen(Widget child, TextDirection way) async {
        await t.pumpWidget(
          Directionality(
            textDirection: way,
            child: Center(
              child: RepaintBoundary(
                key: it,
                child: SizedBox(width: 200, height: 120, child: child),
              ),
            ),
          ),
        );
        return pixelsOf(t, find.byKey(it));
      }

      const ink = ColoredBox(color: Color(0xFFCC3366));
      for (final way in TextDirection.values) {
        final flutters = await seen(
          ClipRSuperellipse(
            borderRadius: corners,
            clipper: clipper,
            child: ink,
          ),
          way,
        );
        Future<Uint8List> mine() => seen(
          GlassClipRSuperellipse(
            borderRadius: corners,
            clipper: clipper,
            child: ink,
          ),
          way,
        );
        expect(await mine(), flutters);
        browser();
        final cut = await mine();
        expect(find.byType(ClipRSuperellipse), findsNothing);
        var off = 0;
        for (var i = 3; i < cut.length; i += 4) {
          if ((cut[i] - flutters[i]).abs() > 130) off++;
        }
        expect(off, 0, reason: '$way');
        Squircle.own = Squircle.round = false;
      }
    });
  }

  testWidgets('cuts: a clipper of an app says when to cut anew', (t) async {
    browser();
    final left = ValueNotifier(12.0);
    addTearDown(left.dispose);
    await t.pumpWidget(
      Center(
        child: SizedBox(
          width: 200,
          height: 120,
          child: GlassClipRSuperellipse(
            clipper: _Slides(left),
            // Has the cut be a layer, which can be asked.
            child: const RepaintBoundary(
              child: ColoredBox(color: Color(0xFFCC3366)),
            ),
          ),
        ),
      ),
    );
    double cut() => t.layers.whereType<ClipRRectLayer>().single.clipRRect!.left;
    final before = cut();
    left.value = 40;
    await t.pump();
    expect(cut() - before, moreOrLessEquals(28, epsilon: .01));
  });

  testWidgets('cuts: a button that is held fills from the start', (t) async {
    await ready(t);
    for (final way in TextDirection.values) {
      for (final web in const [false, true]) {
        Squircle.round = web;
        await t.pumpWidget(
          seen(GlassHoldToConfirm(label: 'Hold to end', onConfirm: () {}), way),
        );
        await t.pumpAndSettle();
        final box = t.getRect(find.byKey(it));
        final hold = await t.startGesture(box.center);
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
        final whole = await pixelsOf(t, find.byKey(it)),
            wide = whole.length ~/ 4 ~/ box.height.round();
        List<int> at(double x, double y) {
          final i = (y.floor() * wide + x.floor()) * 4;
          return whole.sublist(i, i + 3);
        }

        final start = way == TextDirection.ltr ? 9.0 : box.width - 10,
            end = box.width - 1 - start;
        expect(
          at(start, box.height / 2),
          isNot(at(end, box.height / 2)),
          reason: '$way: filled at the start alone',
        );
        // The page beside its round corner.
        for (final x in [start, end]) {
          expect(at(x < box.width / 2 ? 0 : box.width - 1, 0), [
            0xE8,
            0xE0,
            0xC8,
          ], reason: '$way at $x');
        }
        await hold.up();
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
      }
    }
  });
}

class _To extends CustomClipper<Path> {
  const _To(this.box);
  final RRect box;

  @override
  Path getClip(Size size) => Path()..addRRect(box);

  @override
  bool shouldReclip(_To old) => old.box != box;
}

// Cuts what lies right of a line that moves.
class _Slides extends CustomClipper<RSuperellipse> {
  _Slides(this.left) : super(reclip: left);

  final ValueNotifier<double> left;

  @override
  RSuperellipse getClip(Size size) => RSuperellipse.fromLTRBR(
    left.value,
    6,
    size.width - 6,
    size.height - 6,
    const Radius.circular(30),
  );

  @override
  bool shouldReclip(_Slides old) => old.left != left;
}
