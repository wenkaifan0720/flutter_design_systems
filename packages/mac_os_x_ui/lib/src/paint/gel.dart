import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What becomes of the colours of a gel, or of rows, on a dark page.
enum MacOsXTone {
  /// It stands on the page: dark grey, or a deep blue.
  raised,

  /// A bar that fills up: a blue that shines.
  shining,

  /// Blue behind words: deep enough for white ones.
  quiet,

  /// It lies in the page: nearly black.
  sunk,

  /// The title bar of a window: a little lighter than the page.
  bar,

  /// It has a colour of its own, which stays.
  lamp;

  /// [colors] on a dark page; [isBlue] says whether they belong to a blue gel.
  List<int> _dark(List<int> colors, {required bool isBlue}) => [
    for (final color in colors) _darkOf(color, isBlue: isBlue),
  ];

  int _darkOf(int color, {required bool isBlue}) {
    final red = color >> 16 & 255, green = color >> 8 & 255, blue = color & 255;
    final light = (red + green + blue) / 3;
    double deep(int part, double most, double least) =>
        (math.pow(part / 255, 1.9) * most + least) *
        switch (this) {
          shining => 1.25,
          quiet => .78,
          _ => 1,
        };
    final (r, g, b) = switch (this) {
      sunk => _same(8 + (light - 150) * .42),
      bar => (
        28 + (light - 200) * .62,
        28 + (light - 200) * .62,
        31 + (light - 200) * .62,
      ),
      lamp => (red * .86, green * .86, blue * .86),
      _ when isBlue => (
        deep(red, 150, 6),
        deep(green, 168, 10),
        deep(blue, 214, 22),
      ),
      // The white stripes of a barber's pole.
      shining => (light * .66, light * .78, light * .96),
      _ => _tinted(14 + 100 * math.pow(light / 255, 1.5).toDouble()),
    };
    int part(double value) => value.round().clamp(0, 255);
    return color & 0xFF000000 | part(r) << 16 | part(g) << 8 | part(b);
  }

  static (double, double, double) _same(double value) => (value, value, value);
  static (double, double, double) _tinted(double value) =>
      (value, value * 1.01, value * 1.05);

  static bool _isBlue(int color) => (color & 255) - (color >> 16 & 255) > 24;
}

/// A rounded body of coloured gel: lit from above, darker towards its sides, with
/// a line round it and a shadow below.
///
/// Lengths are in logical pixels at [height]. In another height all of them grow
/// or shrink with it.
@immutable
class MacOsXGel {
  /// A gel with these colours and this shape.
  const MacOsXGel({
    required this.height,
    required this.radius,
    required this.insets,
    required this.shade,
    required this.glow,
    required this.line,
    required this.shadow,
    required this.rows,
    required this.shadeColors,
    required this.glowColors,
    required this.lineColors,
    this.ripple,
    this.tone = MacOsXTone.raised,
  });

  /// The height that it is drawn for.
  final int height;

  /// The radius of its corners; half its height at most.
  final double radius;

  /// How far the body lies inside its box: left, top, right, bottom.
  final (double, double, double, double) insets;

  /// The dark sides of the upper part: how far from the edge they end, how
  /// softly, how much they follow the round end, and down to which part of the
  /// height they reach.
  final ({double from, double soft, double follow, double until}) shade;

  /// How far the edge of the lower part shines into it.
  final double glow;

  /// The line round it.
  final ({double width, double soft}) line;

  /// Its shadow.
  final ({double alpha, double down, double soft}) shadow;

  /// The colour of each row, from the top.
  final List<int> rows;

  /// The colours of the dark sides, from the top down.
  final List<int> shadeColors;

  /// The colours of the lower edge's shine, from the top down.
  final List<int> glowColors;

  /// The colours of the line, from the top down.
  final List<int> lineColors;

  /// The soft waves of light along it; null for none.
  final MacOsXRipple? ripple;

  /// What becomes of its colours on a dark page.
  final MacOsXTone tone;

