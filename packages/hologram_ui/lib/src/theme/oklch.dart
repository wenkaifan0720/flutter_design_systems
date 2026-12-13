import 'dart:math' as math;
import 'dart:ui' show Color;

/// The sRGB colour nearest OKLCH ([lightness] 0 to 1, [chroma], [hue] in
/// degrees), the chroma reduced until it fits sRGB.
///
/// Hologram's palettes are written in OKLCH so a hue keeps its lightness from
/// palette to palette: a cyan, a violet and a rose at one lightness read as
/// equally bright light.
///
/// {@category Theme}
Color hologramOklch(double lightness, double chroma, double hue) {
  final hr = hue * math.pi / 180;
  for (var c = chroma; c >= 0; c -= 0.003) {
    final lin = _labToLinear(lightness, c * math.cos(hr), c * math.sin(hr));
    if (lin.every((v) => v >= -0.0005 && v <= 1.0005)) return _encode(lin);
  }
  return _encode(_labToLinear(lightness, 0, 0));
}

List<double> _labToLinear(double l0, double a, double b) {
  final l1 = l0 + 0.3963377774 * a + 0.2158037573 * b;
  final m1 = l0 - 0.1055613458 * a - 0.0638541728 * b;
  final s1 = l0 - 0.0894841775 * a - 1.2914855480 * b;
  final l = l1 * l1 * l1, m = m1 * m1 * m1, s = s1 * s1 * s1;
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  ];
}

double _gamma(double x) =>
    x <= 0.0031308 ? 12.92 * x : 1.055 * math.pow(x, 1 / 2.4) - 0.055;

Color _encode(List<double> lin) {
  double ch(double v) => _gamma(v.clamp(0.0, 1.0));
  return Color.from(
    alpha: 1,
    red: ch(lin[0]),
    green: ch(lin[1]),
    blue: ch(lin[2]),
  );
}

/// The night light's lightness for [hue] at [chroma]: 0.84, stepped down to
/// as low as 0.76 while sRGB cannot hold most of the chroma there.
double hologramNightLightness(double hue, double chroma) {
  final hr = hue * math.pi / 180;
  bool fits(double l, double c) => _labToLinear(
    l,
    c * math.cos(hr),
    c * math.sin(hr),
  ).every((v) => v >= -0.0005 && v <= 1.0005);
  for (var l = 0.84; l > 0.7601; l -= 0.01) {
    if (fits(l, chroma * 0.85)) return l;
  }
  return 0.76;
}
