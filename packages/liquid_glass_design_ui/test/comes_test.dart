import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass that comes where it stands, out of reach of other glass, comes as Apple's does (iOS 27.2 simulator, a 64 point circle that
// comes and goes 156 points from another, over a photograph): what lies behind it is blurred first and the
// glass lights up after it; what lies on it comes with the blur, blurred itself, and is sharp last. Going, what lies on it blurs first and
// fades with the blur, and the light goes before the blur. Measured here as Apple's was: how much of the page's fine stripes is gone, how
// far a flat page has taken the glass's tone, and how strong and how sharp a mark on it is.
class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final black = Paint()..color = const Color(0xFF000000);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, size.height), black);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

void main() {
  SceneBinding.instance;

  Widget page(
    bool on,
    GlassStyle style,
    Brightness brightness, {
    int? grey,
    bool mark = false,
  }) => MediaQuery(
    data: MediaQueryData(platformBrightness: brightness),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        style: style,
        child: ColoredBox(
          color: Color.fromARGB(255, grey ?? 0, grey ?? 0, grey ?? 0),
          child: CustomPaint(
            painter: grey == null ? _Stripes() : null,
            child: GlassGroup(
              child: Stack(
                children: [
                  const SizedBox.expand(),
                  Positioned(
                    left: 160,
                    top: 180,
                    child: Glass(
                      shown: on,
                      child: SizedBox.square(
                        dimension: 120,
                        child: mark
                            ? const Center(
                                child: ColoredBox(
                                  color: Color(0xFFFF0000),
                                  child: SizedBox.square(dimension: 20),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // It comes, then goes.
  Future<(List<Seen>, List<Seen>)> comesAndGoes(
    WidgetTester t,
    Widget Function(bool on) at,
  ) async {
    await t.pumpWidget(at(false));
    await film(t, 30);
    await t.pumpWidget(at(true));
    final coming = await film(t, 45);
    await t.pumpWidget(at(false));
    return (coming, await film(t, 40));
  }

  // Along a row inside the glass, off its rim and off the mark: how far the stripes are apart, and how bright it is.
  double apart(Seen s) {
    var d = 0.0;
    for (var x = 196; x < 212; x++) {
      d += (s.at(Offset(x + .5, 210.5)) - s.at(Offset(x + 3.5, 210.5))).abs();
    }
    return d / 16;
  }

  double bright(Seen s) {
    var m = 0.0;
    for (var x = 196; x < 212; x++) {
      m += s.at(Offset(x + .5, 210.5));
    }
    return m / 16;
  }

  double red(Seen s) {
    final c = s.colour(const Offset(220.5, 240.5));
    return c[0] - (c[1] + c[2]) / 2;
  }

  for (final (name, style) in [
    ('Default', GlassStyle.standard),
    ('Soap bubble', GlassStyle.soapBubble),
    ('Ice', GlassStyle.ice),
  ]) {
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark;
      testWidgets(
        'glass that comes where it stands blurs the page first and lights up after it, with what lies on it coming blurred and '
        'sharp last, and goes the other way round, in $name, ${dark ? 'dark' : 'light'}',
        (t) async {
          await ready(t);
          // A page that the glass's tone moves far: near black under light glass, near white under dark.
          final grey = dark ? 224 : 32;
          final (stripes, stripesGoing) = await comesAndGoes(
            t,
            (on) => page(on, style, brightness),
          );
          final (flat, flatGoing) = await comesAndGoes(
            t,
            (on) => page(on, style, brightness, grey: grey),
          );
          final (marked, markedGoing) = await comesAndGoes(
            t,
            (on) => page(on, style, brightness, grey: grey, mark: true),
          );
          final sharp = apart(stripes.first) > 200
              ? apart(stripes.first)
              : 255.0;
          final blurred = apart(stripes.last), toned = bright(flat.last);
          expect(
            sharp - blurred,
            greaterThan(200),
            reason: 'it blurs the page',
          );
          expect((toned - grey).abs(), greaterThan(60), reason: 'it tones it');
          final markThere = red(marked.last) - red(flat.last);
          double frost(Seen s) => (sharp - apart(s)) / (sharp - blurred);
          double light(Seen s) => (bright(s) - grey) / (toned - grey);
          double onIt(Seen m, Seen f) => (red(m) - red(f)) / markThere;

          // How sharp the mark's edge is, against the same film without it: 1 at rest, less where it is blurred or faint.
          double edge(Seen m, Seen f) {
            double at(Seen s, double x) {
              final c = s.colour(Offset(x, 240.5));
              return c[0] - (c[1] + c[2]) / 2;
            }

            return (at(m, 228.5) - at(f, 228.5)) -
                (at(m, 231.5) - at(f, 231.5));
          }

          final edgeThere = edge(marked.last, flat.last);
          // How sharp it is for how strong it is: 1 sharp, less blurred.
          double crisp(Seen m, Seen f) =>
              edge(m, f) / edgeThere / onIt(m, f).clamp(.01, 1);

          final half = stripes.indexWhere((s) => frost(s) >= .5);
          expect(half, greaterThan(0));
          // ignore: avoid_print
          print(
            'VAL $name $brightness in light ${light(flat[half]).toStringAsFixed(2)} frost ${frost(stripes[half]).toStringAsFixed(2)} on ${onIt(marked[half], flat[half]).toStringAsFixed(2)} sharp ${crisp(marked[half], flat[half]).toStringAsFixed(2)}',
          );
          expect(
            light(flat[half]),
            lessThan(.6 * frost(stripes[half])),
            reason: 'coming, its light follows its frost',
          );
          expect(
            onIt(marked[half], flat[half]),
            greaterThan(.3),
            reason: 'coming, what lies on it comes with its frost',
          );
          expect(
            crisp(marked[half], flat[half]),
            lessThan(.6),
            reason: 'coming, what lies on it is blurred at first',
          );
          expect(onIt(marked.last, flat.last), closeTo(1, .02));
          expect(crisp(marked.last, flat.last), closeTo(1, .02));

          final halfGone = stripesGoing.indexWhere((s) => frost(s) <= .6);
          expect(halfGone, greaterThan(0));
          // ignore: avoid_print
          print(
            'VAL $name $brightness out light ${light(flatGoing[halfGone]).toStringAsFixed(2)} frost ${frost(stripesGoing[halfGone]).toStringAsFixed(2)} on ${onIt(markedGoing[halfGone], flatGoing[halfGone]).toStringAsFixed(2)} sharp ${crisp(markedGoing[halfGone], flatGoing[halfGone]).toStringAsFixed(2)}',
          );
          expect(
            light(flatGoing[halfGone]),
            lessThan(.6 * frost(stripesGoing[halfGone])),
            reason: 'going, its light goes before its frost',
          );
          expect(
            onIt(markedGoing[halfGone], flatGoing[halfGone]),
            greaterThan(.3),
            reason: 'going, what lies on it fades with its frost',
          );
          expect(
            crisp(markedGoing[halfGone], flatGoing[halfGone]),
            lessThan(.6),
            reason: 'going, what lies on it blurs first',
          );
          expect(frost(stripesGoing.last), lessThan(.02));
        },
      );
    }
  }
}
