/// Finds which place of one line becomes which place of another. Not exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'figure.dart';
import 'trace.dart';

/// A way from one line to another: shares of the way round the one, and of the way
/// round the other. It goes round both once, and never back.
typedef Way = List<(double, double)>;

final _known = Expando<Map<Ring, Way>>();

/// [count] places on both lines, each as shares of the way round: where it is on
/// [from], and where it goes on [to]. They lie an equal way apart on both taken
/// together, so that a stretch that only one of them has gets its places too.
///
/// What was found for two rings at rest is kept as long as [rest] is.
(Float64List, Float64List) pair(
  Float64List from,
  int count,
  Ring to, {
  Ring? rest,
}) {
  final kept = rest == null ? null : (_known[rest] ??= {});
  final way = kept?[to] ?? calmWay(from, to);
  if (kept != null) {
    // A text that goes through many numbers doesn't keep them all.
    if (kept.length > 32) kept.remove(kept.keys.first);
    kept[to] = way;
  }
  return _along(way, count);
}

// [count] places an equal way apart on a [way].
(Float64List, Float64List) _along(Way way, int count) {
  final a = Float64List(count), b = Float64List(count);
  double gone(int k) => way[k].$1 - way[0].$1 + way[k].$2 - way[0].$2;
  final each = gone(way.length - 1) / count;
  var k = 0;
  for (var i = 0; i < count; i++) {
    while (k < way.length - 2 && gone(k + 1) <= i * each) {
      k++;
    }
    final long = gone(k + 1) - gone(k);
    final t = long <= 0 ? 0.0 : ((i * each - gone(k)) / long).clamp(0.0, 1.0);
    final (s0, u0) = way[k];
    final (s1, u1) = way[k + 1];
    a[i] = (s0 + (s1 - s0) * t) % 1;
    b[i] = (u0 + (u1 - u0) * t) % 1;
  }
  return (a, b);
}

// Places compared on the first line, and how much finer those on the second are.
const _few = 96, _fine = 2, _all = _few * _fine;

// The line with its middle at zero, and 1 wide or high.
Float64List _unitOf(Float64List line) {
  var left = double.infinity, top = double.infinity;
  var right = -double.infinity, bottom = -double.infinity;
  for (var i = 0; i < line.length; i += 2) {
    left = math.min(left, line[i]);
    right = math.max(right, line[i]);
    top = math.min(top, line[i + 1]);
    bottom = math.max(bottom, line[i + 1]);
  }
  final size = math.max(math.max(bottom - top, right - left), 1e-9);
  final found = Float64List(line.length);
  for (var i = 0; i < line.length; i += 2) {
    found[i] = (line[i] - (left + right) / 2) / size;
    found[i + 1] = (line[i + 1] - (top + bottom) / 2) / size;
  }
  return found;
}

Float64List _ways(Float64List line, int reach) {
  final n = line.length ~/ 2, found = Float64List(line.length);
  for (var i = 0; i < n; i++) {
    final a = (i - reach + n) % n, b = (i + reach) % n;
    final dx = line[2 * b] - line[2 * a];
    final dy = line[2 * b + 1] - line[2 * a + 1];
    final long = math.max(math.sqrt(dx * dx + dy * dy), 1e-9);
    found[2 * i] = dx / long;
    found[2 * i + 1] = dy / long;
  }
  return found;
}

