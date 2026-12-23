import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('until its blurs are compiled it is a veil alone', (
    tester,
  ) async {
    addTearDown(() => GlassScrollEdge.plain.value = false);
    for (final dark in [0.0, 1.0]) {
      GlassScrollEdge.plain.value = true;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScrollEdge(dark: dark, shown: .5),
        ),
      );
      final page = dark == 0
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF0E0E0E);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(
        tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        page.withValues(alpha: .45),
      );
      GlassScrollEdge.plain.value = false;
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNWidgets(3));
      expect(find.byType(ColoredBox), findsNothing);
    }
  });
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
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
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
}
