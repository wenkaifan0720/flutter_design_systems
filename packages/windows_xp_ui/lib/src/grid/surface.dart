import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The colours of an area, given for some of its pixels and even between them.
///
/// A pixel is counted from the first one, or backwards from the last one, which
/// is -1. So the edges keep their rows while the middle grows with the area.
@immutable
class WinXpShade {
  /// [colors] for each of [columns] in each of [rows], row by row.
  const WinXpShade.grid({
    required this.columns,
    required this.rows,
    required this.colors,
  }) : isDiagonal = false;

  /// The same colour everywhere.
  WinXpShade.plain(Color color)
    : this.grid(columns: const [0], rows: const [0], colors: [color]);

  /// Colours from the top to the foot, by their row.
  WinXpShade.rows(Map<int, Color> colors)
    : this.grid(
        columns: const [0],
        rows: [...colors.keys],
        colors: [...colors.values],
      );

  /// Colours from the start side to the end, by their column.
  WinXpShade.columns(Map<int, Color> colors)
    : this.grid(
        columns: [...colors.keys],
        rows: const [0],
        colors: [...colors.values],
      );

  /// Colours from the top at the start side to the foot at the end.
  const WinXpShade.diagonal(this.colors)
    : columns = const [],
      rows = const [],
      isDiagonal = true;

  /// The pixels from the start side that have a colour.
  final List<int> columns;

  /// The pixels from the top that have a colour.
  final List<int> rows;

  /// The colours, row by row.
  final List<Color> colors;

  /// Whether the colours run along both sides at once.
  final bool isDiagonal;

  /// Adds the colour at [x], [y] of an area of [w] by [h] to [out], as much as
  /// [weight] says. [x] and [y] are in pixels, and the middle of the first one
  /// is at 0.
  void _add(double x, double y, int w, int h, double weight, Float64List out) {
    if (isDiagonal) {
      final at = ((x + y) / math.max(w + h - 2, 1)).clamp(0.0, 1.0);
      final (i, part) = _between(at * (colors.length - 1), colors.length);
      _mix(colors[i], weight * (1 - part), out);
      if (part > 0) _mix(colors[i + 1], weight * part, out);
      return;
    }
    final (i, right) = _place(columns, x, w);
    final (j, down) = _place(rows, y, h);
    final n = columns.length;
    _mix(colors[j * n + i], weight * (1 - right) * (1 - down), out);
    if (right > 0) {
      _mix(colors[j * n + i + 1], weight * right * (1 - down), out);
    }
    if (down > 0) {
      _mix(colors[(j + 1) * n + i], weight * (1 - right) * down, out);
    }
    if (right > 0 && down > 0) {
      _mix(colors[(j + 1) * n + i + 1], weight * right * down, out);
    }
  }

  static (int, double) _between(double at, int count) {
    final first = math.min(at.floor(), count - 1);
    return (first, first == count - 1 ? 0 : at - first);
  }

  // Which of [places] is the last one before [at], and how far it is from there
  // to the next one.
  static (int, double) _place(List<int> places, double at, int length) {
    var before = _at(places.first, length);
    if (at <= before) return (0, 0);
    for (var i = 1; i < places.length; i++) {
      final next = math.max(_at(places[i], length), before);
      if (at < next) return (i - 1, (at - before) / (next - before));
      before = next;
    }
    return (places.length - 1, 0);
  }

  static double _at(int place, int length) =>
      (place < 0 ? math.max(length + place, 0) : place).toDouble();

  static void _mix(Color color, double weight, Float64List out) {
    final w = weight * color.a;
    out[0] += w * color.r * 255;
    out[1] += w * color.g * 255;
    out[2] += w * color.b * 255;
    out[3] += w;
  }

  @override
  bool operator ==(Object other) =>
      other is WinXpShade &&
      other.isDiagonal == isDiagonal &&
      listEquals(other.columns, columns) &&
      listEquals(other.rows, rows) &&
      listEquals(other.colors, colors);

  @override
  int get hashCode => Object.hash(
    isDiagonal,
    Object.hashAll(columns),
    Object.hashAll(rows),
    Object.hashAll(colors),
  );
}

/// How far a layer is from the edges of its surface, in pixels. Less than 0
/// lets it run out of the surface, so that the corners there aren't round.
typedef WinXpInset = ({int start, int top, int end, int bottom});

/// One layer of a [WinXpSurface]: an area with round corners.
@immutable
class WinXpLayer {
  /// A layer in the colours of [shade].
  const WinXpLayer(
    this.shade, {
    this.inset = (start: 0, top: 0, end: 0, bottom: 0),
    this.radius = 0,
    this.line = 0,
  });