/// The way on which the places move and turn the least, and on which the line
/// crosses itself the least.
Way _leastWay(Float64List from, Ring to) {
  final p = _unitOf(spread(from, _few)), q = _unitOf(spread(to.places, _all));
  final u = _ways(p, 1), v = _ways(q, _fine);
  final a = _bends(u), b = _bends(v);
  // How far apart two places are, how much the way turns between them, and
  // whether a corner is there in both.
  final off = Float64List(_few * _all), turns = Float64List(_few * _all);
  final bends = Float64List(_few * _all);
  for (var i = 0; i < _few; i++) {
    for (var j = 0; j < _all; j++) {
      final dx = p[2 * i] - q[2 * j], dy = p[2 * i + 1] - q[2 * j + 1];
      off[i * _all + j] = (dx * dx + dy * dy) * 3;
      turns[i * _all + j] =
          1 - u[2 * i] * v[2 * j] - u[2 * i + 1] * v[2 * j + 1];
      final bend = a[i] - b[j];
      bends[i * _all + j] = bend * bend;
    }
  }
  var least = double.infinity;
  Float64List? best;
  final costs = Float64List(_few * _all);
  search:
  for (final (turn, even, bend) in const [
    (.18, .012, .0),
    (.05, .012, .0),
    (.5, .012, .0),
    (.05, .06, .0),
    (.18, .06, .0),
    (.02, .3, .0),
    (.05, .012, .06),
    (.18, .03, .15),
    (.02, .03, .3),
    (.5, .03, .06),
  ]) {
    for (var i = 0; i < costs.length; i++) {
      costs[i] = off[i] + turns[i] * turn + bends[i] * bend;
    }
    for (final found in _rounds(costs, even)) {
      final faults = _faults(p, q, found);
      if (faults < least) (least, best) = (faults, found);
      if (least == 0) break search;
    }
  }
  return [
    for (var i = 0; i < _few; i++) (i / _few, best![i] / _all),
    (1, best![0] / _all + 1),
  ];
}

/// How many ways had to be found afresh.
@visibleForTesting
int matches = 0;

/// The way on which as much as can be stays where it is, and the line stays calm,
/// of those on which it crosses itself the least.
///
/// A stretch that only one of the two has goes into a point or comes out of one,
/// as the lower side of a bar does whose stem moves from one end to the other.
Way calmWay(Float64List from, Ring to) {
  assert(() {
    matches++;
    return true;
  }());
  const n = 96;
  final p = _unitOf(spread(from, n)), q = _unitOf(spread(to.places, n));
  final u = _steps(p), v = _steps(q);
  final a = _bends(_ways(p, 1)), b = _bends(_ways(q, 1));
  final off = Float64List(n * n), turns = Float64List(n * n);
  final bends = Float64List(n * n);
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < n; j++) {
      final dx = p[2 * i] - q[2 * j], dy = p[2 * i + 1] - q[2 * j + 1];
      off[i * n + j] = dx * dx + dy * dy;
      turns[i * n + j] = 1 - u[2 * i] * v[2 * j] - u[2 * i + 1] * v[2 * j + 1];
      final bend = a[i] - b[j];
      bends[i * n + j] = bend * bend;
    }
  }
  final was = math.max(_turning(p), _turning(q));
  Way? best;
  var least = double.infinity, calmest = double.infinity;
  for (final weights in _weights) {
    for (final way in _walks(off, turns, bends, n, weights)) {
      final faults = _faultsOn(p, q, way);
      if (faults > least + 1e-9) continue;
      final unrest = _unrest(p, q, way, was);
      if (faults < least - 1e-9 || unrest < calmest) {
        (least, calmest, best) = (faults, unrest, way);
      }
    }
  }
  final old = _leastWay(from, to);
  final faults = _faultsOn(p, q, old);
  if (faults < least - 1e-9 ||
      faults < least + 1e-9 && _unrest(p, q, old, was) < calmest - _margin) {
    return old;
  }
  return best!;
}

// How much it counts that a line bends more on its way than at both ends, that it
// all but touches itself, and by how much the older way has to be calmer.
const _restless = .08, _closeness = 10.0, _margin = .05;

// How often a way is made even.
const _easing = 24;

// How much a turn costs, a corner that only one of both has, and a stretch that
// only one of both has.
const _weights = [
  (.1, .0, .02),
  (.1, .03, .05),
  (.3, .0, .05),
  (.3, .05, .1),
  (.05, .0, .01),
  (.6, .1, .2),
];

// The direction from each place to the next.
Float64List _steps(Float64List line) {
  final n = line.length ~/ 2, found = Float64List(line.length);
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    final dx = line[2 * j] - line[2 * i],
        dy = line[2 * j + 1] - line[2 * i + 1];
    final long = math.max(math.sqrt(dx * dx + dy * dy), 1e-9);
    found[2 * i] = dx / long;
    found[2 * i + 1] = dy / long;
  }
  return found;
}

