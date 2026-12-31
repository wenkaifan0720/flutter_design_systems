// The glow of an arc. Internal.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show VertexMode, Vertices;

import 'package:flutter/widgets.dart';

/// Draws the soft glow of an arc [width] wide along [ring], from [start] round by
/// [sweep], with round ends or straight ones.
///
/// It looks as a stroke with a [MaskFilter.blur] of [sigma] does. The arc of a
/// gauge that fills is another one in every frame, so the light round an end and
/// beside the arc is worked out once, and laid along the arc as long as it is. An
/// arc that only moves, as a page scrolls, is drawn as it was.
void arcGlow(
  Canvas canvas,
  Rect ring,
  double width,
  Color color, {
  required double start,
  required double sweep,
  required double sigma,
  required bool isRound,
}) {
  final radius = ring.width / 2;
  if (radius <= 0 || sweep == 0 || color.a <= 0) return;
  final key = (radius, width, color, start, sweep, sigma, isRound);
  final net = _nets.remove(key) ?? _netOf(key);
  if (_nets.length >= 12) _nets.remove(_nets.keys.first)!.dispose();
  _nets[key] = net;
  canvas
    ..save()
    ..translate(ring.center.dx, ring.center.dy)
    ..drawVertices(net, BlendMode.srcIn, Paint()..color = color)
    ..restore();
}

typedef _Arc = (
  double radius,
  double width,
  Color color,
  double start,
  double sweep,
  double sigma,
  bool isRound,
);

// The arcs drawn last, the latest at the end.
final Map<_Arc, Vertices> _nets = {};

// The glow of an arc round the origin.
Vertices _netOf(_Arc arc) {
  final (radius, width, color, start, sweep, sigma, isRound) = arc;
  final light = _Light.of(radius, width, sigma, isRound);
  final isClosed = sweep.abs() >= 2 * math.pi - 1e-6;
  final length = math.min(sweep.abs(), 2 * math.pi) * radius;
  // Where the columns of the net stand along the arc: close together where the
  // light falls off, and elsewhere as far apart as the arc is round.
  final out = light.out, deep = 3 * sigma, step = light.step;
  final columns = <double>[];
  final from = isClosed ? 0.0 : math.min(deep, length / 2);
  if (!isClosed) {
    final count = ((out + from) / step).ceil();
    for (var i = 0; i < count; i++) {
      columns.add(-out + (out + from) * i / count);
    }
  }
  final turn = math.sqrt(0.8 / (radius + light.far)) * radius;
  final body = math.max(1, ((length - 2 * from) / turn).ceil());
  for (var i = 0; i <= body; i++) {
    columns.add(from + (length - 2 * from) * i / body);
  }
  if (!isClosed) {
    for (var i = columns.length - body - 2; i >= 0; i--) {
      columns.add(length - columns[i]);
    }
  }
  final rows = light.rows;
  final places = Float32List(columns.length * rows * 2);
  final colors = Int32List(columns.length * rows);
  final cells = Uint16List((columns.length - 1) * (rows - 1) * 6);
  final rgb = color.toARGB32() & 0xFFFFFF, way = sweep.sign / radius;
  var point = 0, cell = 0;
  for (var column = 0; column < columns.length; column++) {
    final along = columns[column], angle = start + along * way;
    final x = math.cos(angle), y = math.sin(angle);
    for (var row = 0; row < rows; row++, point++) {
      final r = light.radii[row];
      places[2 * point] = x * r;
      places[2 * point + 1] = y * r;
      // Two ends that lie close together take away from the light of a whole arc
      // each.
      final share = isClosed
          ? light.at(deep, row)
          : light.at(along, row) +
                light.at(length - along, row) -
                light.at(deep, row);
      colors[point] = (share * 255).round().clamp(0, 255) << 24 | rgb;
      if (column == 0 || row == 0) continue;
      final before = point - rows;
      cells
        ..[cell++] = before - 1
        ..[cell++] = before
        ..[cell++] = point - 1
        ..[cell++] = before
        ..[cell++] = point
        ..[cell++] = point - 1;
    }
  }
  return Vertices.raw(
    VertexMode.triangles,
    places,
    colors: colors,
    indices: cells,
  );
}

// The light of a long arc near one of its ends, from outside it to where the end
// takes nothing away any more.
class _Light {
  _Light._(this.radius, this.width, this.sigma, this.isRound)
    : step = sigma / 2,
      far = width / 2 + 3 * sigma,
      out = (isRound ? width / 2 : 0) + 3 * sigma {
    final half = width / 2;
    final count = (2 * far / step).ceil();
    rows = count + 1;
    radii = [
      for (var i = 0; i < rows; i++)
        math.max(0, radius - far + 2 * far * i / count),
    ];
    const cuts = 24;
    _columns = ((out + 3 * sigma) / step).ceil() + 1;
    _shares = Float64List(_columns * rows);
    for (var cut = 0; cut < cuts; cut++) {
      // One thread of the arc, and how far it runs past its end.
      final low = -half + width * cut / cuts, high = low + width / cuts;
      final middle = (low + high) / 2;
      final past = isRound ? math.sqrt(half * half - middle * middle) : 0.0;
      final long = radius + middle;
      if (long <= 0) continue;
      for (var row = 0; row < rows; row++) {
        final off = radii[row] - radius;
        final across =
            (_under((high - off) / sigma) - _under((low - off) / sigma)) *
            math.sqrt(long / math.max(radii[row], 1));
        for (var column = 0; column < _columns; column++) {
          _shares[column * rows + row] +=
              across * _under((column * step - out + past) / sigma);
        }
      }
    }
  }

  static final Map<Object, _Light> _kept = {};

  static _Light of(double radius, double width, double sigma, bool isRound) {
    final key = (radius, width, sigma, isRound);
    if (_kept.length > 8 && !_kept.containsKey(key)) _kept.clear();
    return _kept[key] ??= _Light._(radius, width, sigma, isRound);
  }

  final double radius, width, sigma;
  final bool isRound;

  // How far apart its points are, how far it reaches beside the arc's middle
  // line, and how far past its end.
  final double step, far, out;

  // How far from the ring's middle each row of points lies.
  late final List<double> radii;
  late final int rows;
  late final int _columns;
  late final Float64List _shares;

  // How strong it is in [row], [along] the arc from its end.
  double at(double along, int row) {
    final place = ((along + out) / step).clamp(0.0, _columns - 1.0);
    final before = math.min(place.floor(), _columns - 2);
    final from = _shares[before * rows + row];
    return from +
        (_shares[(before + 1) * rows + row] - from) * (place - before);
  }
}

// The share of a normal curve below [z] (Abramowitz and Stegun, 26.2.17).
double _under(double z) {
  final a = z.abs();
  if (a > 4) return z > 0 ? 1 : 0;
  final t = 1 / (1 + 0.2316419 * a);
  final tail =
      0.3989422804 *
      math.exp(-0.5 * a * a) *
      t *
      (0.31938153 +
          t *
              (-0.356563782 +
                  t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))));
  return z > 0 ? 1 - tail : tail;
}