  /// A layer that is [inset] pixels from every edge.
  const WinXpLayer.inside(
    WinXpShade shade,
    int inset, {
    double radius = 0,
    int line = 0,
  }) : this(
         shade,
         inset: (start: inset, top: inset, end: inset, bottom: inset),
         radius: radius,
         line: line,
       );

  /// The colours.
  final WinXpShade shade;

  /// How far it is from the edges.
  final WinXpInset inset;

  /// The radius of its corners.
  final double radius;

  /// How wide it is when only a line round the area is drawn; 0 for all of it.
  final int line;

  /// How much of the pixel at [x], [y] it covers, from 0 to 1, in an area of [w]
  /// by [h]. A pixel is drawn with [steps] by [steps] dots of the screen, and
  /// [x] and [y] are the middle of one of them.
  double cover(double x, double y, int w, int h, int steps) {
    final outside = _cover(x, y, w, h, steps, radius);
    if (line == 0 || outside == 0) return outside;
    final inner = _cover(
      x - line,
      y - line,
      w - 2 * line,
      h - 2 * line,
      steps,
      math.max(radius - line, 0),
    );
    return outside * (1 - inner);
  }

  static double _cover(
    double x,
    double y,
    int w,
    int h,
    int steps,
    double radius,
  ) {
    if (x < 0 || y < 0 || x > w || y > h) return 0;
    final dx = radius - math.min(x, w - x), dy = radius - math.min(y, h - y);
    if (dx <= 0 || dy <= 0) return 1;
    final away = math.sqrt(dx * dx + dy * dy) - radius;
    // With one dot for a pixel a corner is a little softer than a circle.
    return (.5 - (steps == 1 ? away / 1.25 : away * steps)).clamp(0.0, 1.0);
  }

  /// How many pixels from an edge its corners and its line reach.
  double get reach => radius + line;

  /// How many pixels further on the colours at [x], [y] are taken from, in an
  /// area of [w] by [h].
  double shift(double x, double y, int w, int h) => 0;

  /// Whether one can see through more of it than its edges, as with a shadow.
  bool get isSoft => false;

  @override
  bool operator ==(Object other) =>
      other is WinXpLayer &&
      other.runtimeType == runtimeType &&
      other.shade == shade &&
      other.inset == inset &&
      other.radius == radius &&
      other.line == line;

  @override
  int get hashCode => Object.hash(runtimeType, shade, inset, radius, line);
}

/// A surface made of layers, such as a button: its line, its face and the ring
/// of the focus.
///
/// It is drawn as one mesh, whose corners are the middles of the screen's dots.
/// So each dot has just the colour that is worked out for it, and a button costs
/// one drawing without a clip or a layer of its own.
@immutable
class WinXpSurface {
  /// A surface of [layers], each over those before it.
  WinXpSurface(this.layers);

  /// The layers, the lowest one first.
  final List<WinXpLayer> layers;

  /// The colour of the pixel at [x], [y], of a surface of [w] by [h], over
  /// [ground].
  Color colorAt(int x, int y, int w, int h, Color ground) {
    final out = Float64List(4);
    _color(x + .5, y + .5, w, h, 1, out);
    return Color.alphaBlend(Color(_argb(out, 0)), ground);
  }

  /// Draws it on [canvas] in an area of [w] by [h] pixels, whose corner is at
  /// the origin and whose unit is a dot of the screen. A pixel has [steps] by
  /// [steps] of them. With [mirrored] the start side is on the right.
  void paint(
    Canvas canvas,
    int w,
    int h,
    int steps,
    Paint paint, {
    bool mirrored = false,
  }) {
    if (w <= 0 || h <= 0) return;
    final key = (this, w, h, steps, mirrored);
    var mesh = _meshes.remove(key);
    if (mesh == null) {
      mesh = _build(w, h, steps, mirrored);
      if (_meshes.length >= _most) {
        _meshes.remove(_meshes.keys.first)!.dispose();
      }
    }
    // The one that was used last is the last to go.
    _meshes[key] = mesh;
    canvas.drawVertices(mesh, BlendMode.dst, paint);
  }

  static const int _most = 240;
  static final LinkedHashMap<Object, ui.Vertices> _meshes = LinkedHashMap();

  void _color(double x, double y, int w, int h, int steps, Float64List out) {
    final one = Float64List(4);
    for (final layer in layers) {
      final (:start, :top, :end, :bottom) = layer.inset;
      final lw = w - start - end, lh = h - top - bottom;
      final lx = x - start, ly = y - top;
      final cover = layer.cover(lx, ly, lw, lh, steps);
      if (cover == 0) continue;
      one.fillRange(0, 4, 0);
      final sx = lx - .5 + layer.shift(lx, ly, lw, lh);
      layer.shade._add(sx, ly - .5, lw, lh, cover, one);
      for (var i = 0; i < 4; i++) {
        out[i] = one[i] + out[i] * (1 - one[3]);
      }
    }
  }