// The cheapest ways round on which both lines may stand still for a while, from a
// few places to start at.
List<Way> _walks(
  Float64List off,
  Float64List turns,
  Float64List bends,
  int n,
  (double, double, double) weights,
) {
  final (turn, bend, gap) = weights;
  final first = Float64List(n);
  for (var j = 0; j < n; j++) {
    for (var k = 0; k < 12; k++) {
      first[j] +=
          off[k * n ~/ 12 * n + (j + k * n ~/ 12) % n] +
          turns[k * n ~/ 12 * n + (j + k * n ~/ 12) % n] * turn;
    }
  }
  final starts = List.generate(n, (j) => j)
    ..sort((a, b) => first[a].compareTo(first[b]));
  final tried = <int>[];
  for (final start in starts) {
    if (tried.every((one) {
      final apart = (start - one).abs();
      return math.min(apart, n - apart) > n ~/ 16;
    })) {
      tried.add(start);
    }
    if (tried.length == 3) break;
  }
  final wide = n + 1;
  final sums = Float64List(wide * wide), by = Uint8List(wide * wide);
  return [
    for (final start in tried)
      () {
        for (var i = 0; i <= n; i++) {
          final row = i % n * n;
          for (var j = 0; j <= n; j++) {
            if (i == 0 && j == 0) {
              sums[0] = 0;
              continue;
            }
            final at = row + (start + j) % n;
            final here = off[at] + bends[at] * bend;
            var sum = double.infinity, how = 0;
            if (i > 0 && j > 0) {
              // The stretch before this place, on both.
              final before = (i - 1) * n + (start + j - 1) % n;
              sum = sums[(i - 1) * wide + j - 1] + here + turns[before] * turn;
            }
            if (i > 0) {
              final one = sums[(i - 1) * wide + j] + here / 2 + gap;
              if (one < sum) (sum, how) = (one, 1);
            }
            if (j > 0) {
              final one = sums[i * wide + j - 1] + here / 2 + gap;
              if (one < sum) (sum, how) = (one, 2);
            }
            sums[i * wide + j] = sum;
            by[i * wide + j] = how;
          }
        }
        final way = <(double, double)>[];
        for (var i = n, j = n; i > 0 || j > 0;) {
          way.add((i / n, (start + j) / n));
          switch (by[i * wide + j]) {
            case 0:
              i--;
              j--;
            case 1:
              i--;
            default:
              j--;
          }
        }
        way.add((0, start / n));
        return _eased(way.reversed.toList());
      }(),
  ];
}

// Without its steps, which show as dents.
Way _eased(Way way) {
  const many = 128;
  final (a, b) = (Float64List(many + 1), Float64List(many + 1));
  double gone(int k) => way[k].$1 - way[0].$1 + way[k].$2 - way[0].$2;
  final each = gone(way.length - 1) / many;
  var k = 0;
  for (var i = 0; i <= many; i++) {
    while (k < way.length - 2 && gone(k + 1) <= i * each) {
      k++;
    }
    final t = ((i * each - gone(k)) / math.max(gone(k + 1) - gone(k), 1e-9))
        .clamp(0.0, 1.0);
    a[i] = way[k].$1 + (way[k + 1].$1 - way[k].$1) * t;
    b[i] = way[k].$2 + (way[k + 1].$2 - way[k].$2) * t;
  }
  for (final one in [a, b]) {
    for (var turn = 0; turn < _easing; turn++) {
      var before = one[many - 1] - 1;
      final next = one[1] + 1;
      for (var i = 0; i <= many; i++) {
        final now = one[i];
        one[i] = (before + 2 * now + (i == many ? next : one[i + 1])) / 4;
        before = now;
      }
    }
  }
  return [for (var i = 0; i <= many; i++) (a[i], b[i])];
}

(double, double) _placeOn(Float64List line, double share) {
  final n = line.length ~/ 2, at = (share - share.floorToDouble()) * n;
  final i = at.floor() % n, j = (i + 1) % n, t = at - at.floor();
  return (
    line[2 * i] + (line[2 * j] - line[2 * i]) * t,
    line[2 * i + 1] + (line[2 * j + 1] - line[2 * i + 1]) * t,
  );
}

const _shown = 120;