  MacOsXGel _with(
    List<int> Function(List<int> colors) change, {
    MacOsXRipple? ripple,
  }) => MacOsXGel(
    height: height,
    radius: radius,
    insets: insets,
    shade: shade,
    glow: glow,
    line: line,
    shadow: shadow,
    rows: change(rows),
    shadeColors: change(shadeColors),
    glowColors: change(glowColors),
    lineColors: change(lineColors),
    ripple: ripple,
    tone: tone,
  );

  static final Expando<MacOsXGel> _unlit = Expando();

  /// The same gel without colour, as in a window behind another one.
  MacOsXGel get unlit => _unlit[this] ??= _with(_greys);

  static final Expando<MacOsXGel> _dark = Expando();

  /// The same gel on a dark page.
  MacOsXGel get dark {
    final isBlue = MacOsXTone._isBlue(rows[rows.length ~/ 2]);
    return _dark[this] ??= _with(
      (colors) => tone._dark(colors, isBlue: isBlue),
      ripple: ripple,
    );
  }

  static final Expando<MacOsXGel> _held = Expando();

  /// The same gel, darker, as while the pointer holds it.
  MacOsXGel get held => _held[this] ??= _with(_darker);

  static List<int> _darker(List<int> colors) {
    int less(int part) => (part & 255) < 56 ? 0 : (part & 255) - 56;
    return [
      for (final color in colors)
        0xFF000000 |
            less(color >> 16) << 16 |
            less(color >> 8) << 8 |
            less(color),
    ];
  }

  static List<int> _greys(List<int> colors) => [
    for (final color in colors) grey(color),
  ];

  /// [color] as a gel has it on a dark page.
  static int darkOf(int color) =>
      MacOsXTone.raised._darkOf(color, isBlue: MacOsXTone._isBlue(color));

  /// [color] as it is without its light: as light as its green and blue are.
  static int grey(int color) {
    final red = color >> 16 & 255, green = color >> 8 & 255, blue = color & 255;
    if (red == green && green == blue) return color;
    final light = .04 * red + .42 * green + .56 * blue - 9;
    return 0xFF000000 | light.round().clamp(0, 255) * 0x010101;
  }
}

/// Soft waves of light along something blue, one after the other.
@immutable
class MacOsXRipple {
  /// Waves [every] so many logical pixels, the first lightest at [peak].
  const MacOsXRipple({
    required this.every,
    required this.peak,
    required this.top,
    required this.bottom,
  });

  /// The length of a wave.
  final double every;

  /// Where the first wave is lightest, from the start.
  final double peak;

  /// How much lighter it is there at the top, and at the bottom, of 255.
  final double top, bottom;

  // What it adds at [x] and at the part [t] of the height, for red, green and
  // blue: blue is almost as light as it can be.
  void _add(double x, double t, double weight, Float64List out) {
    final light =
        weight *
        (top + (bottom - top) * t) *
        math.cos(2 * math.pi * (x - peak) / every);
    out[0] += light;
    out[1] += light * .65;
    out[2] += light * .2;
  }
}

/// Rows of colour from top to bottom, smooth between each other.
///
/// With a [ripple] light runs along them, and with [other] they turn into these
/// colours and back again and again, as the stripes of a barber's pole.
@immutable
class MacOsXRows {
  /// Rows in [colors].
  const MacOsXRows(
    this.colors, {
    this.ripple,
    this.other,
    this.slant = 0,
    this.tone = MacOsXTone.raised,
  });

  /// The colours from the top down.
  final List<int> colors;

  /// The waves along them.
  final MacOsXRipple? ripple;

  /// The colours of every second stripe, as many as [colors]; null for no
  /// stripes. They are as far apart as the waves of [ripple], which aren't drawn
  /// then, and the first is in the middle at their peak.
  final List<int>? other;

  /// How much further on a stripe is in each row than in the one above.
  final double slant;

  /// What becomes of its colours on a dark page.
  final MacOsXTone tone;

  static final Expando<MacOsXRows> _unlit = Expando();

  /// The same rows without colour, as in a window behind another one.
  MacOsXRows get unlit => _unlit[this] ??= MacOsXRows(
    MacOsXGel._greys(colors),
    // Stripes are as far apart as the waves.
    ripple: other == null ? null : ripple,
    other: other == null ? null : MacOsXGel._greys(other!),
    slant: slant,
    tone: tone,
  );