  ui.Vertices _build(int w, int h, int steps, bool mirrored) {
    final xs = _places(w, steps, across: true);
    final ys = _places(h, steps, across: false);
    // No corner of a triangle may fall on the middle of a dot one can see
    // through: some computers would draw the dot once for each triangle.
    final beside = layers.any((layer) => layer.isSoft) ? 1 / 16 : 0.0;
    final px = _middles(xs, w * steps, beside);
    final py = _middles(ys, h * steps, beside);
    final across = xs.length, down = ys.length;
    final colors = Float64List(across * down * 4);
    for (var j = 0; j < down; j++) {
      for (var i = 0; i < across; i++) {
        final at = (j * across + i) * 4;
        _color(
          (xs[i] + .5) / steps,
          (ys[j] + .5) / steps,
          w,
          h,
          steps,
          Float64List.sublistView(colors, at, at + 4),
        );
      }
    }
    final corners = <double>[], tints = <int>[], triangles = <int>[];
    final known = Int32List(across * down)..fillRange(0, across * down, -1);
    int corner(int i, int j) {
      final at = j * across + i;
      if (known[at] >= 0) return known[at];
      corners
        ..add(mirrored ? w * steps - px[i] : px[i])
        ..add(py[j]);
      tints.add(_argb(colors, at * 4));
      return known[at] = tints.length - 1;
    }

    for (var j = 0; j + 1 < down; j++) {
      for (var from = 0; from + 1 < across;) {
        // As wide a piece as has even colours along both its rows.
        var to = from + 1;
        while (to + 1 < across && _isEven(colors, px, j, from, to + 1)) {
          to++;
        }
        if (!_isClear(colors, across, j, from, to)) {
          final a = corner(from, j), b = corner(to, j);
          final c = corner(from, j + 1), d = corner(to, j + 1);
          triangles.addAll([a, b, c, b, d, c]);
        }
        from = to;
      }
    }
    return ui.Vertices.raw(
      VertexMode.triangles,
      Float32List.fromList(corners),
      colors: Int32List.fromList(tints),
      indices: Uint16List.fromList(triangles),
    );
  }

  // The dots along one side whose colours have to be worked out: between two of
  // them the colours are even.
  List<int> _places(int length, int steps, {required bool across}) {
    final dots = length * steps;
    final places = <int>{0, dots - 1};
    void all(num from, num to) {
      for (var i = from.floor(); i <= to.ceil(); i++) {
        if (i >= 0 && i < dots) places.add(i);
      }
    }

    for (final layer in layers) {
      final (:start, :top, :end, :bottom) = layer.inset;
      final first = across ? start : top;
      final extent = length - first - (across ? end : bottom);
      final reach = math.min(layer.reach, extent);
      final edge = first * steps, far = (first + extent) * steps;
      all(edge - 1, edge + reach * steps);
      all(far - 1 - reach * steps, far);
      if (layer.shade.isDiagonal) all(edge, far);
      for (final place in across ? layer.shade.columns : layer.shade.rows) {
        final at = (first + WinXpShade._at(place, extent) + .5) * steps - .5;
        all(at, at);
      }
    }
    // The first and the last dot stand for the edges, too.
    return [0, ...places.toList()..sort(), dots - 1];
  }

  // Where the colours of [places] are: in the middle of each dot, and at the two
  // edges. They are moved by [beside], which is too little to see.
  static List<double> _middles(List<int> places, int length, double beside) => [
    0,
    for (final place in places.sublist(1, places.length - 1))
      place + .5 - beside,
    length.toDouble(),
  ];

  static int _argb(Float64List colors, int at) {
    final alpha = colors[at + 3];
    final a = (alpha * 255).round().clamp(0, 255);
    if (a == 0) return 0;
    int part(int i) => (colors[at + i] / alpha).round().clamp(0, 255);
    return a << 24 | part(0) << 16 | part(1) << 8 | part(2);
  }

  static bool _isEven(
    Float64List colors,
    List<double> xs,
    int row,
    int from,
    int to,
  ) {
    final w = xs.length;
    for (var j = row; j <= row + 1; j++) {
      final a = (j * w + from) * 4, b = (j * w + to) * 4;
      for (var i = from + 1; i < to; i++) {
        final part = (xs[i] - xs[from]) / (xs[to] - xs[from]);
        final c = (j * w + i) * 4;
        for (var k = 0; k < 4; k++) {
          final even = colors[a + k] * (1 - part) + colors[b + k] * part;
          if ((colors[c + k] - even).abs() > (k == 3 ? .002 : .5)) return false;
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

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      other is WinXpSurface && listEquals(other.layers, layers);

  @override
  late final int hashCode = Object.hashAll(layers);
}
