import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass over a strongly coloured page has the colours that Apple's has there, measured on an iPhone with iOS 27.2 at three pixels a point.
void main() {
  SceneBinding.instance;

  Future<Seen> over(
    WidgetTester t, {
    Color? page,
    double stripes = 0,
    List<int> colours = _Stripes.strong,
    required Size glass,
    required Brightness brightness,
    double? corner,
    GlassKind kind = GlassKind.regular,
  }) async {
    await ready(t);
    t.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1320, 1440);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: Stack(
            children: [
              Positioned.fill(
                child: page != null
                    ? ColoredBox(color: page)
                    : CustomPaint(painter: _Stripes(stripes, colours)),
              ),
              Positioned(
                left: 30,
                top: 100,
                width: glass.width,
                height: glass.height,
                child: Glass(
                  brightness: brightness,
                  kind: kind,
                  shape: corner == null
                      ? const GlassShape.capsule()
                      : GlassShape.rounded(corner),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return see(t);
  }

  void alike(List<int> ours, List<int> apple, int by, String where) {
    for (var c = 0; c < 3; c++) {
      expect(
        ours[c],
        closeTo(apple[c], by),
        reason: '$where: $ours, Apple $apple',
      );
    }
  }

  for (final (brightness, apple) in const [
    (
      Brightness.light,
      [
        (114, 176, 255),
        (255, 205, 105),
        (113, 235, 143),
        (255, 120, 213),
        (255, 245, 100),
      ],
    ),
    (
      Brightness.dark,
      [
        (15, 88, 255),
        (202, 111, 0),
        (6, 153, 53),
        (255, 25, 129),
        (156, 134, 0),
      ],
    ),
  ]) {
    testWidgets('large ${brightness.name} glass over broad stripes', (t) async {
      final seen = await over(
        t,
        stripes: 80,
        glass: const Size(380, 280),
        brightness: brightness,
        corner: 40,
      );
      for (final (i, x) in const [45.0, 120.0, 200.0, 280.0, 360.0].indexed) {
        final (r, g, b) = apple[i];
        alike(seen.colour(Offset(x, 240) * 3), [r, g, b], 6, 'stripe $i');
      }
    });
  }

  testWidgets(
    'the rim takes the colour beside it, and the dark line keeps the page\'s',
    (t) async {
      final seen = await over(
        t,
        stripes: 40,
        glass: const Size(96, 96),
        brightness: Brightness.dark,
      );
      List<int> at(int x) => seen.colour(Offset(x.toDouble(), 148 * 3));
      alike(at(126 * 3 - 1), const [206, 46, 121], 8, 'right, inside');
      alike(at(126 * 3), const [169, 0, 44], 12, 'right, the line');
      alike(at(30 * 3), const [47, 96, 200], 8, 'left, inside');
      alike(at(30 * 3 - 1), const [0, 19, 169], 18, 'left, the line');
      // Where the glass inside is of quite another colour, the line still isn't black.
      expect(at(126 * 3).first, greaterThan(150));
    },
  );

  testWidgets('the dark line takes its tone from a little around it', (
    t,
  ) async {
    final seen = await over(
      t,
      stripes: 10,
      colours: const [0xFF000000, 0xFFFFFFFF],
      glass: const Size(200, 50),
      kind: GlassKind.clear,
      brightness: Brightness.light,
    );
    // White begins right outside on one side and black on the other.
    alike(
      seen.colour(const Offset(690, 375)),
      const [105, 105, 105],
      10,
      'right',
    );
    alike(seen.colour(const Offset(89, 375)), const [16, 16, 16], 15, 'left');
  });

  for (final (brightness, apple) in const [
    (Brightness.light, [102, 114, 129, 142]),
    (Brightness.dark, [55, 85, 118, 149]),
  ]) {
    testWidgets(
      'the dark line around ${brightness.name} glass fades from the sides to the top',
      (t) async {
        final seen = await over(
          t,
          page: const Color(0xFFC0C0C0),
          glass: const Size(96, 96),
          brightness: brightness,
        );
        for (final (i, at) in const [
          (288.5, 144.5),
          (269.5, 216.5),
          (246.5, 246.5),
          (216.5, 269.5),
        ].indexed) {
          final (x, y) = at;
          alike(
            seen.colour(Offset(90 + x, 300 + y)),
            [apple[i], apple[i], apple[i]],
            5,
            '${30 * i} degrees or so',
          );
        }
      },
    );
  }
}

class _Stripes extends CustomPainter {
  _Stripes(this.width, this.colours);

  final double width;
  final List<int> colours;

  static const strong = [
    0xFF0048FF,
    0xFFFF8C00,
    0xFF00AA3C,
    0xFFFF0078,
    0xFFFFDC00,
    0xFF00BEE6,
    0xFFDC1414,
    0xFF7828DC,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i * width < size.width; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * width, 0, width, size.height),
        Paint()..color = Color(colours[i % colours.length]),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) =>
      old.width != width || old.colours != colours;
}
