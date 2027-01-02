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
  final first = way.first;
  double gone((double, double) p) => p.$1 - first.$1 + p.$2 - first.$2;
  final each = gone(way.last) / count;
  var k = 1;
  var start = first, end = way[k];
  var before = gone(start), after = gone(end);
  for (var i = 0; i < count; i++) {
    final at = i * each;
    while (k < way.length - 1 && after <= at) {
      start = end;
      end = way[++k];
      before = after;
      after = gone(end);
    }
    final long = after - before;
    final t = long <= 0 ? 0.0 : ((at - before) / long).clamp(0.0, 1.0);
    a[i] = (start.$1 + (end.$1 - start.$1) * t) % 1;
    b[i] = (start.$2 + (end.$2 - start.$2) * t) % 1;
  }
  return (a, b);
}

// Places compared on the first line, and how much finer those on the second are.
const _few = 96, _fine = 2, _all = _few * _fine;

// Leave room before each row for all four steps, even at the start.
const _most = 4, _wide = _all + _most;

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
Way _leastWay(Float64List p, Ring to) {
  final q = _unitOf(spread(to.places, _all));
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
  final sums = Float64List((_few + 1) * _wide);
  // Every start fills the same part of each row. The rest stays out of reach.
  sums.fillRange(0, sums.length, double.infinity);
  final near = _Crossings();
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
    _costs(costs, off, turns, bends, turn, bend);
    for (final found in _rounds(costs, even, sums)) {
      // Crossings often stay near the same places. Those alone may rule a way out.
      if (least.isFinite && _faults(p, q, found, least, only: near) >= least) {
        continue;
      }
      final faults = _faults(p, q, found, least, mark: near);
      if (faults < least) (least, best) = (faults, found);
      if (least == 0) break search;
    }
  }
  return [
    for (var i = 0; i < _few; i++) (i / _few, best![i] / _all),
    (1, best![0] / _all + 1),
  ];
}

