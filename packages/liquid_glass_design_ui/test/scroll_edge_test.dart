import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';

import 'scene.dart';

// One period of a 12-point cosine grating on the simulator, as its columns read.
const _period = [5, 38, 95, 160, 217, 250, 250, 217, 160, 95, 38, 5];

class _Grate extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var x = 0; x < 48; x++) {
      final v = _period[x % 12];
      canvas.drawRect(
        Rect.fromLTWH(x.toDouble(), 0, 1, size.height),
        Paint()..color = Color.fromARGB(255, v, v, v),
      );
    }
  }

  @override
  bool shouldRepaint(_Grate old) => false;
}

Widget form(bool dark) => Stack(
  children: [
    Positioned.fill(
      child: ColoredBox(
        color: dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
      ),
    ),
    Positioned(
      left: 16,
      right: 16,
      top: 30,
      height: 52,
      child: ColoredBox(
        color: dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
      ),
    ),
    Positioned(
      left: 16,
      right: 16,
      top: 90,
      height: 120,
      child: ColoredBox(
        color: dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
      ),
    ),
    for (var i = 0; i < 3; i++)
      Positioned(
        left: 36,
        top: 100.0 + 40 * i,
        width: 140,
        height: 12,
        child: ColoredBox(
          color: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        ),
      ),
    Positioned(
      left: 36,
      top: 44,
      width: 100,
      height: 12,
      child: ColoredBox(
        color: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      ),
    ),
  ],
);

Widget columns(Color page) => ColoredBox(
  color: page,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(width: 48, child: ColoredBox(color: Color(0xFF000000))),
      const SizedBox(width: 48, child: ColoredBox(color: Color(0xFFFFFFFF))),
      SizedBox(width: 48, child: CustomPaint(painter: _Grate())),
      const SizedBox(width: 48, child: ColoredBox(color: Color(0xFF808080))),
      const SizedBox(width: 48, child: ColoredBox(color: Color(0xFF000000))),
      const SizedBox(width: 48, child: ColoredBox(color: Color(0xFFFFFFFF))),
      SizedBox(width: 48, child: CustomPaint(painter: _Grate())),
      const Expanded(child: ColoredBox(color: Color(0xFF000000))),
    ],
  ),
);