  static final Expando<MacOsXRows> _dark = Expando();

  /// The same rows on a dark page.
  MacOsXRows get dark {
    List<int> dark(List<int> colors) => tone._dark(
      colors,
      isBlue: MacOsXTone._isBlue(colors[colors.length ~/ 2]),
    );
    return _dark[this] ??= MacOsXRows(
      dark(colors),
      ripple: ripple,
      other: other == null ? null : dark(other!),
      slant: slant,
      tone: tone,
    );
  }

  /// How long it is until it begins again; 0 for the same all along.
  double get every => ripple?.every ?? 0;

  void _add(double x, int row, Float64List out) {
    final color = colors[row], other = this.other, ripple = this.ripple;
    var mix = 0.0;
    if (other != null && ripple != null) {
      final turn = (x - ripple.peak - slant * row) / ripple.every;
      mix = (.5 + .62 * math.cos(2 * math.pi * turn)).clamp(0, 1);
    }
    for (var i = 0, shift = 16; i < 3; i++, shift -= 8) {
      final a = (color >> shift) & 255;
      out[i] = a + (((other?[row] ?? color) >> shift & 255) - a) * mix;
    }
    out[3] = 1;
    if (other == null) {
      ripple?._add(x, (row + .5) / colors.length, 1, out);
    }
  }
}

/// What a gel is drawn with.
///
/// It is [mix] of the way from [gel] to [other]. Only what lies between [from]
/// and [to] is drawn, and with [cut] the body goes on below its lower edge, as
/// that of a tab.
@immutable
class MacOsXGelLook {
  /// Draws [gel].
  const MacOsXGelLook(
    this.gel, {
    this.other,
    this.mix = 0,
    this.opacity = 1,
    this.scale,
    this.from = 0,
    this.to = double.infinity,
    this.cut = false,
  });

  /// The gel.
  final MacOsXGel gel;

  /// Another one of the same shape, which it turns into.
  final MacOsXGel? other;

  /// How far it has turned into [other], from 0 to 1.
  final double mix;

  /// 1 is solid.
  final double opacity;

  /// How much larger than in the numbers of [gel] its line, its corners and its
  /// shadow are; null for as much as it is higher.
  final double? scale;

  /// Where it begins to be drawn, from the left, in logical pixels.
  final double from;

  /// Where it ends.
  final double to;

  /// Whether the body goes on below.
  final bool cut;

  /// The same without colour, as in a window behind another one.
  MacOsXGelLook get unlit => _with((gel) => gel.unlit);

  /// The same on a dark page.
  MacOsXGelLook get dark => _with((gel) => gel.dark);

  MacOsXGelLook _with(MacOsXGel Function(MacOsXGel gel) change) =>
      MacOsXGelLook(
        change(gel),
        other: other == null ? null : change(other!),
        mix: mix,
        opacity: opacity,
        scale: scale,
        from: from,
        to: to,
        cut: cut,
      );

  @override
  bool operator ==(Object other) =>
      other is MacOsXGelLook &&
      identical(other.gel, gel) &&
      identical(other.other, this.other) &&
      other.mix == mix &&
      other.opacity == opacity &&
      other.scale == scale &&
      other.from == from &&
      other.to == to &&
      other.cut == cut;

  @override
  int get hashCode => Object.hash(
    identityHashCode(gel),
    identityHashCode(other),
    mix,
    opacity,
    scale,
    from,
    to,
    cut,
  );
}

/// The lines round what has the focus: three of them, the palest outside.
@immutable
class MacOsXRing {
  /// Lines in [colors], from the inside out, each `scale` wide.
  const MacOsXRing(this.colors, {this.radius = 0, this.scale = 1});

  /// The colours from the inside out.
  final List<Color> colors;

  /// The radius of the corners that it runs round.
  final double radius;

  /// The width of a line.
  final double scale;

  @override
  bool operator ==(Object other) =>
      other is MacOsXRing &&
      listEquals(other.colors, colors) &&
      other.radius == radius &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(Object.hashAll(colors), radius, scale);
}

