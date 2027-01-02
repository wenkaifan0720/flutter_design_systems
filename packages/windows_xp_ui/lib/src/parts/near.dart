import 'dart:math' as math;
import 'dart:ui';

// The colours of a surface belong to the default colours of the theme. With
// another colour each keeps its distance from it: a button stays lighter above
// and darker below.

/// [part], which belongs to the colour [own], for a theme that has [color]
/// instead.
Color winXpNear(Color color, int own, int part) {
  double of(int color, int shift) => ((color >> shift) & 255) / 255;
  double least(double r, double g, double b) => math.min(r, math.min(g, b));
  double most(double r, double g, double b) => math.max(r, math.max(g, b));
  final r = of(own, 16), g = of(own, 8), b = of(own, 0);
  var dr = of(part, 16) - r, dg = of(part, 8) - g, db = of(part, 0) - b;
  final isPale = least(r, g, b) > .56;
  final share = most(color.r, color.g, color.b) / math.max(most(r, g, b), .01);
  if (share < .75 && isPale) {
    // A dark surface for a pale one: its tones are greys, and it has less room
    // below it than above.
    final grey = (dr + dg + db) / 3;
    dr = dg = db = grey < 0 ? grey * .6 : grey;
  } else if (share < .75) {
    dr *= share;
    dg *= share;
    db *= share;
  } else if (!isPale &&
      most(r, g, b) < .8 &&
      least(color.r, color.g, color.b) > .56) {
    // A light ink for a dark one: a weaker tone is the darker one now.
    dr = dg = db = -(dr + dg + db) / 6;
  }
  return Color.from(
    alpha: color.a,
    red: (color.r + dr).clamp(0.0, 1.0),
    green: (color.g + dg).clamp(0.0, 1.0),
    blue: (color.b + db).clamp(0.0, 1.0),
  );
}

/// [winXpNear] for each of [parts].
List<Color> winXpNearAll(Color color, int own, List<int> parts) => [
  for (final part in parts) winXpNear(color, own, part),
];

/// [winXpNear] for each of [parts], by its row or its column.
Map<int, Color> winXpNearRows(Color color, int own, Map<int, int> parts) =>
    parts.map((row, part) => MapEntry(row, winXpNear(color, own, part)));
