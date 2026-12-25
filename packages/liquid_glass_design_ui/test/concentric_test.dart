import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/source.dart';

import 'scene.dart';

// Corners that follow those of what holds a part. The numbers of the first group are Apple's own, read from its ConcentricRectangle.
void main() {
  SceneBinding.instance;

  /// How round what [part] cuts is: top left, top right, bottom left, bottom right.
  List<double> cut(WidgetTester t, [Finder? part]) {
    final canvas = TestRecordingCanvas();
    t
        .renderObject(part ?? find.byType(GlassConcentricClip))
        .paint(TestRecordingPaintingContext(canvas), Offset.zero);
    for (final RecordedInvocation(:invocation) in canvas.invocations) {
      switch (invocation.positionalArguments.firstOrNull) {
        case final RSuperellipse r
            when invocation.memberName == #clipRSuperellipse:
          return [r.tlRadiusX, r.trRadiusX, r.blRadiusX, r.brRadiusX];
        case Rect _ when invocation.memberName == #clipRect:
          return [0, 0, 0, 0];
      }
    }
    fail('nothing is cut');
  }

  Widget app(Widget child, {TextDirection way = TextDirection.ltr}) =>
      Directionality(
        textDirection: way,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(440, 480)),
          child: GlassScope(child: child),
        ),
      );

  // A box of 160 by 110 with a part in it, that many points from its sides.
  Widget box(
    EdgeInsets inside, {
    GlassShape shape = const GlassShape.rounded(40),
    Widget part = const GlassConcentricClip(child: SizedBox.expand()),
  }) => app(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 160,
        height: 110,
        child: GlassContainerShape(
          shape: shape,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: inside.left,
                top: inside.top,
                right: inside.right,
                bottom: inside.bottom,
                child: part,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  group('each corner is the container\'s less the larger distance', () {
    const Map<String, (EdgeInsets, List<double>)> places = {
      'at its edge': (EdgeInsets.zero, [40, 40, 40, 40]),
      '10 in': (EdgeInsets.all(10), [30, 30, 30, 30]),
      '10 across, 20 down': (
        EdgeInsets.fromLTRB(10, 20, 10, 20),
        [20, 20, 20, 20],
      ),
      'each side another': (EdgeInsets.fromLTRB(30, 5, 0, 8), [10, 35, 10, 32]),
      'far from one side': (
        EdgeInsets.fromLTRB(10, 10, 60, 10),
        [30, 0, 30, 0],
      ),
      '5 outside': (EdgeInsets.all(-5), [45, 45, 45, 45]),
    };
    for (final MapEntry(key: name, value: (inside, corners))
        in places.entries) {
      testWidgets(name, (t) async {
        await t.pumpWidget(box(inside));
        expect(cut(t), corners);
      });
    }

    testWidgets('never more than half the shorter side', (t) async {
      await t.pumpWidget(box(const EdgeInsets.fromLTRB(2, 2, 2, 78)));
      expect(cut(t), [15, 15, 0, 0]);
    });

    testWidgets('a capsule is as round as half its height', (t) async {
      await t.pumpWidget(
        box(const EdgeInsets.all(10), shape: const GlassShape.capsule()),
      );
      expect(cut(t), [45, 45, 45, 45]);
    });

    testWidgets('with a least and with all alike', (t) async {
      const inside = EdgeInsets.fromLTRB(10, 10, 60, 10);
      Widget clip({double minimum = 0, bool uniform = false}) => box(
        inside,
        part: GlassConcentricClip(
          minimum: minimum,
          uniform: uniform,
          child: const SizedBox.expand(),
        ),
      );
      await t.pumpWidget(clip(minimum: 12));
      expect(cut(t), [30, 12, 30, 12]);
      await t.pumpWidget(clip(uniform: true));
      expect(cut(t), [30, 30, 30, 30]);
    });

    testWidgets('by the side it is on, whichever way one reads', (t) async {
      Widget row(TextDirection way) => app(
        way: way,
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 160,
            height: 110,
            child: GlassContainerShape(
              shape: const GlassShape.rounded(40),
              child: Row(
                children: [
                  SizedBox(width: 60),
                  Expanded(
                    child: GlassConcentricClip(child: SizedBox.expand()),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpWidget(row(TextDirection.ltr));
      expect(cut(t), [0, 40, 0, 40]);
      await t.pumpWidget(row(TextDirection.rtl));
      expect(cut(t), [40, 0, 40, 0]);
    });

    // Apple's own numbers for rows of 90, 10 apart and 10 in, in a box of 300 by 400.
    testWidgets('in what scrolls, at every place of the way', (t) async {
      for (final build in <Widget Function(ScrollController, List<Widget>)>[
        (c, rows) => ListView(
          controller: c,
          padding: const EdgeInsets.all(10),
          children: rows,
        ),
        (c, rows) => SingleChildScrollView(
          controller: c,
          padding: const EdgeInsets.all(10),
          child: Column(children: rows),
        ),
      ]) {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          app(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                height: 400,
                child: GlassContainerShape(
                  shape: const GlassShape.rounded(40),
                  child: build(scroll, [
                    for (var i = 0; i < 12; i++)
                      Padding(
                        key: ValueKey(i),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: const SizedBox(
                          height: 90,
                          width: double.infinity,
                          child: GlassConcentricClip(
                            child: RepaintBoundary(
                              child: ColoredBox(color: Color(0xFF0088FF)),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        );
        // What is on the screen, not what it would be painted like now.
        List<double> shown(int i) {
          final painted = t
              .renderObject(
                find.descendant(
                  of: find.byKey(ValueKey(i)),
                  matching: find.byType(GlassConcentricClip),
                ),
              )
              .debugLayer;
          return switch (painted) {
            ClipRSuperellipseLayer(:final clipRSuperellipse?) => [
              clipRSuperellipse.tlRadiusX,
              clipRSuperellipse.blRadiusX,
            ],
            _ => [0, 0],
          };
        }

        for (final (at, rows) in const [
          (0.0, [(30.0, 0.0), (0.0, 0.0), (0.0, 0.0), (0.0, 30.0)]),
          (5.0, [(30.0, 0.0), (0.0, 0.0), (0.0, 0.0), (0.0, 30.0)]),
          (20.0, [(30.0, 0.0), (0.0, 0.0), (0.0, 0.0), (0.0, 20.0)]),
          (60.0, [(30.0, 0.0), (0.0, 0.0), (0.0, 0.0), (0.0, 0.0)]),
          (0.0, [(30.0, 0.0), (0.0, 0.0), (0.0, 0.0), (0.0, 30.0)]),
        ]) {
          scroll.jumpTo(at);
          await t.pump();
          for (final (i, (top, bottom)) in rows.indexed) {
            expect(shown(i), [top, bottom], reason: 'row $i at $at');
          }
        }
      }
    });

    testWidgets('and with nothing round it the least', (t) async {
      await t.pumpWidget(
        app(
          const Center(
            child: GlassConcentricClip(
              minimum: 7,
              child: SizedBox(width: 50, height: 50),
            ),
          ),
        ),
      );
      expect(cut(t), [7, 7, 7, 7]);
    });
  });

  testWidgets('a touch in a corner that is cut off goes by', (t) async {
    var taps = 0;
    await t.pumpWidget(
      box(
        EdgeInsets.zero,
        part: GlassConcentricClip(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await t.tapAt(const Offset(3, 3));
    expect(taps, 0);
    await t.tapAt(const Offset(40, 3));
    expect(taps, 1);
  });

  group('what holds parts says it itself', () {
    const clip = GlassConcentricClip(child: SizedBox(height: 60));

    testWidgets('a card', (t) async {
      await t.pumpWidget(
        app(
          const Center(
            child: SizedBox(
              width: 300,
              child: GlassCard(padding: EdgeInsets.all(8), child: clip),
            ),
          ),
        ),
      );
      expect(cut(t), [18, 18, 18, 18]);
    });

    testWidgets('a card that itself lies in another box', (t) async {
      await t.pumpWidget(
        box(
          const EdgeInsets.all(10),
          part: const GlassCard(
            shape: GlassShape.concentric(),
            padding: EdgeInsets.all(6),
            child: GlassConcentricClip(child: SizedBox.expand()),
          ),
        ),
      );
      expect(cut(t), [24, 24, 24, 24]);
    });

    testWidgets('a list, at its first and its last row', (t) async {
      Widget list(int count) => app(
        ListView(
          children: [
            GlassListSection(
              children: [
                for (var i = 0; i < count; i++)
                  Padding(
                    key: ValueKey(i),
                    padding: const EdgeInsets.all(8),
                    child: clip,
                  ),
              ],
            ),
          ],
        ),
      );
      Finder row(int i) => find.descendant(
        of: find.byKey(ValueKey(i)),
        matching: find.byType(GlassConcentricClip),
      );
      await t.pumpWidget(list(3));
      expect(cut(t, row(0)), [18, 18, 0, 0]);
      expect(cut(t, row(1)), [0, 0, 0, 0]);
      expect(cut(t, row(2)), [0, 0, 18, 18]);
      await t.pumpWidget(list(1));
      await t.pumpAndSettle();
      expect(cut(t, row(0)), [18, 18, 18, 18]);
    });

    testWidgets('of a sheet that grows out of a card, all the way', (t) async {
      const key = Key('card');
      var open = false;
      late StateSetter set;
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          brightness: Brightness.light,
          home: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return GlassSheet(
                open: open,
                onOpenChanged: (_) {},
                from: key,
                shape: const GlassShape.rounded(38),
                content: (context) => const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(height: 200, child: clip),
                ),
                child: const Center(
                  child: GlassSource(
                    key: key,
                    child: SizedBox(width: 100, height: 60),
                  ),
                ),
              );
            },
          ),
        ),
      );
      set(() => open = true);
      await t.pump();
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 60));
        expect(cut(t), [28, 28, 28, 28], reason: 'after ${60 * (i + 1)} ms');
      }
      await t.pumpAndSettle();
      expect(cut(t), [28, 28, 28, 28]);
    });

    testWidgets('a card that something grows out of starts with its corners', (
      t,
    ) async {
      GlassShape shape() =>
          t.allRenderObjects.whereType<SourceBox>().single.shape;
      const key = Key('part');
      await t.pumpWidget(
        box(
          const EdgeInsets.all(10),
          part: const GlassSource(
            key: key,
            shape: GlassShape.concentric(),
            child: SizedBox.expand(),
          ),
        ),
      );
      expect(shape().resolve(const Size(140, 90)), 30);
      // With nothing round it, square ones.
      await t.pumpWidget(
        app(
          const GlassSource(
            key: key,
            shape: GlassShape.concentric(),
            child: SizedBox.expand(),
          ),
        ),
      );
      expect(shape().resolve(const Size(140, 90)), 0);
    });

    testWidgets('a popover and a sheet', (t) async {
      Widget over(Widget child) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: GlassScope(
            child: Overlay.wrap(child: Center(child: child)),
          ),
        ),
      );
      const content = Padding(
        padding: EdgeInsets.all(10),
        child: SizedBox(width: 200, child: clip),
      );
      await t.pumpWidget(
        over(
          GlassPopover(
            open: true,
            content: (context) => content,
            child: const SizedBox(width: 60, height: 40),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(cut(t), [24, 24, 24, 24]);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        over(
          GlassSheet(
            open: true,
            shape: const GlassShape.rounded(38),
            content: (context) => const Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(height: 300, child: clip),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(cut(t), [28, 28, 28, 28]);
    });

    testWidgets('a page, where the platform tells the screen\'s corners', (
      t,
    ) async {
      Widget screen(BorderRadius? corners) => MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          displayCornerRadii: corners,
        ),
        child: const GlassApp(
          home: Padding(
            padding: EdgeInsets.all(10),
            child: GlassConcentricClip(minimum: 5, child: SizedBox.expand()),
          ),
        ),
      );
      await t.pumpWidget(screen(null));
      expect(cut(t), [5, 5, 5, 5]);
      // An app can learn of them after it has started: the page stays the one it was.
      final page = t.element(find.byType(GlassConcentricClip));
      await t.pumpWidget(screen(BorderRadius.circular(62)));
      expect(t.element(find.byType(GlassConcentricClip)), same(page));
      expect(cut(t), [52, 52, 52, 52]);
    });
  });

  // What the glass itself is drawn like, not what it is told.
  group('a concentric shape', () {
    const ground = Color(0xFF6FB0D6);

    // A box of 300 by [height] with corners of 40.
    Widget held(Widget part, {double height = 200}) => app(
      ColoredBox(
        color: ground,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: height,
            child: GlassContainerShape(
              shape: const GlassShape.rounded(40),
              child: Padding(padding: const EdgeInsets.all(12), child: part),
            ),
          ),
        ),
      ),
    );

    Widget glass(GlassShape shape) =>
        Glass(shape: shape, child: const SizedBox.expand());

    testWidgets('of glass draws as one of that radius', (t) async {
      await ready(t);
      await t.pumpWidget(held(glass(const GlassShape.rounded(28))));
      final told = await see(t);
      await t.pumpWidget(held(glass(const GlassShape.concentric())));
      expect((await see(t)).changed(told, by: 0), Rect.zero);
      // Not where the corners are the glass's own.
      await t.pumpWidget(held(glass(const GlassShape.rounded(20))));
      expect((await see(t)).changed(told, by: 0), isNot(Rect.zero));
    });

    testWidgets('follows in the same frame as its container grows', (t) async {
      await ready(t);
      // Its lower side stays where it is, so nothing but the distance to the container's changes.
      Widget at(double height, GlassShape shape) => held(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 276, height: 100, child: glass(shape)),
        ),
        height: height,
      );
      await t.pumpWidget(at(140, const GlassShape.rounded(28, bottom: 12)));
      final told = await see(t);
      await t.pumpWidget(const SizedBox());
      final height = ValueNotifier(124.0);
      addTearDown(height.dispose);
      await t.pumpWidget(
        ValueListenableBuilder(
          valueListenable: height,
          builder: (context, height, child) =>
              at(height, const GlassShape.concentric()),
        ),
      );
      expect((await see(t)).changed(told, by: 0), isNot(Rect.zero));
      height.value = 140;
      expect((await see(t)).changed(told, by: 0), Rect.zero);
    });

    // A piece of 160 by 60, 12 points in from the left, or the right, and from above, 20 from below.
    Widget beside(Alignment side, GlassShape shape, {bool grouped = false}) {
      final part = Align(
        alignment: side,
        child: SizedBox(width: 160, height: 60, child: glass(shape)),
      );
      return held(grouped ? GlassGroup(child: part) : part, height: 92);
    }

    for (final (name, side) in const [
      ('left', Alignment.topLeft),
      ('right', Alignment.topRight),
    ]) {
      testWidgets('has four of its own, at the $name', (t) async {
        await ready(t);
        Future<Seen> of(GlassShape shape) async {
          await t.pumpWidget(beside(side, shape));
          return see(t);
        }

        // Near the container's side as round as that asks for, and at the far one not at all.
        final near = await of(const GlassShape.rounded(28, bottom: 20)),
            far = await of(const GlassShape.rounded(0)),
            own = await of(const GlassShape.concentric());
        // Of a side of 160 a corner of 28 beside one of 0 has all, but rounds and eases only 45 of it.
        final middle = side == Alignment.topLeft ? 92.0 : 208.0;
        final (left, right) = side == Alignment.topLeft
            ? (near, far)
            : (far, near);
        final besideLeft = own.changed(left, by: 0),
            besideRight = own.changed(right, by: 0);
        expect(besideLeft, isNot(Rect.zero));
        expect(besideLeft.left, greaterThan(middle));
        expect(besideRight, isNot(Rect.zero));
        expect(besideRight.right, lessThan(middle));
      });
    }

    testWidgets(
      'a large corner eases past the middle of a side beside a small one',
      (t) async {
        await ready(t);
        Widget at(GlassShape shape) => held(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 152, height: 56, child: glass(shape)),
          ),
          height: 100,
        );
        await t.pumpWidget(at(const GlassShape.rounded(8)));
        final small = await see(t);
        await t.pumpWidget(at(const GlassShape.rounded(8, bottom: 28)));
        // SwiftUI's own outline of these corners leaves the straight side 20 points from the top, and is a quarter of a point inside it at 28.
        final from = (await see(t)).changed(small, by: 20).top - 12;
        expect(from, inInclusiveRange(20, 26));
      },
    );

    testWidgets('has four alike in a group', (t) async {
      await ready(t);
      await t.pumpWidget(
        beside(Alignment.topLeft, const GlassShape.rounded(28), grouped: true),
      );
      final told = await see(t);
      await t.pumpWidget(
        beside(Alignment.topLeft, const GlassShape.concentric(), grouped: true),
      );
      expect((await see(t)).changed(told, by: 0), Rect.zero);
    });

    testWidgets('of a button is that of its ring too', (t) async {
      await ready(t);
      Widget button(GlassShape shape) => held(
        GlassButton(
          autofocus: true,
          shape: shape,
          onPressed: () {},
          child: const Text('Save'),
        ),
      );
      Future<Seen> rest() async => (await film(t, 40)).last;
      await t.pumpWidget(button(const GlassShape.rounded(28)));
      final told = await rest();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(button(const GlassShape.concentric()));
      expect((await rest()).changed(told, by: 0), Rect.zero);
    });

    testWidgets('is the part\'s own where nothing holds it', (t) async {
      await ready(t);
      Widget alone(GlassShape shape) => app(
        ColoredBox(
          color: ground,
          child: Center(
            child: SizedBox(width: 200, height: 60, child: glass(shape)),
          ),
        ),
      );
      for (final (own, asked) in const [
        (GlassShape.capsule(), GlassShape.concentric()),
        (GlassShape.rounded(9), GlassShape.concentric(minimum: 9)),
      ]) {
        await t.pumpWidget(alone(own));
        final told = await see(t);
        await t.pumpWidget(alone(asked));
        expect((await see(t)).changed(told, by: 0), Rect.zero);
      }
    });
  });

  testWidgets('in a list of 100 rows only what comes into view is measured', (
    t,
  ) async {
    final counted = _Counted();
    Widget page({required bool cut}) => app(
      ListView(
        itemExtent: 60,
        children: [
          for (var i = 0; i < 100; i++)
            GlassContainerShape(
              shape: counted,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: cut
                    ? GlassConcentricClip(child: ColoredBox(color: Color(i)))
                    : ColoredBox(color: Color(i)),
              ),
            ),
        ],
      ),
    );
    int layers() {
      var n = 0;
      void count(Layer layer) {
        n++;
        if (layer is ContainerLayer) {
          for (var c = layer.firstChild; c != null; c = c.nextSibling) {
            count(c);
          }
        }
      }

      count(t.binding.renderViews.single.debugLayer!);
      return n;
    }

    await t.pumpWidget(page(cut: false));
    final plain = layers();
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(page(cut: true));
    expect(layers(), plain);
    // Those on the screen and in the room kept ready round it.
    expect(counted.times, lessThan(25));
    counted.times = 0;
    final position = t.state<ScrollableState>(find.byType(Scrollable)).position;
    for (var i = 1; i <= 30; i++) {
      position.jumpTo(i * 10);
      await t.pump();
    }
    // 300 points further: five rows.
    expect(counted.times, lessThanOrEqualTo(6));
  });
}

class _Counted extends GlassShape {
  _Counted() : super.rounded(26);

  static int _times = 0;
  int get times => _times;
  set times(int value) => _times = value;

  @override
  // ignore: invalid_use_of_internal_member
  BorderRadius cornersOn(Size size) {
    _times++;
    // ignore: invalid_use_of_internal_member
    return super.cornersOn(size);
  }
}
