/// Finds the outline of whatever a picture shows. Not exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// The closed lines along which [cover], [width] to [height] pixels from 0 to
/// 255, is half there: x and y in turn, in pixels from the top left. What lies
/// inside is on the right of a line's way, so a hole goes round the other way.
List<Float64List> trace(Uint8List cover, int width, int height) {
  const half = 127.5;
  int at(int x, int y) =>
      x < 0 || y < 0 || x >= width || y >= height ? 0 : cover[y * width + x];
  // One bit for each place where a line goes up or down between two pixels of a
  // row. Each line does so somewhere.
  final wide = width + 1;
  final seen = Uint8List(wide * height);
  final lines = <Float64List>[];
  for (var y0 = 0; y0 < height; y0++) {
    for (var x0 = -1; x0 < width; x0++) {
      // Up: what is inside lies on the right.
      if (at(x0, y0) > half ||
          at(x0 + 1, y0) <= half ||
          seen[y0 * wide + x0 + 1] != 0) {
        continue;
      }
      final line = <double>[];
      // The pixel inside and the one outside that the line goes between.
      var ix = x0 + 1, iy = y0, ox = x0, oy = y0;
      do {
        if (iy == oy && ox < ix) seen[iy * wide + ox + 1] = 1;
        final a = at(ix, iy), b = at(ox, oy);
        final share = (a - half) / (a - b);
        line
          ..add(ix + (ox - ix) * share + .5)
          ..add(iy + (oy - iy) * share + .5);
        // Ahead: a quarter turn to the right of the way from inside to outside.
        final dx = -(oy - iy), dy = ox - ix;
        final outside = at(ox + dx, oy + dy) > half;
        final inside = at(ix + dx, iy + dy) > half;
        if (outside && (inside || _joins(at, ix, iy, ox, oy, dx, dy))) {
          ix = ox + dx;
          iy = oy + dy;
        } else if (inside) {
          ix += dx;
          iy += dy;
          ox += dx;
          oy += dy;
        } else {
          ox = ix + dx;
          oy = iy + dy;
        }
      } while (ix != x0 + 1 || iy != y0 || ox != x0 || oy != y0);
      if (line.length >= 6) lines.add(Float64List.fromList(line));
    }
  }
  return lines;
}

// Whether two pixels inside that touch at a corner belong together.
bool _joins(
  int Function(int x, int y) at,
  int ix,
  int iy,
  int ox,
  int oy,
  int dx,
  int dy,
) =>
    at(ix, iy) + at(ox, oy) + at(ix + dx, iy + dy) + at(ox + dx, oy + dy) > 510;

/// How much [line] takes in: less than nothing for a hole.
double areaOf(Float64List line) {
  var sum = 0.0;
  for (var i = 0, j = line.length - 2; i < line.length; j = i, i += 2) {
    sum += line[j] * line[i + 1] - line[i] * line[j + 1];
  }
  return sum / 2;
}

/// [line] with its corners as sharp as they were drawn and without the steps of
/// the pixels in between.
Float64List smoothed(Float64List line) {
  final even = _evenly(line, 1);
  final n = even.length ~/ 2;
  if (n < 12) return line;
  final far = math.min(3, n ~/ 6), back = far + 1;
  double x(int i) => even[2 * ((i % n + n) % n)];
  double y(int i) => even[2 * ((i % n + n) % n) + 1];
  // How far the way turns from [far] before a point to [far] after it.
  final turns = Float64List(n);
  for (var i = 0; i < n; i++) {
    final ax = x(i - 1) - x(i - back), ay = y(i - 1) - y(i - back);
    final bx = x(i + back) - x(i + 1), by = y(i + back) - y(i + 1);
    turns[i] = math.atan2(ax * by - ay * bx, ax * bx + ay * by).abs();
  }
  final sharp = <int>[];
  for (var i = 0; i < n; i++) {
    if (turns[i] < .5) continue;
    var isMost = true;
    for (var k = 1; k <= far; k++) {
      if (turns[(i + k) % n] > turns[i] || turns[(i - k + n) % n] >= turns[i]) {
        isMost = false;
        break;
      }
    }
    if (isMost) sharp.add(i);
  }
  // A corner stands where the lines on both of its sides meet.
  final places = <int, (double, double)>{};
  for (final i in sharp) {
    final a = _straight([
      for (var k = 2; k <= back + 1; k++) (x(i - k), y(i - k)),
    ]);
    final b = _straight([
      for (var k = 2; k <= back + 1; k++) (x(i + k), y(i + k)),
    ]);
    final cross = a.$3 * b.$4 - a.$4 * b.$3;
    if (cross.abs() < .2) continue;
    final t = ((b.$1 - a.$1) * b.$4 - (b.$2 - a.$2) * b.$3) / cross;
    final px = a.$1 + a.$3 * t, py = a.$2 + a.$4 * t;
    final off = (px - x(i)) * (px - x(i)) + (py - y(i)) * (py - y(i));
    if (off < 4) places[i] = (px, py);
  }
  final isSharp = List.filled(n, false);
  for (final i in places.keys) {
    isSharp[i] = true;
  }
  final found = <double>[];
  for (var i = 0; i < n; i++) {
    if (places[i] case (final px, final py)) {
      found
        ..add(px)
        ..add(py);
      continue;
    }
    // Next to a corner the pixels have cut it off.
    if (isSharp[(i + 1) % n] || isSharp[(i - 1 + n) % n]) continue;
    // A quarter, a half and a quarter, twice, but never over a corner.
    var sx = 0.0, sy = 0.0, sum = 0.0;
    var reachBack = 0, reachOn = 0;
    while (reachBack < 2 && !isSharp[(i - reachBack - 2 + 2 * n) % n]) {
      reachBack++;
    }
    while (reachOn < 2 && !isSharp[(i + reachOn + 2) % n]) {
      reachOn++;
    }
    final both = math.min(reachBack, reachOn);
    for (var k = -both; k <= both; k++) {
      final share = const [6.0, 4.0, 1.0][k.abs()];
      sx += x(i + k) * share;
      sy += y(i + k) * share;
      sum += share;
    }
    found
      ..add(sx / sum)
      ..add(sy / sum);
  }
  return Float64List.fromList(found);
}

// A point and a way for the straight line nearest to [points].
(double, double, double, double) _straight(List<(double, double)> points) {
  var mx = 0.0, my = 0.0;
  for (final (x, y) in points) {
    mx += x / points.length;
    my += y / points.length;
  }
  var xx = 0.0, xy = 0.0, yy = 0.0;
  for (final (x, y) in points) {
    xx += (x - mx) * (x - mx);
    xy += (x - mx) * (y - my);
    yy += (y - my) * (y - my);
  }
  final angle = math.atan2(2 * xy, xx - yy) / 2;
  return (mx, my, math.cos(angle), math.sin(angle));
}

// [line] in steps of about [step].
Float64List _evenly(Float64List line, double step) {
  final n = line.length ~/ 2;
  var all = 0.0;
  for (var i = 0, j = n - 1; i < n; j = i++) {
    final dx = line[2 * i] - line[2 * j],
        dy = line[2 * i + 1] - line[2 * j + 1];
    all += math.sqrt(dx * dx + dy * dy);
  }
  final many = math.max((all / step).round(), 3), each = all / many;
  final found = Float64List(2 * many);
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
    found[2 * k] = line[0];
    found[2 * k + 1] = line[1];
  }
  return found;
}