// The line on its straight way over, at a few moments.
Iterable<(double, Float64List)> _between(
  Float64List p,
  Float64List q,
  Way way,
) sync* {
  final (a, b) = _along(way, _shown);
  final x = Float64List(2 * _shown), y = Float64List(2 * _shown);
  for (var i = 0; i < _shown; i++) {
    final from = _placeOn(p, a[i]), to = _placeOn(q, b[i]);
    x[2 * i] = from.$1;
    x[2 * i + 1] = from.$2;
    y[2 * i] = to.$1;
    y[2 * i + 1] = to.$2;
  }
  for (final t in const [.2, .35, .5, .65, .8]) {
    final line = Float64List(2 * _shown);
    for (var i = 0; i < line.length; i++) {
      line[i] = x[i] + (y[i] - x[i]) * t;
    }
    yield (t, line);
  }
}

double _faultsOn(Float64List p, Float64List q, Way way) {
  final from = areaOf(p).abs(), to = areaOf(q).abs();
  var sum = 0.0;
  for (final (t, line) in _between(p, q, way)) {
    sum += crossingsOf(line, 6);
    final thin = areaOf(line).abs() / (from + (to - from) * t);
    sum += math.max(.7 - thin, 0) * 10;
  }
  return sum;
}

// How much it bends altogether, either way.
double _turning(Float64List line) {
  final n = line.length ~/ 2;
  var sum = 0.0;
  const reach = 3;
  for (var i = 0; i < n; i++) {
    final a = (i - reach + n) % n, b = (i + reach) % n;
    final px = line[2 * i] - line[2 * a],
        py = line[2 * i + 1] - line[2 * a + 1];
    final qx = line[2 * b] - line[2 * i],
        qy = line[2 * b + 1] - line[2 * i + 1];
    sum += math.atan2(px * qy - py * qx, px * qx + py * qy).abs();
  }
  return sum / reach;
}

// At how many places the line all but touches itself: a slit or a hair.
int _closeOn(Float64List line) {
  const near = .03;
  final n = line.length ~/ 2;
  var found = 0;
  for (var i = 0; i < n; i++) {
    final x = line[2 * i], y = line[2 * i + 1];
    final k = (i + 1) % n;
    final ux = line[2 * k] - x, uy = line[2 * k + 1] - y;
    for (var j = i + 8; j < math.min(n, n + i - 7); j++) {
      final dx = line[2 * j] - x, dy = line[2 * j + 1] - y;
      if (dx * dx + dy * dy > near * near) continue;
      final m = (j + 1) % n;
      // Both sides of it go opposite ways.
      if (ux * (line[2 * m] - line[2 * j]) +
              uy * (line[2 * m + 1] - line[2 * j + 1]) <
          0) {
        found++;
        break;
      }
    }
  }
  return found;
}

// How little of the line stays where it is, and how much more than at both ends it
// bends on its way.
double _unrest(Float64List p, Float64List q, Way way, double was) {
  final (a, b) = _along(way, _shown);
  var moves = 0.0;
  for (var i = 0; i < _shown; i++) {
    final (x, y) = _placeOn(p, a[i]);
    final (u, v) = _placeOn(q, b[i]);
    final far = (x - u) * (x - u) + (y - v) * (y - v);
    moves += 1 - math.exp(-far / .005);
  }
  var bent = 0.0, close = 0;
  for (final (_, line) in _between(p, q, way)) {
    bent += math.max(_turning(line) - was, 0);
    close += _closeOn(line);
  }
  return moves / _shown +
      bent / 5 * _restless +
      close / 5 / _shown * _closeness;
}

