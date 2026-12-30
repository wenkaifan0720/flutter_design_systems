import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/stops.dart';

Color _at(List<Color> colors, List<double> stops, double t) {
  if (t <= stops.first) return colors.first;
  for (var i = 1; i < stops.length; i++) {
    if (t <= stops[i]) {
      final width = stops[i] - stops[i - 1];
      return width == 0
          ? colors[i]
          : Color.lerp(colors[i - 1], colors[i], (t - stops[i - 1]) / width)!;
    }
  }
  return colors.last;
}

void main() {
  const some = {
    'two': (<Color>[Color(0xFF102040), Color(0x00E0D0B0)], <double>[0, 1]),
    'three': (
      <Color>[Color(0xFFE02020), Color(0x8020E020), Color(0xFF2020E0)],
      <double>[0, .35, 1],
    ),
    'that begin and end within': (
      <Color>[Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
      <double>[.1, .5, .8],
    ),
  };
  for (final MapEntry(key: name, value: (colors, stops)) in some.entries) {
    test('stops: $name become thirteen, and the picture stays', () {
      final more = moreStops(colors, stops);
      expect(more.colors, hasLength(gradientStops));
      expect(more.stops, hasLength(gradientStops));
      expect([...more.stops]..sort(), more.stops);
      for (var i = 0; i <= 200; i++) {
        final a = _at(colors, stops, i / 200),
            b = _at(more.colors, more.stops, i / 200);
        for (final (x, y) in [(a.a, b.a), (a.r, b.r), (a.g, b.g), (a.b, b.b)]) {
          expect(y, moreOrLessEquals(x, epsilon: 1e-6), reason: '${i / 200}');
        }
      }
    });
  }

  test('stops: none given are even; thirteen and more stay', () {
    final even = moreStops(const [Color(0xFF000000), Color(0xFFFFFFFF)]);
    expect((even.stops.first, even.stops.last), (0, 1));
    final many = [for (var i = 0; i < 17; i++) Color(0xFF000000 + i)];
    expect(moreStops(many).colors, many);
  });

  test('stops: only a browser has more', () {
    const two = [Color(0xFF000000), Color(0xFFFFFFFF)];
    final (:colors, :stops) = spreadStops(two);
    expect((colors, stops), (two, null));
    // Three have to be told where they are: dart:ui asks for it.
    expect(spreadStops([...two, two.first]).stops, [0, .5, 1]);
  });
}