/// The shadow round something with straight sides, such as a page under tabs.
@immutable
class MacOsXShadow {
  /// A shadow in [layers] of black, one over the other.
  const MacOsXShadow(this.layers, {this.corner = 0});

  /// How strong each layer is, how far down it lies, how softly it ends, and the
  /// radius of its corners.
  final List<({double alpha, double down, double soft, double radius})> layers;

  /// The radius of the corners of what casts it. The shadow isn't drawn below
  /// that, so that it can be see-through.
  final double corner;

  @override
  bool operator ==(Object other) =>
      other is MacOsXShadow &&
      other.corner == corner &&
      listEquals(other.layers, layers);

  @override
  int get hashCode => Object.hash(Object.hashAll(layers), corner);
}

/// Draws gels, rings, shadows and rows, each as one list of coloured triangles.
///
/// The lists are kept, so that what is drawn again needs no more than its
/// drawing.
abstract final class MacOsXMesh {
  static const int _most = 240;
  static final Map<(Object, int, int, double), ui.Vertices> _kept = {};
  static final Paint _paint = Paint();

  /// How many lists of triangles are kept.
  @visibleForTesting
  static int get kept => _kept.length;

  /// Draws [look], a [MacOsXGelLook], a [MacOsXRing] or a
  /// [MacOsXShadow], in [rect], which lies on whole pixels of a screen with
  /// [devicePixelRatio].
  static void paint(
    Canvas canvas,
    Rect rect,
    Object look, {
    required double devicePixelRatio,
  }) {
    final width = (rect.width * devicePixelRatio).round();
    final height = (rect.height * devicePixelRatio).round();
    if (width < 2 || height < 2) return;
    final key = (look, width, height, devicePixelRatio);
    final vertices =
        _kept.remove(key) ?? _build(look, width, height, devicePixelRatio);
    _kept[key] = vertices;
    if (_kept.length > _most) _kept.remove(_kept.keys.first)!.dispose();
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..scale(1 / devicePixelRatio)
      // The colours are those of the triangles alone.
      ..drawVertices(vertices, BlendMode.dst, _paint)
      ..restore();
  }

  /// Draws [look] in [rect], moved on by [shift] logical pixels. Its waves are
  /// [scale] times as long as it says.
  static void paintRows(
    Canvas canvas,
    Rect rect,
    MacOsXRows look, {
    double shift = 0,
    double scale = 1,
  }) {
    if (rect.width <= 0 || rect.height <= 0) return;
    final every = look.every;
    final columns = every == 0 ? 1 : (rect.width / scale + every).ceil();
    final key = (look, columns, 0, 0.0);
    final vertices = _kept.remove(key) ?? _rows(look, columns);
    _kept[key] = vertices;
    if (_kept.length > _most) _kept.remove(_kept.keys.first)!.dispose();
    canvas
      ..save()
      ..clipRect(rect, doAntiAlias: false)
      ..translate(
        every == 0
            ? rect.left - _off
            : rect.left -
                  _off -
                  (every - shift / scale % every) % every * scale,
        rect.top - _off,
      )
      ..scale(every == 0 ? rect.width : scale, rect.height / look.colors.length)
      ..drawVertices(vertices, BlendMode.dst, _paint)
      ..restore();
  }

  // A corner in the middle of each pixel of [columns] by the rows.
  static ui.Vertices _rows(MacOsXRows look, int columns) {
    final rows = look.colors.length;
    final xs = [0.0, for (var i = 0; i < columns; i++) i + .5, columns + 0.0];
    final ys = [0.0, for (var i = 0; i < rows; i++) i + .5, rows + 0.0];
    final w = xs.length, h = ys.length;
    final places = Float32List(w * h * 2), tints = Int32List(w * h);
    final triangles = Uint16List((w - 1) * (h - 1) * 6);
    final color = Float64List(4);
    var next = 0;
    for (var j = 0; j < h; j++) {
      for (var i = 0; i < w; i++) {
        final at = j * w + i;
        places[at * 2] = xs[i];
        places[at * 2 + 1] = ys[j];
        look._add(
          (i - 1).clamp(0, columns - 1).toDouble(),
          (j - 1).clamp(0, rows - 1),
          color,
        );
        tints[at] = _Mesh._argb(color, 0);
        if (i == w - 1 || j == h - 1) continue;
        triangles.setAll(next, [
          at,
          at + 1,
          at + w,
          at + 1,
          at + w + 1,
          at + w,
        ]);
        next += 6;
      }
    }
    return ui.Vertices.raw(
      VertexMode.triangles,
      places,
      colors: tints,
      indices: triangles,
    );
  }