// The cheapest way round from each of a few starting places, cheapest first.
List<Float64List> _rounds(Float64List costs, double even) {
  final first = Float64List(_all);
  for (var j = 0; j < _all; j++) {
    for (var k = 0; k < 8; k++) {
      first[j] += costs[k * _few ~/ 8 * _all + (j + k * _all ~/ 8) % _all];
    }
  }
  final starts = List.generate(_all, (j) => j)
    ..sort((a, b) => first[a].compareTo(first[b]));
  final tried = <int>[];
  for (final start in starts) {
    if (tried.every((one) {
      final apart = (start - one).abs();
      return math.min(apart, _all - apart) > _all ~/ 24;
    })) {
      tried.add(start);
    }
    if (tried.length == 5) break;
  }
  const most = 4, wide = _all + 1;
  final found = <(double, Float64List)>[];
  final sums = Float64List((_few + 1) * wide);
  final back = Uint8List((_few + 1) * wide);
  for (final start in tried) {
    sums.fillRange(0, sums.length, double.infinity);
    sums[0] = costs[start];
    for (var i = 1; i <= _few; i++) {
      final low = math.max(i, _all - (_few - i) * most);
      final high = math.min(i * most, _all - (_few - i));
      final row = i % _few * _all;
      for (var j = low; j <= high; j++) {
        var sum = double.infinity, by = 0;
        for (var step = 1; step <= most && step <= j; step++) {
          final one =
              sums[(i - 1) * wide + j - step] +
              (step - _fine) * (step - _fine) * even;
          if (one < sum) (sum, by) = (one, step);
        }
        sums[i * wide + j] = sum + costs[row + (start + j) % _all];
        back[i * wide + j] = by;
      }
    }
    final way = Float64List(_few);
    var j = _all;
    for (var i = _few; i > 0; i--) {
      j -= back[i * wide + j];
      way[i - 1] = (start + j).toDouble();
    }
    _even(way);
    found.add((sums[_few * wide + _all], way));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final one in found) one.$2];
}

// The steps of the places compared, taken out: uneven ones show as dents.
void _even(Float64List way) {
  for (var turn = 0; turn < 2; turn++) {
    var before = way[_few - 1] - _all;
    final first = way[0];
    for (var i = 0; i < _few; i++) {
      final now = way[i], after = i == _few - 1 ? first + _all : way[i + 1];
      way[i] = (before + 2 * now + after) / 4;
      before = now;
    }
  }
}

// How much the line bends at each place, from the directions it has there.
Float64List _bends(Float64List ways) {
  final n = ways.length ~/ 2, reach = n ~/ 48, found = Float64List(n);
  for (var i = 0; i < n; i++) {
    final a = 2 * ((i - reach + n) % n), b = 2 * ((i + reach) % n);
    found[i] = math.atan2(
      ways[a] * ways[b + 1] - ways[a + 1] * ways[b],
      ways[a] * ways[b] + ways[a + 1] * ways[b + 1],
    );
  }
  return found;
}

// How much the line crosses itself on its straight way over, and how much thinner
// than both the shape gets.
double _faults(Float64List p, Float64List q, Float64List way) {
  final line = Float64List(2 * _few);
  final from = areaOf(p).abs(), to = areaOf(q).abs();
  var sum = 0.0;
  for (final t in const [.2, .35, .5, .65, .8]) {
    for (var i = 0; i < _few; i++) {
      final j = way[i].toInt() % _all;
      line[2 * i] = p[2 * i] + (q[2 * j] - p[2 * i]) * t;
      line[2 * i + 1] = p[2 * i + 1] + (q[2 * j + 1] - p[2 * i + 1]) * t;
    }
    sum += crossingsOf(line, 5);
    final thin = areaOf(line).abs() / (from + (to - from) * t);
    sum += math.max(.7 - thin, 0) * 10;
  }
  return sum;
}

/// How often a closed [line] crosses itself. Loops of fewer than [least] places
/// don't count: they don't show.
int crossingsOf(Float64List line, int least) {
  final n = line.length ~/ 2;
  var sum = 0;
  for (var i = 0; i < n; i++) {
    final k = (i + 1) % n;
    final px = line[2 * i], py = line[2 * i + 1];
    final dx = line[2 * k] - px, dy = line[2 * k + 1] - py;
    for (var j = i + least; j < math.min(n, n + i - least + 1); j++) {
      final m = (j + 1) % n;
      final ax = line[2 * j], ay = line[2 * j + 1];
      final bx = line[2 * m], by = line[2 * m + 1];
      final a = dx * (ay - py) - dy * (ax - px);
      final b = dx * (by - py) - dy * (bx - px);
      if (a * b >= 0) continue;
      final ex = bx - ax, ey = by - ay;
      final c = ex * (py - ay) - ey * (px - ax);
      final d = ex * (py + dy - ay) - ey * (px + dx - ax);
      if (c * d < 0) sum++;
    }
  }
  return sum;
}