void _costs(
  Float64List costs,
  Float64List off,
  Float64List turns,
  Float64List bends,
  double turn,
  double bend,
) {
  for (var i = 0; i < costs.length; i++) {
    costs[i] = off[i] + turns[i] * turn + bends[i] * bend;
  }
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
  const n = _few;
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
  final trial = _Trial(p, q);
  final sums = Float64List((n + 1) * (n + 1));
  Way? best;
  var least = double.infinity, calmest = double.infinity;
  for (final weights in _weights) {
    for (final way in _walks(off, turns, bends, n, weights, sums)) {
      trial.set(way);
      // When no way can have fewer faults, only a calmer one can win.
      final early = least <= 1e-9 ? trial.unrest(calmest) : null;
      if (early != null && early >= calmest) continue;
      final faults = trial.faultsOn(least + 1e-9);
      if (faults > least + 1e-9) continue;
      final fewer = faults < least - 1e-9;
      final unrest = early ?? trial.unrest(fewer ? double.infinity : calmest);
      if (fewer || unrest < calmest) {
        (least, calmest, best) = (faults, unrest, way);
      }
    }
  }
  final old = _leastWay(p, to);
  trial.set(old);
  final limit = calmest - _margin;
  final faults = trial.faultsOn(least + 1e-9);
  if (faults < least - 1e-9 ||
      faults < least + 1e-9 && trial.unrest(limit) < limit) {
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
  Float64List sums,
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
  final walks = <Way>[];
  for (final start in tried) {
    sums[0] = 0;
    for (var j = 1; j <= n; j++) {
      final at = (start + j) % n;
      sums[j] = sums[j - 1] + (off[at] + bends[at] * bend) / 2 + gap;
    }
    for (var i = 1; i <= n; i++) {
      final row = i % n * n;
      final previous = (i - 1) * n;
      final above = (i - 1) * wide;
      final first = off[row + start] + bends[row + start] * bend;
      var left = sums[above] + first / 2 + gap;
      sums[i * wide] = left;
      var column = start;
      var diagonal = sums[above];
      for (var j = 1; j <= n; j++) {
        final before = previous + column;
        if (++column == n) column = 0;
        final at = row + column;
        final here = off[at] + bends[at] * bend;
        final both = diagonal + here + turns[before] * turn;
        diagonal = sums[above + j];
        final up = diagonal + here / 2 + gap;
        final across = left + here / 2 + gap;
        left = math.min(math.min(both, up), across);
        sums[i * wide + j] = left;
      }
    }
    // Find the steps only on the way back. On a tie take both, then up.
    final way = <(double, double)>[];
    for (var i = n, j = n; i > 0 || j > 0;) {
      way.add((i / n, (start + j) / n));
      if (i == 0) {
        j--;
      } else if (j == 0) {
        i--;
      } else {
        final at = i % n * n + (start + j) % n;
        final before = (i - 1) * n + (start + j - 1) % n;
        final here = off[at] + bends[at] * bend;
        final both = sums[(i - 1) * wide + j - 1] + here + turns[before] * turn;
        final up = sums[(i - 1) * wide + j] + here / 2 + gap;
        final sum = sums[i * wide + j];
        if (both == sum) {
          i--;
          j--;
        } else if (up == sum) {
          i--;
        } else {
          j--;
        }
      }
    }
    way.add((0, start / n));
    walks.add(_eased(way.reversed.toList()));
  }
  return walks;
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
  _ease(a);
  _ease(b);
  return [for (var i = 0; i <= many; i++) (a[i], b[i])];
}

void _ease(Float64List one) {
  final many = one.length - 1;
  for (var turn = 0; turn < _easing; turn++) {
    var before = one[many - 1] - 1;
    final next = one[1] + 1;
    for (var i = 0; i < many; i++) {
      final now = one[i];
      one[i] = (before + 2 * now + one[i + 1]) / 4;
      before = now;
    }
    one[many] = (before + 2 * one[many] + next) / 4;
  }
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
const _moments = [.2, .35, .5, .65, .8];

// The places at both ends of a way, and on the line in between.
class _Trial {
  _Trial(this.p, this.q)
    : from = areaOf(p).abs(),
      to = areaOf(q).abs(),
      was = math.max(_turning(p), _turning(q));

  final Float64List p, q;
  final double was, from, to;
  final x = Float64List(2 * _shown), y = Float64List(2 * _shown);
  final line = Float64List(2 * _shown);

  void between(double t) {
    for (var i = 0; i < line.length; i++) {
      line[i] = x[i] + (y[i] - x[i]) * t;
    }
  }

  void set(Way way) {
    final (a, b) = _along(way, _shown);
    for (var i = 0; i < _shown; i++) {
      final start = _placeOn(p, a[i]), end = _placeOn(q, b[i]);
      x[2 * i] = start.$1;
      x[2 * i + 1] = start.$2;
      y[2 * i] = end.$1;
      y[2 * i + 1] = end.$2;
    }
  }

  double faultsOn(double least) {
    var sum = 0.0;
    for (final t in _moments) {
      between(t);
      sum += crossingsOf(line, 6);
      final thin = areaOf(line).abs() / (from + (to - from) * t);
      sum += math.max(.7 - thin, 0) * 10;
      // With no area at either end a later share can be undefined.
      if (sum > least && (from > 0 || to > 0)) break;
    }
    return sum;
  }

  // How little stays where it is, and how much more the line bends on its way.
  double unrest(double calmest) {
    var moves = 0.0;
    for (var i = 0; i < x.length; i += 2) {
      final dx = x[i] - y[i], dy = x[i + 1] - y[i + 1];
      moves += 1 - math.exp(-(dx * dx + dy * dy) / .005);
    }
    var bent = 0.0, close = 0;
    var sum = moves / _shown;
    for (final t in _moments) {
      if (sum >= calmest) break;
      between(t);
      bent += math.max(_turning(line) - was, 0);
      close += _closeOn(line);
      sum =
          moves / _shown +
          bent / 5 * _restless +
          close / 5 / _shown * _closeness;
    }
    return sum;
  }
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
  // Places fewer than eight apart don't count. Put a box round each run of eight.
  const run = 8;
  for (var a = 0; a < n; a += run) {
    final end = math.min(n, a + run);
    var left = line[2 * a], right = left;
    var top = line[2 * a + 1], bottom = top;
    for (var i = a + 1; i < end; i++) {
      final x = line[2 * i], y = line[2 * i + 1];
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }
    // Count each of the eight at most once.
    var seen = 0;
    for (var j = end; j < n; j++) {
      final x = line[2 * j], y = line[2 * j + 1];
      if (left - x > near ||
          x - right > near ||
          top - y > near ||
          y - bottom > near) {
        continue;
      }
      final m = (j + 1) % n;
      final ux = line[2 * m] - x, uy = line[2 * m + 1] - y;
      final low = math.max(a, j + run - n), high = math.min(end, j - run + 1);
      for (var i = low; i < high; i++) {
        final bit = 1 << (i - a);
        if (seen & bit != 0) continue;
        final px = line[2 * i], py = line[2 * i + 1];
        final dx = px - x, dy = py - y;
        if (dx * dx + dy * dy > near * near) continue;
        // Both sides of it go opposite ways.
        if (ux * (line[2 * i + 2] - px) + uy * (line[2 * i + 3] - py) < 0) {
          found++;
          seen |= bit;
        }
      }
    }
  }
  return found;
}

// The cheapest way round from each of a few starting places, cheapest first.
List<Float64List> _rounds(Float64List costs, double even, Float64List sums) {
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
  final found = <(double, Float64List)>[];
  for (final start in tried) {
    sums[_most - 1] = costs[start];
    for (var i = 1; i <= _few; i++) {
      final low = math.max(i, _all - (_few - i) * _most);
      final high = math.min(i * _most, _all - (_few - i));
      final row = i % _few * _all;
      var column = (start + low) % _all;
      var at = (i - 1) * _wide + low + _most - 1;
      // The four possible steps share three of their sums with the next place.
      var four = sums[at - 4], three = sums[at - 3], two = sums[at - 2];
      for (var j = low; j <= high; j++, at++) {
        final one = sums[at - 1];
        final a = math.min(one + even, two);
        final b = math.min(three + even, four + 4 * even);
        sums[at + _wide] = math.min(a, b) + costs[row + column];
        four = three;
        three = two;
        two = one;
        if (++column == _all) column = 0;
      }
    }
    final way = Float64List(_few);
    var j = _all;
    for (var i = _few; i > 0; i--) {
      final at = (i - 1) * _wide + j + _most - 1;
      // On a tie take the shorter step, before adding the cost of this place.
      var sum = double.infinity, by = 0;
      for (var step = 1; step <= _most; step++) {
        final one = sums[at - step] + (step - _fine) * (step - _fine) * even;
        if (one < sum) (sum, by) = (one, step);
      }
      j -= by;
      way[i - 1] = (start + j).toDouble();
    }
    _even(way);
    found.add((sums.last, way));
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
double _faults(
  Float64List p,
  Float64List q,
  Float64List way,
  double least, {
  _Crossings? only,
  _Crossings? mark,
}) {
  final line = Float64List(2 * _few);
  final from = areaOf(p).abs(), to = areaOf(q).abs();
  var sum = 0.0;
  for (final t in _moments) {
    for (var i = 0; i < _few; i++) {
      final j = way[i].toInt() % _all;
      line[2 * i] = p[2 * i] + (q[2 * j] - p[2 * i]) * t;
      line[2 * i + 1] = p[2 * i + 1] + (q[2 * j + 1] - p[2 * i + 1]) * t;
    }
    sum += _crossings(line, 5, only: only, mark: mark);
    final thin = areaOf(line).abs() / (from + (to - from) * t);
    sum += math.max(.7 - thin, 0) * 10;
    if (sum >= least) break;
  }
  return sum;
}

/// How often a closed [line] crosses itself. Loops of fewer than [least] places
/// don't count: they don't show.
int crossingsOf(Float64List line, int least) => _crossings(line, least);

// The two stretches of places to look at first on the next way.
class _Crossings {
  int first = _few, last = 0, start = _few, end = 0;

  void add(int i, int j) {
    // A crossing can move a few places either way.
    first = math.min(first, i - 4);
    last = math.max(last, i + 5);
    start = math.min(start, j - 4);
    end = math.max(end, j + 5);
  }
}

int _crossings(
  Float64List line,
  int least, {
  _Crossings? only,
  _Crossings? mark,
}) {
  final n = line.length ~/ 2;
  final first = only == null ? 0 : math.max(0, only.first);
  final last = only == null ? n - least : math.min(n - least, only.last);
  final low = only?.start ?? 0, high = math.min(n, only?.end ?? n);
  var sum = 0;
  for (var i = first; i < last; i++) {
    final start = math.max(i + least, low);
    final end = math.min(high, n + i - least + 1);
    if (start >= end) continue;
    // The end of one stretch starts the next. Keep which side it lies on.
    final k = (i + 1) % n;
    final px = line[2 * i], py = line[2 * i + 1];
    final dx = line[2 * k] - px, dy = line[2 * k + 1] - py;
    var ax = line[2 * start], ay = line[2 * start + 1];
    var a = dx * (ay - py) - dy * (ax - px);
    for (var j = start; j < end; j++) {
      final m = j + 1 == n ? 0 : j + 1;
      final bx = line[2 * m], by = line[2 * m + 1];
      final b = dx * (by - py) - dy * (bx - px);
      if (!(a * b >= 0)) {
        final ex = bx - ax, ey = by - ay;
        final c = ex * (py - ay) - ey * (px - ax);
        final d = ex * (py + dy - ay) - ey * (px + dx - ax);
        if (c * d < 0) {
          sum++;
          mark?.add(i, j);
        }
      }
      a = b;
      ax = bx;
      ay = by;
    }
  }
  return sum;
}