  static ui.Vertices _build(Object look, int width, int height, double ratio) =>
      switch (look) {
        MacOsXGelLook() => _GelMesh(look, width, height, ratio).build(),
        MacOsXRing() => _RingMesh(look, width, height, ratio).build(),
        MacOsXShadow() => _ShadowMesh.sized(look, width, height, ratio),
        _ => throw ArgumentError.value(look, 'look'),
      };
}

// How far corners are from the middle of a pixel, where it isn't clear which of
// the triangles round it draws that pixel.
const double _off = 1 / 64;

double _sigmoid(double v) => v > 40
    ? 0
    : v < -40
    ? 1
    : 1 / (1 + math.exp(v));

// A rectangle with round corners, in device pixels.
class _Body {
  _Body(this.left, this.top, double right, double bottom, double radius)
    : halfWidth = (right - left) / 2,
      halfHeight = (bottom - top) / 2,
      radius = math.min(
        radius,
        math.min((right - left) / 2, (bottom - top) / 2),
      );

  final double left, top, halfWidth, halfHeight, radius;

  // The distance of a point from the edge; negative inside.
  double distance(double x, double y) {
    final qx = (x - left - halfWidth).abs() - halfWidth + radius;
    final qy = (y - top - halfHeight).abs() - halfHeight + radius;
    final ox = math.max(qx, 0.0), oy = math.max(qy, 0.0);
    final corner = ox > 0 && oy > 0 ? math.sqrt(ox * ox + oy * oy) : ox + oy;
    return corner + math.min(math.max(qx, qy), 0) - radius;
  }

  // How far the side lies inside the box at the height [y].
  double inset(double y) {
    final up = math.max(
      (y - top - halfHeight).abs() - (halfHeight - radius),
      0.0,
    );
    return radius - math.sqrt(math.max(radius * radius - up * up, 0.0));
  }
}

// The law of colour of one gel, in device pixels.
class _GelLaw {
  _GelLaw(this.gel, int width, this.height, this.scale, {required bool cut}) {
    final (left, top, right, bottom) = gel.insets;
    body = _Body(
      left * scale,
      top * scale,
      width - right * scale,
      // A body that is cut off ends far below.
      cut ? height * 2.6 : height - bottom * scale,
      gel.radius * scale,
    );
  }

  final MacOsXGel gel;
  final int height;
  final double scale;
  late final _Body body;

  // How far from a side the colours still change.
  double get reach =>
      body.radius * (1 + gel.shade.follow) +
      scale * math.max(gel.shade.from + 6 * gel.shade.soft, 6 * gel.glow);

  // How far round the body its shadow reaches.
  double get margin =>
      scale * (gel.shadow.down.abs() + 4.5 * gel.shadow.soft) + 1;

  // Adds the colour at a place, times [weight], to [out].
  void add(double x, double y, double weight, Float64List out) {
    final d = body.distance(x, y);
    final shadow = gel.shadow;
    if (d >= 0) {
      final under = body.distance(x, y - shadow.down * scale);
      out[3] += weight * shadow.alpha * _sigmoid(under / (shadow.soft * scale));
      return;
    }
    final shade = gel.shade;
    final t = (y / height).clamp(0.0, 1.0);
    final side =
        math.max(
          body.halfWidth -
              (x - body.left - body.halfWidth).abs() -
              shade.follow * body.inset(y),
          0.0,
        ) /
        scale;
    final up = _sigmoid((t - shade.until) / .03);
    final dark = up * _sigmoid((side - shade.from) / shade.soft);
    final light = (1 - up) * math.exp(-side / gel.glow);
    final line = _sigmoid((-d / scale - gel.line.width) / gel.line.soft);
    final inner = (1 - line) * weight;
    _mix(gel.rows, t * gel.height - .5, inner * (1 - dark - light), out);
    _mix(gel.shadeColors, t / math.max(shade.until, .05), inner * dark, out);
    _mix(
      gel.glowColors,
      (t - shade.until) / math.max(1 - shade.until, .05),
      inner * light,
      out,
    );
    _mix(gel.lineColors, t * (gel.lineColors.length - 1), line * weight, out);
    gel.ripple?._add((x - .5) / scale, t, inner, out);
    out[3] += weight;
  }

