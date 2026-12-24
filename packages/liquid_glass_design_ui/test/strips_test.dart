import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';

import 'scene.dart';

// All glass of one frame that sees the same page takes it from one picture, in strips one under another, and a wide blur from smaller ones.
void main() {
  SceneBinding.instance;

  Widget under(CustomPainter page, Widget glass, {double height = 60}) => stage(
    Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: page)),
        Positioned(left: 20, top: 60, width: 400, height: height, child: glass),
      ],
    ),
  );

  testWidgets('glass of any height shows what lies under it where it lies', (
    t,
  ) async {
    await ready(t);
    for (final kind in GlassKind.values) {
      for (final height in const [36.0, 60.0, 90.0, 160.0, 300.0]) {
        await t.pumpWidget(
          under(
            const _Halves(),
            Glass(
              kind: kind,
              shape: const GlassShape.rounded(18),
              child: const SizedBox.expand(),
            ),
            height: height,
          ),
        );
        final seen = await see(t);
        double at(double x) => seen.at(Offset(x, 60 + height / 2));
        final dark = at(150), light = at(290), middle = (at(219) + at(220)) / 2;
        expect(light - dark, greaterThan(15), reason: '$kind, $height');
        expect(
          (middle - dark) / (light - dark),
          closeTo(.57, .04),
          reason: '$kind, $height: half way where black meets white',
        );
      }
    }
  });

  // At three pixels a point, where a large glass sees the page with fewer.
  testWidgets('a fine pattern under large regular glass shows as its mean', (
    t,
  ) async {
    await ready(t, size: const Size(1320, 1440));
    t.view.devicePixelRatio = 3;
    for (final height in const [160.0, 300.0]) {
      for (final wide in const [1 / 3, 1.0, 5 / 3, 2.0]) {
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(440, 480),
              devicePixelRatio: 3,
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: GlassScope(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _Stripes(wide)),
                    ),
                    Positioned(
                      left: 20,
                      top: 60,
                      width: 400,
                      height: height,
                      child: const Glass(
                        shape: GlassShape.rounded(18),
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final seen = await see(t),
            row = [
              for (var x = 210.0; x < 1110; x++)
                seen.at(Offset(x, (60 + height / 2) * 3)),
            ];
        expect(
          row.reduce(math.max) - row.reduce(math.min),
          lessThan(3),
          reason: 'stripes of $wide under $height',
        );
      }
    }
  });

  // Its blurs read beyond the edge. The same page is shown in a larger window as well, where it does go on.
  testWidgets('near the edge of a window glass sees the colour there go on', (
    t,
  ) async {
    await ready(t);
    // In pixels, and how many of them there are to a point: some phones' widths, and heights that are no whole number of points.
    for (final (pixels, dpr) in const [
      (Size(1206, 1505), 3.0),
      (Size(1179, 1492), 3.0),
      (Size(1320, 1440), 3.0),
      (Size(1080, 1399), 2.625),
      (Size(1081, 1363), 2.0),
    ]) {
      final window = pixels / dpr;
      t.view.devicePixelRatio = dpr;
      for (final height in const [62.0, 280.0]) {
        final glass = Rect.fromLTRB(
          30,
          window.height - 21 - height,
          window.width - 21,
          window.height - 21,
        );
        final seen = <Seen>[];
        for (final beyond in const [0.0, 400.0]) {
          final size = Size(window.width + beyond, window.height + beyond);
          t.view.physicalSize = size * dpr;
          await t.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: GlassScope(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _Edges(window)),
                    ),
                    Positioned.fromRect(
                      rect: glass,
                      child: const Glass(
                        shape: GlassShape.rounded(30),
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          seen.add(await see(t));
        }
        final off = <String, int>{};
        for (final (name, place) in [
          ('side', glass.centerRight + const Offset(-30, 0)),
          ('foot', glass.bottomCenter + const Offset(0, -20)),
          ('corner', glass.bottomRight + const Offset(-30, -20)),
          ('middle', glass.center),
        ]) {
          final [a, b] = [for (final s in seen) s.colour(place * dpr)];
          off[name] = [for (var i = 0; i < 3; i++) (a[i] - b[i]).abs()]
              .reduce(math.max);
        }
        expect(
          off.values,
          everyElement(lessThan(2)),
          reason: '$height on $window: $off',
        );
      }
    }
  });

  final colour = ValueNotifier(const Color(0xFF335577));

  Widget changing(List<Widget> over) => stage(
    Overlay.wrap(
      child: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: colour,
              builder: (context, c, _) => ColoredBox(color: c),
            ),
          ),
          ...over,
        ],
      ),
    ),
  );

  Future<int> captures(WidgetTester t) async {
    final before = PageLayer.captures;
    colour.value = Color(colour.value.toARGB32() ^ 0x0F0F0F);
    await t.pump(const Duration(milliseconds: 16));
    return PageLayer.captures - before;
  }

  testWidgets(
    'a bar with a title between its buttons and an edge under it takes one picture, and one more for glass past other words',
    (t) async {
      await ready(t);
      GlassButton button(String name) =>
          GlassButton(onPressed: () {}, child: Text(name));
      final bar = Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: GlassNavigationBar(
          leading: [button('Back')],
          title: const Text('Places'),
          trailing: [button('Edit'), button('Add')],
        ),
      );
      await t.pumpWidget(changing([bar]));
      await t.pumpAndSettle();
      expect(await captures(t), 1);
      await t.pumpWidget(
        changing([
          bar,
          const Positioned(left: 20, top: 200, child: Text('Heading')),
          Positioned(left: 20, top: 240, child: button('Other')),
        ]),
      );
      await t.pumpAndSettle();
      expect(await captures(t), 2);
    },
  );

  testWidgets('glass on glass takes a picture of its own, however many', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      changing([
        const Positioned(
          left: 20,
          top: 60,
          width: 400,
          height: 200,
          child: Glass(child: SizedBox.expand()),
        ),
        for (final left in const [40.0, 160.0, 280.0])
          Positioned(
            left: left,
            top: 120,
            width: 100,
            height: 44,
            child: const Glass(child: SizedBox.expand()),
          ),
      ]),
    );
    await t.pumpAndSettle();
    expect(await captures(t), 2);
  });

  Widget edged(double shown, {Widget? view}) => changing([
    Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: 101,
      child: GlassScrollEdge(dark: 0, shown: shown),
    ),
    ?view,
    const Positioned(
      left: 20,
      top: 40,
      width: 120,
      height: 44,
      child: Glass(child: SizedBox.expand()),
    ),
  ]);

  testWidgets('glass on a soft edge follows its veil, and rests with it', (
    t,
  ) async {
    await ready(t);
    colour.value = const Color(0xFF101010);
    await t.pumpWidget(edged(0));
    await t.pumpAndSettle();
    final bare = (await see(t)).at(const Offset(80, 62));
    await t.pumpWidget(edged(1));
    final veiled = (await see(t)).at(const Offset(80, 62));
    expect(veiled, greaterThan(bare + 40));
    final before = PageLayer.captures;
    await t.pump(const Duration(milliseconds: 16));
    expect(PageLayer.captures, before);
  });

  testWidgets('an edge over a view of the system is no picture of the page', (
    t,
  ) async {
    await ready(t);
    bool blurs() => t.layers.any((l) => '${l.runtimeType}' == '_EdgeLayer');
    await t.pumpWidget(
      changing([
        const Positioned(
          left: 0,
          top: 0,
          width: 440,
          height: 300,
          child: _SystemView(),
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 101,
          child: GlassScrollEdge(dark: 0),
        ),
      ]),
    );
    expect(blurs(), isTrue);
    expect(await captures(t), 0);
  });
}

class _Halves extends CustomPainter {
  const _Halves();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawColor(const Color(0xFF000000), BlendMode.src)
    ..drawRect(
      Rect.fromLTRB(220, 0, size.width, size.height),
      Paint()..color = const Color(0xFFFFFFFF),
    );

  @override
  bool shouldRepaint(_Halves old) => false;
}

class _Stripes extends CustomPainter {
  const _Stripes(this.wide);

  final double wide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    final paint = Paint()..color = const Color(0xFF000000);
    for (var x = 0.0; x < size.width; x += 2 * wide) {
      canvas.drawRect(Rect.fromLTWH(x, 0, wide, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.wide != wide;
}

class _SystemView extends LeafRenderObjectWidget {
  const _SystemView();

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSystemView();
}

class _RenderSystemView extends RenderBox {
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.addLayer(PlatformViewLayer(rect: offset & size, viewId: 1));
}

class _Edges extends CustomPainter {
  const _Edges(this.window);

  final Size window;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFC020))
    ..drawRect(
      Rect.fromLTRB(0, 0, window.width - 30, window.height - 30),
      Paint()..color = const Color(0xFF1040A0),
    );

  @override
  bool shouldRepaint(_Edges old) => old.window != window;
}
