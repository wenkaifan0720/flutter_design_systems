/// A shape as its outlines: some pieces, each with a line around it and its holes.
/// Not exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'trace.dart';

/// A closed line, as places an equal way apart: x and y in turn.
class Ring {
  /// Takes [line], which may have its places anywhere.
  Ring(Float64List line) : this._(line, lengthOf(line));

  Ring._(Float64List line, this.length)
    : places = spread(line, many),
      area = areaOf(line);

  /// How many places a ring has.
  static const many = 384;

  /// The places.
  final Float64List places;

  /// How long the line is.
  final double length;

  /// How much it takes in: less than nothing for a hole.
  final double area;

  /// The middle of its places.
  late final (double, double) middle = middleOf(places);

  /// The place a [share] of the way along it, from 0 to 1.
  (double, double) at(double share) {
    final along = (share - share.floorToDouble()) * many;
    final i = along.floor() % many,
        j = (i + 1) % many,
        t = along - along.floor();
    return (
      places[2 * i] + (places[2 * j] - places[2 * i]) * t,
      places[2 * i + 1] + (places[2 * j + 1] - places[2 * i + 1]) * t,
    );
  }
}

/// One piece of a shape.
class Piece {
  /// A line around it and its holes.
  Piece(this.outer, this.holes);

  /// The line around it.
  final Ring outer;

  /// The lines of its holes.
  final List<Ring> holes;
}

/// A whole shape.
class Figure {
  /// Its pieces.
  Figure(this.pieces);

  /// How many outlines flow as one shape: enough for a sentence in a silhouette. A drawing with more of them fades.
  static const mostLines = 64;

  /// A shape that has to fade. An empty drawing can still flow.
  static final untraced = Figure(const []);

  /// The shape whose half-covered line goes round [cover], a picture of [width]
  /// by [height] pixels with [scale] of them to one unit, as seen from the pixel
  /// at [left] and [top].
  factory Figure.traced(
    Uint8List cover,
    int width,
    int height, {
    required double scale,
    double left = 0,
    double top = 0,
  }) {
    final outer = <Ring>[], holes = <Ring>[];
    for (final line in trace(cover, width, height)) {
      // A speck of the picture is no piece.
      if (areaOf(line).abs() < 2) continue;
      if (outer.length + holes.length >= mostLines) return untraced;
      final even = smoothed(line);
      for (var i = 0; i < even.length; i += 2) {
        even[i] = (even[i] - left) / scale;
        even[i + 1] = (even[i + 1] - top) / scale;
      }
      final ring = Ring(even);
      (ring.area > 0 ? outer : holes).add(ring);
    }
    outer.sort((a, b) => a.area.compareTo(b.area));
    final pieces = [for (final ring in outer) Piece(ring, [])];
    for (final hole in holes) {
      // The smallest line around it is that of its piece.
      for (final piece in pieces) {
        if (piece.outer.area > -hole.area &&
            isIn(hole.places[0], hole.places[1], piece.outer.places)) {
          piece.holes.add(hole);
          break;
        }
      }
    }
    return Figure(pieces.reversed.toList());
  }

  /// Its pieces, the largest first.
  final List<Piece> pieces;
}

/// Whether a place lies within a closed [line].
bool isIn(double x, double y, Float64List line) {
  var found = false;
  for (var i = 0, j = line.length - 2; i < line.length; j = i, i += 2) {
    final ay = line[j + 1], by = line[i + 1];
    if ((ay > y) != (by > y) &&
        x < line[j] + (y - ay) / (by - ay) * (line[i] - line[j])) {
      found = !found;
    }
  }
  return found;
}

/// The middle of the places on a line.
(double, double) middleOf(Float64List line) {
  var x = 0.0, y = 0.0;
  for (var i = 0; i < line.length; i += 2) {
    x += line[i];
    y += line[i + 1];
  }
  final many = math.max(line.length ~/ 2, 1);
  return (x / many, y / many);
}

/// How long a closed line is.
double lengthOf(Float64List line) {
  var sum = 0.0;
  for (var i = 0, j = line.length - 2; i < line.length; j = i, i += 2) {
    final dx = line[i] - line[j], dy = line[i + 1] - line[j + 1];
    sum += math.sqrt(dx * dx + dy * dy);
  }
  return sum;
}

/// [many] places along a closed [line], an equal way apart.
Float64List spread(Float64List line, int many) {
  final n = line.length ~/ 2, each = lengthOf(line) / many;
  final found = Float64List(2 * many);
  if (each == 0) {
    for (var k = 0; k < many; k++) {
      found[2 * k] = line[0];
      found[2 * k + 1] = line[1];
    }
    return found;
  }
  var k = 0, gone = 0.0;
  for (var i = 0; i < n && k < many; i++) {
    final j = (i + 1) % n;
    final x = line[2 * i], y = line[2 * i + 1];
    final dx = line[2 * j] - x, dy = line[2 * j + 1] - y;
    final long = math.sqrt(dx * dx + dy * dy);
    while (k < many && k * each <= gone + long) {
      final t = long == 0 ? 0.0 : (k * each - gone) / long;
      found[2 * k] = x + dx * t;
      found[2 * k + 1] = y + dy * t;
      k++;
    }
    gone += long;
  }
  for (; k < many; k++) {
    found[2 * k] = line[2 * n - 2];
    found[2 * k + 1] = line[2 * n - 1];
  }
  return found;
}