  static void _mix(
    List<int> colors,
    double at,
    double weight,
    Float64List out,
  ) {
    if (weight == 0) return;
    final place = at.clamp(0.0, colors.length - 1.0);
    final first = math.min(place.floor(), colors.length - 2);
    final part = place - first;
    final a = colors[first], b = colors[first + 1];
    for (var i = 0, shift = 16; i < 3; i++, shift -= 8) {
      out[i] +=
          weight *
          (((a >> shift) & 255) * (1 - part) + ((b >> shift) & 255) * part);
    }
  }
}

class _GelMesh extends _Mesh {
  _GelMesh(this.look, super.width, super.height, super.ratio)
    : _law = _GelLaw(
        look.gel,
        width,
        height,
        _scaleOf(look, height, ratio),
        cut: look.cut,
      ),
      _other = look.other == null || look.mix == 0
          ? null
          : _GelLaw(
              look.other!,
              width,
              height,
              _scaleOf(look, height, ratio),
              cut: look.cut,
            );

  final MacOsXGelLook look;
  final _GelLaw _law;
  final _GelLaw? _other;

  static double _scaleOf(MacOsXGelLook look, int height, double ratio) =>
      look.scale == null ? height / look.gel.height : look.scale! * ratio;

  @override
  double get reach => math.max(_law.reach, _other?.reach ?? 0);

  @override
  int get margin => math.max(_law.margin, _other?.margin ?? 0).ceil();

  @override
  double? get wave => look.gel.ripple == null ? null : 2 * _law.scale;

  @override
  (double, double) get part => (look.from, look.to);

  @override
  bool get cut => look.cut;

  @override
  double get opacity => look.opacity;

  @override
  bool hasEdge(double x, double y) =>
      _law.body.distance(x, y).abs() < 1.5 + 2 * _law.scale;

  @override
  void add(double x, double y, double weight, Float64List out) {
    final other = _other;
    if (other == null) return _law.add(x, y, weight, out);
    _law.add(x, y, weight * (1 - look.mix), out);
    other.add(x, y, weight * look.mix, out);
  }
}

class _RingMesh extends _Mesh {
  _RingMesh(this.ring, super.width, super.height, super.ratio)
    : _body = _Body(
        0,
        0,
        width.toDouble(),
        height.toDouble(),
        ring.radius * ratio,
      );

  final MacOsXRing ring;
  final _Body _body;

  @override
  double get reach => _body.radius + 2;

  @override
  int get margin => (ring.colors.length * ring.scale * ratio).ceil() + 1;

  @override
  bool hasEdge(double x, double y) => true;

  @override
  void add(double x, double y, double weight, Float64List out) {
    final d = _body.distance(x, y);
    final line = (d / (ring.scale * ratio)).floor();
    if (d < 0 || line >= ring.colors.length) return;
    final color = ring.colors[line], w = weight * color.a;
    out[0] += w * color.r * 255;
    out[1] += w * color.g * 255;
    out[2] += w * color.b * 255;
    out[3] += w;
  }
}

class _ShadowMesh extends _Mesh {
  _ShadowMesh(this.shadow, super.width, super.height, super.ratio)
    : _bodies = [
        for (final layer in shadow.layers)
          _Body(
            0,
            0,
            width.toDouble(),
            height.toDouble(),
            layer.radius * ratio,
          ),
      ],
      _cast = shadow.corner == 0
          ? null
          : _Body(
              0,
              0,
              width.toDouble(),
              height.toDouble(),
              shadow.corner * ratio,
            );

