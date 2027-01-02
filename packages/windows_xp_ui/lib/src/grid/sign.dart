import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'surface.dart';

/// A small sign, such as an arrow: [bitmap] where a pixel is one dot of the
/// screen, and the same shape with smooth edges where it is more.
@immutable
class WinXpSign extends WinXpLayer {
  /// A sign in the colours of [shade], in the corner of its surface.
  const WinXpSign(
    super.shade, {
    super.inset,
    required this.bitmap,
    required this.corners,
  });

  /// The sign as rows of pixels: `#` is a whole one, `+` a bit more than half of
  /// one, and a digit so many tenths.
  final List<String> bitmap;

  /// The corners of the smooth shape, in pixels from the corner of the sign.
  final List<(double, double)> corners;

  // In how many places along each side a dot of the screen is looked at.
  static const int _places = 5;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    if (x < 0 || y < 0 || x > w || y > h) return 0;
    if (steps == 1) {
      final row = y.floor(), column = x.floor();
      if (row >= bitmap.length || column >= bitmap[row].length) return 0;
      final sign = bitmap[row][column];
      return switch (sign) {
        '#' => 1,
        '+' => .58,
        _ => (int.tryParse(sign) ?? 0) / 10,
      };
    }
    var inside = 0;
    for (var j = 0; j < _places; j++) {
      for (var i = 0; i < _places; i++) {
        final dx = ((i + .5) / _places - .5) / steps;
        final dy = ((j + .5) / _places - .5) / steps;
        if (_holds(x + dx, y + dy)) inside++;
      }
    }
    return inside / (_places * _places);
  }

  bool _holds(double x, double y) {
    var inside = false;
    for (var i = 0; i < corners.length; i++) {
      final (ax, ay) = corners[i];
      final (bx, by) = corners[(i + 1) % corners.length];
      if ((ay > y) != (by > y) && x < ax + (y - ay) / (by - ay) * (bx - ax)) {
        inside = !inside;
      }
    }
    return inside;
  }

  // It may end anywhere in its area.
  @override
  double get reach => double.infinity;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is WinXpSign &&
      listEquals(other.bitmap, bitmap) &&
      listEquals(other.corners, corners);

  @override
  int get hashCode => Object.hash(super.hashCode, Object.hashAll(bitmap));
}

/// A line along [points] with round ends, for a small picture.
@immutable
class WinXpStroke extends WinXpLayer {
  /// A line of [width] pixels in the colours of [shade].
  const WinXpStroke(super.shade, this.points, {this.width = 1.6});

  /// Where it goes, in pixels from the corner of its surface.
  final List<(double, double)> points;

  /// How wide it is.
  final double width;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    var away = double.infinity;
    for (var i = 1; i < points.length; i++) {
      final (ax, ay) = points[i - 1];
      final dx = points[i].$1 - ax, dy = points[i].$2 - ay;
      final at = (((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)).clamp(
        0.0,
        1.0,
      );
      away = math.min(away, _far(x - ax - at * dx, y - ay - at * dy));
    }
    return (.5 - (away - width / 2) * steps).clamp(0.0, 1.0);
  }

  static double _far(double dx, double dy) => math.sqrt(dx * dx + dy * dy);

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is WinXpStroke &&
      other.width == width &&
      listEquals(other.points, points);

  @override
  int get hashCode =>
      Object.hash(super.hashCode, width, Object.hashAll(points));
}

/// A round area or a ring, for a small picture.
@immutable
class WinXpDisc extends WinXpLayer {
  /// A disc in the colours of [shade] round [center], or only its outermost
  /// [ring] pixels when that isn't 0.
  const WinXpDisc(
    super.shade, {
    required this.center,
    required super.radius,
    this.ring = 0,
  });

  /// The middle, in pixels from the corner of its surface.
  final (double, double) center;

  /// How wide the ring is; 0 for a disc.
  final double ring;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    final away = WinXpStroke._far(x - center.$1, y - center.$2) - radius;
    final disc = (.5 - away * steps).clamp(0.0, 1.0);
    return ring == 0
        ? disc
        : disc * (1 - (.5 - (away + ring) * steps).clamp(0.0, 1.0));
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is WinXpDisc &&
      other.center == center &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(super.hashCode, center, ring);
}