void main() {
  SceneBinding.instance;

  // A grouped Form scrolled under its bar, light and dark, and columns on white: what iOS shows in the band.
  for (final (name, under, dark, want) in [
    (
      'a light grouped list: whiter than its grey, all but white over its cards',
      form(false),
      0.0,
      const [(Offset(8, 20), 251.0, 4.0), (Offset(300, 60), 254.0, 2.0)],
    ),
    (
      'a dark grouped list: a little lighter than its black',
      form(true),
      1.0,
      const [(Offset(8, 20), 10.5, 2.0), (Offset(300, 60), 19.0, 2.0)],
    ),
    (
      'columns on white: a third of black and white through a veil of 232',
      columns(const Color(0xFFFFFFFF)),
      0.0,
      const [(Offset(216, 80), 160.0, 5.0), (Offset(264, 80), 239.0, 3.0)],
    ),
  ]) {
    testWidgets('the edge under a top bar over $name, as iOS', (t) async {
      await ready(t, size: const Size(390, 300));
      await t.pumpWidget(
        stage(
          Stack(
            children: [
              Positioned.fill(child: under),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 101,
                child: GlassScrollEdge(dark: dark),
              ),
            ],
          ),
        ),
      );
      final seen = await see(t);
      for (final (p, level, within) in want) {
        expect(seen.at(p), closeTo(level, within), reason: '$name at $p');
      }
    });
  }

  Future<Seen> edgeOver(
    WidgetTester t,
    Widget under, {
    required double dark,
    GlassScrollEdgeStyle style = GlassScrollEdgeStyle.hard,
    double height = 101,
  }) async {
    await ready(t, size: const Size(390, 300));
    await t.pumpWidget(
      stage(
        Stack(
          children: [
            Positioned.fill(child: under),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: height,
              child: GlassScrollEdge(dark: dark, style: style),
            ),
          ],
        ),
      ),
    );
    return see(t);
  }

  // What iOS 27.2 shows over red under its own (hard) edge: 130, 2, 2 by night, 255, 129, 129 by day; without the stronger colours it would
  // be 116, 8, 8 and 255, 141, 141.
  testWidgets('under a hard edge red stays as strong as on iOS', (t) async {
    const red = ColoredBox(color: Color(0xFFFF0000));
    final night = await edgeOver(t, red, dark: 1);
    expect(night.colour(const Offset(195, 30))[0], closeTo(137, 5));
    expect(night.colour(const Offset(195, 30))[1], closeTo(2, 3));
    final day = await edgeOver(t, red, dark: 0);
    expect(day.colour(const Offset(195, 30))[0], 255);
    expect(day.colour(const Offset(195, 30))[1], closeTo(134, 4));
  });

  // iOS 27.2's soft edge under a bar whose foot is at 101: the page's own colour at .50 by day and .60 by night, .17 and .20 of it at the
  // foot, and nothing 34 points past it.
  testWidgets(
    'a soft edge is the page\'s own colour, thinning out past the bar\'s foot',
    (t) async {
      Widget page(Color c) => ColoredBox(
        color: c,
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 120, child: ColoredBox(color: Color(0xFF000000))),
            SizedBox(width: 120, child: ColoredBox(color: Color(0xFFFFFFFF))),
          ],
        ),
      );
      const soft = GlassScrollEdgeStyle.soft,
          high = 101 + GlassScrollEdge.beyond;
      final day = await edgeOver(
        t,
        page(const Color(0xFFFFFFFF)),
        dark: 0,
        style: soft,
        height: high,
      );
      expect(day.at(const Offset(60, 20)), closeTo(127, 5));
      expect(day.at(const Offset(60, 101)), closeTo(43, 5));
      expect(day.at(const Offset(60, 133)), closeTo(1, 3));
      final night = await edgeOver(
        t,
        page(const Color(0xFF000000)),
        dark: 1,
        style: soft,
        height: high,
      );
      expect(night.at(const Offset(60, 20)), closeTo(0, 1));
      expect(night.at(const Offset(180, 20)), closeTo(103, 5));
      expect(night.at(const Offset(180, 101)), closeTo(204, 6));
      expect(night.at(const Offset(180, 133)), closeTo(254, 3));
    },
  );

  // Apple's on an iPhone, over two plain colours: how far one reaches into the other, 66 and 36 points over the bar's foot.
  testWidgets('a soft edge shows a little of all that lies around, too', (
    t,
  ) async {
    const black = Color(0xFF000000),
        white = Color(0xFFFFFFFF),
        red = Color(0xFFFF383C);
    Future<Seen> steps(Color first, double wide, Color second, double dark) =>
        edgeOver(
          t,
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: wide,
                child: ColoredBox(color: first),
              ),
              Expanded(child: ColoredBox(color: second)),
            ],
          ),
          dark: dark,
          style: GlassScrollEdgeStyle.soft,
          height: 101 + GlassScrollEdge.beyond,
        );
    final day = await steps(black, 195, white, 0);
    for (final (x, upper, lower) in const [
      (155.0, 131, 111),
      (165.0, 136, 116),
      (225.0, 243, 242),
      (235.0, 247, 247),
    ]) {
      expect(day.at(Offset(x, 35)), closeTo(upper, 3), reason: 'day, $x');
      expect(day.at(Offset(x, 65)), closeTo(lower, 3), reason: 'day, $x');
    }
    final night = await steps(black, 195, white, 1);
    for (final (x, upper, lower) in const [
      (165.0, 7, 7),
      (225.0, 98, 121),
      (235.0, 102, 125),
    ]) {
      expect(night.at(Offset(x, 35)), closeTo(upper, 4), reason: 'night, $x');
      expect(night.at(Offset(x, 65)), closeTo(lower, 4), reason: 'night, $x');
    }
    // At the screen's side it sees the page once more, the other way round: white so near to it counts twice.
    final side = await steps(white, 17.5, red, 0);
    for (final (x, upper, lower) in const [
      (4.0, 220, 220),
      (30.0, 166, 150),
      (60.0, 155, 139),
    ]) {
      expect(
        side.colour(Offset(x, 35))[1],
        closeTo(upper, 5),
        reason: 'side, $x',
      );
      expect(
        side.colour(Offset(x, 65))[1],
        closeTo(lower, 5),
        reason: 'side, $x',
      );
    }
  });

  // Apple's: 122 under a safe area of 68 on an iPhone, 86 under 32 on an iPad, where the buttons are at 32 to 76.
  for (final (name, size, top, foot) in const [
    ('an iPhone', Size(420, 912), 68.0, 122.0),
    ('an iPad', Size(834, 1210), 32.0, 86.0),
    ('an iPad without a status bar', Size(834, 1210), 0.0, 64.0),
  ]) {
    testWidgets('on $name the edge ends 10 points under the buttons', (
      t,
    ) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: top),
            ),
            child: GlassScope(
              child: Stack(
                children: [
                  ListView(
                    controller: scroll,
                    children: const [SizedBox(height: 3000)],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: const Text('Walks'),
                      controller: scroll,
                      trailing: [
                        GlassButtonGroup(
                          items: [
                            GlassBarItem(
                              icon: const SizedBox.square(dimension: 20),
                              semanticLabel: 'Add',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      scroll.jumpTo(200);
      await t.pumpAndSettle();
      final buttons = t.getRect(find.byType(GlassButtonGroup));
      expect(t.getRect(find.byType(GlassScrollEdge)).bottom, foot);
      expect(buttons.bottom, foot - 10);
      expect(buttons.height, 44);
    });
  }

  testWidgets('a bar with a soft edge lets it run 34 points past its foot', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<Size> band(GlassScrollEdgeStyle style) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(402, 874),
              padding: EdgeInsets.only(top: 62),
            ),
            child: GlassScope(
              child: Stack(
                children: [
                  ListView(
                    controller: scroll,
                    padding: const EdgeInsets.only(top: 116),
                    children: [
                      for (var i = 0; i < 40; i++) const SizedBox(height: 60),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: const Text('Walks'),
                      controller: scroll,
                      scrollEdgeStyle: style,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      scroll.jumpTo(40);
      await t.pump();
      final edge = find.byType(GlassScrollEdge);
      expect(t.widget<GlassScrollEdge>(edge).style, style);
      return t.getSize(edge);
    }

    final hard = await band(GlassScrollEdgeStyle.hard);
    expect(hard.height, 116);
    final soft = await band(GlassScrollEdgeStyle.soft);
    expect(soft.height, 116 + GlassScrollEdge.beyond);
  });
}