  // Between its corners a shadow is the same all along, so that the corners do
  // for every size: a window that changes its size only moves them.
  static ui.Vertices sized(
    MacOsXShadow shadow,
    int width,
    int height,
    double ratio,
  ) {
    final corner = shadow.layers.fold(
      0.0,
      (corner, layer) => math.max(
        corner,
        (layer.radius + 5 * layer.soft + layer.down.abs()) * ratio,
      ),
    );
    final least = 2 * (corner.ceil() + 4);
    final w = math.min(width, least), h = math.min(height, least);
    final key = (shadow, w, h, ratio);
    final (places, tints, triangles) =
        _corners.remove(key) ?? _ShadowMesh(shadow, w, h, ratio).triangles();
    _corners[key] = (places, tints, triangles);
    if (_corners.length > 16) _corners.remove(_corners.keys.first);
    final moved = Float32List.fromList(places);
    for (var i = 0; i < moved.length; i += 2) {
      if (moved[i] > w / 2) moved[i] += width - w;
      if (moved[i + 1] > h / 2) moved[i + 1] += height - h;
    }
    return ui.Vertices.raw(
      VertexMode.triangles,
      moved,
      colors: tints,
      indices: triangles,
    );
  }

  static final Map<
    (MacOsXShadow, int, int, double),
    (Float32List, Int32List, Uint16List)
  >
  _corners = {};

  final MacOsXShadow shadow;
  final List<_Body> _bodies;
  final _Body? _cast;

  @override
  double get reach => shadow.layers.fold(
    0,
    (reach, layer) => math.max(reach, (layer.radius + 5 * layer.soft) * ratio),
  );

  @override
  int get margin => shadow.layers
      .fold(
        1.0,
        (margin, layer) =>
            math.max(margin, (layer.down.abs() + 5 * layer.soft) * ratio + 1),
      )
      .ceil();

  @override
  bool hasEdge(double x, double y) => false;

  @override
  void add(double x, double y, double weight, Float64List out) {
    // What casts it hides it.
    if (x > 0 &&
        x < width &&
        y > 0 &&
        y < height &&
        (_cast == null || _cast.distance(x, y) < -1)) {
      return;
    }
    var light = 1.0;
    for (final (i, layer) in shadow.layers.indexed) {
      final d = _bodies[i].distance(x, y - layer.down * ratio);
      light *= 1 - layer.alpha * _sigmoid(d / (layer.soft * ratio));
    }
    out[3] += weight * (1 - light);
  }
}

// Triangles whose corners are the middles of the device pixels, so that each
// pixel has just the colour that is worked out for it.
abstract class _Mesh {
  _Mesh(this.width, this.height, this.ratio);

  // The size in device pixels, and how many of them a logical one has.
  final int width, height;
  final double ratio;

  // How far from the sides the colours change from column to column.
  double get reach;

  // How far outside it is still drawn.
  int get margin;

  // How far apart the columns between the sides are that differ; null when none
  // does.
  double? get wave => null;

  // From where to where it is drawn, in logical pixels.
  (double, double) get part => (0, double.infinity);

  // Whether nothing is drawn below its foot.
  bool get cut => false;

  double get opacity => 1;

  // Whether colours meet in the pixel round a place.
  bool hasEdge(double x, double y);

  // Adds the colour at a place, times [weight], to [out]: red, green and blue
  // from 0 to 255, multiplied with the alpha, and the alpha from 0 to 1.
  void add(double x, double y, double weight, Float64List out);

  ui.Vertices build() {
    final (places, tints, triangles) = this.triangles();
    return ui.Vertices.raw(
      VertexMode.triangles,
      places,
      colors: tints,
      indices: triangles,
    );
  }

  // The places of the corners, their colours, and the three of each triangle.
  (Float32List, Int32List, Uint16List) triangles() {
    final xs = _columns(), ys = _rows();
    final w = xs.length, h = ys.length;
    final colors = Float64List(w * h * 4);
    for (var j = 0; j < h; j++) {
      for (var i = 0; i < w; i++) {
        _color(
          xs[i].$2,
          ys[j].$2,
          Float64List.sublistView(colors, (j * w + i) * 4, (j * w + i + 1) * 4),
        );
      }
    }
    final places = <double>[], tints = <int>[], triangles = <int>[];
    final known = Int32List(w * h)..fillRange(0, w * h, -1);
    int corner(int i, int j) {
      final at = j * w + i;
      if (known[at] >= 0) return known[at];
      places
        ..add(xs[i].$1 - _off)
        ..add(ys[j].$1 - _off);
      tints.add(_argb(colors, at * 4));
      return known[at] = tints.length - 1;
    }

    for (var j = 0; j + 1 < h; j++) {
      for (var from = 0; from + 1 < w;) {
        // As wide a piece as has even colours along both its rows.
        var to = from + 1;
        while (to + 1 < w && _isEven(colors, xs, j, from, to + 1)) {
          to++;
        }
        if (!_isClear(colors, w, j, from, to)) {
          final a = corner(from, j), b = corner(to, j);
          final c = corner(from, j + 1), d = corner(to, j + 1);
          triangles.addAll([a, b, c, b, d, c]);
        }
        from = to;
      }
    }
    return (
      Float32List.fromList(places),
      Int32List.fromList(tints),
      Uint16List.fromList(triangles),
    );
  }

  // The corners' places from left to right, each with the middle of the pixel
  // that it has its colour from. The first and the last one stand on the edge of
  // their pixel.
  List<(double, double)> _columns() {
    final (start, end) = part;
    final first = start <= 0 ? -margin : (start * ratio).round();
    final last = end * ratio >= width ? width + margin : (end * ratio).round();
    final changing = reach.ceil() + 2;
    final every = wave == null ? 0 : math.max(1, wave!.round());
    return [
      (first.toDouble(), first + .5),
      for (var i = first; i < last; i++)
        if (i <= changing ||
            i >= width - 1 - changing ||
            every > 0 && i % every == 0)
          (i + .5, i + .5),
      (last.toDouble(), last - .5),
    ];
  }

  List<(double, double)> _rows() {
    final last = cut ? height : height + margin;
    return [
      (-margin.toDouble(), -margin + .5),
      for (var i = -margin; i < last; i++) (i + .5, i + .5),
      (last.toDouble(), last - .5),
    ];
  }

  void _color(double x, double y, Float64List out) {
    // Where an edge runs through the pixel, the mean of several places in it.
    final n = hasEdge(x, y)
        ? (ratio > 2.5
              ? 2
              : ratio > 1.5
              ? 3
              : 4)
        : 1;
    final weight = opacity / (n * n);
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        add(x + (i + .5) / n - .5, y + (j + .5) / n - .5, weight, out);
      }
    }
  }

  static int _argb(Float64List colors, int at) {
    final alpha = colors[at + 3];
    final a = (alpha * 255).round().clamp(0, 255);
    if (a == 0) return 0;
    int part(int i) => (colors[at + i] / alpha).round().clamp(0, 255);
    return a << 24 | part(0) << 16 | part(1) << 8 | part(2);
  }

  static bool _isEven(
    Float64List colors,
    List<(double, double)> xs,
    int row,
    int from,
    int to,
  ) {
    final w = xs.length;
    for (var j = row; j <= row + 1; j++) {
      final a = (j * w + from) * 4, b = (j * w + to) * 4;
      for (var i = from + 1; i < to; i++) {
        final part = (xs[i].$1 - xs[from].$1) / (xs[to].$1 - xs[from].$1);
        final c = (j * w + i) * 4;
        for (var k = 0; k < 4; k++) {
          final even = colors[a + k] * (1 - part) + colors[b + k] * part;
          if ((colors[c + k] - even).abs() > (k == 3 ? .005 : 1.2)) {
            return false;
          }
        }
      }
    }
    return true;
  }

  static bool _isClear(Float64List colors, int w, int row, int from, int to) {
    for (final at in [row * w + from, row * w + to]) {
      if (colors[at * 4 + 3] > .002 || colors[(at + w) * 4 + 3] > .002) {
        return false;
      }
    }
    return true;
  }
}
