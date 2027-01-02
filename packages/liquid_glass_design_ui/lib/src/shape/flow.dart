/// Shapes that flow into other shapes, as a liquid does. Not exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'figure.dart';
import 'pair.dart' as ways;
import 'trace.dart';

/// A figure in its place: [size] for 1 of the figure, from [at] on, with room of
/// its own that is [wide].
typedef Placed = ({Figure figure, Offset at, double size, double wide});

// From nothing to all, without a jerk at either end.
double _smooth(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// A closed line on its way to another.
class _Line {
  _Line(this.unit);

  /// The size of the shapes, which its stiffness and the smallest things go by.
  final double unit;

  /// Where its places are, how fast each goes, and where to.
  Float64List at = Float64List(0), speed = Float64List(0), to = Float64List(0);

  /// For how long each has been on its way; less than nothing until it sets out.
  Float64List waited = Float64List(0);

  /// What it becomes, and where on that each place goes.
  Ring? ring;
  Float64List _shares = Float64List(0);

  double _full = 0;
  bool _isStill = false;

  // How far its places had to go as it set out, how round it was then, and is.
  double _far = 0, _was = 0, _round = 0;
  Float64List? _shown;

  int get length => at.length ~/ 2;

  double get area => areaOf(at);

  Offset get middle {
    final (x, y) = middleOf(at);
    return Offset(x, y);
  }

  // As many places as it takes to show the finest corner, and no more.
  static int _count(double length) =>
      (length / .021).round().clamp(40, 384).toInt();

  /// Lies on [ring] at once.
  void put(Ring ring, Offset place, double size) {
    final n = _count(ring.length);
    this.ring = ring;
    _shares = Float64List(n);
    for (var i = 0; i < n; i++) {
      _shares[i] = i / n;
    }
    _aim(place, size);
    at = Float64List.fromList(to);
    speed = Float64List(2 * n);
    waited = Float64List(n)..fillRange(0, n, 10);
    _isStill = true;
    _far = _was = _round = 0;
    _shown = null;
  }

  /// Opens from a point in the middle of [ring].
  void open(
    Ring ring,
    Offset place,
    double size, {
    double from = .02,
    required double wait,
  }) {
    put(ring, place, size);
    _shrink(at, from);
    _isStill = false;
    _wait(wait);
  }

  /// Goes to [ring], after [wait] seconds.
  void send(Ring ring, Offset place, double size, {double wait = 0}) {
    if (identical(ring, this.ring)) {
      // It is only moved.
      _aim(place, size);
      _isStill = false;
      return;
    }
    final known = _isStill ? this.ring : null;
    final many = _count(math.max(ring.length, lengthOf(at) / unit) * 1.2);
    final (now, then) = ways.pair(at, many, ring, rest: known);
    _spread(now);
    _shares = then;
    this.ring = ring;
    _aim(place, size);
    _isStill = false;
    _wait(wait);
  }

  /// Comes out of a point at [from] and goes to [ring].
  void come(Ring ring, Offset place, double size, {required Offset from}) {
    put(ring, place, size);
    final off = from - middle;
    _shrink(at, _small(at));
    for (var i = 0; i < at.length; i += 2) {
      at[i] += off.dx;
      at[i + 1] += off.dy;
    }
    _isStill = false;
    _wait(0);
  }

  /// Draws together to a point, where it is or at [into].
  void close({Offset? into, double to = .01}) {
    ring = null;
    this.to = Float64List.fromList(at);
    _shrink(this.to, into == null ? to : _small(this.to));
    if (into != null) {
      final off = into - middle;
      for (var i = 0; i < this.to.length; i += 2) {
        this.to[i] += off.dx;
        this.to[i + 1] += off.dy;
      }
    }
    _full = areaOf(this.to);
    _isStill = false;
    waited.fillRange(0, length, .2);
    _setOut();
  }

  /// Becomes the same as [other], on its way like that.
  void copy(_Line other) {
    at = Float64List.fromList(other.at);
    speed = Float64List.fromList(other.speed);
    to = Float64List.fromList(other.to);
    waited = Float64List.fromList(other.waited);
    _shares = Float64List.fromList(other._shares);
    ring = other.ring;
    _full = other._full;
    _isStill = other._isStill;
    _far = other._far;
    _was = other._was;
    _round = other._round;
    _shown = null;
  }

  void rest() {
    _far = _was = _round = 0;
    _shown = null;
    at.setAll(0, to);
    speed.fillRange(0, speed.length, 0);
    _isStill = ring != null;
  }

  // So that a stroke of a letter has room for it.
  double _small(Float64List line) =>
      math.min(.35, unit * .06 / math.max(lengthOf(line) / math.pi, 1e-9));

  static void _shrink(Float64List line, double by) {
    final (x, y) = middleOf(line);
    for (var i = 0; i < line.length; i += 2) {
      line[i] = x + (line[i] - x) * by;
      line[i + 1] = y + (line[i + 1] - y) * by;
    }
  }

  void _aim(Offset place, double size) {
    final n = _shares.length, ring = this.ring!;
    if (to.length != 2 * n) to = Float64List(2 * n);
    for (var i = 0; i < n; i++) {
      final (x, y) = ring.at(_shares[i]);
      to[2 * i] = place.dx + x * size;
      to[2 * i + 1] = place.dy + y * size;
    }
    _full = areaOf(to);
  }

  // Places at [shares] of the way round the line as it is, each as fast as the
  // line is there.
  void _spread(Float64List shares) {
    final m = length, n = shares.length;
    final gone = Float64List(m + 1);
    for (var i = 0; i < m; i++) {
      final j = (i + 1) % m;
      final dx = at[2 * j] - at[2 * i], dy = at[2 * j + 1] - at[2 * i + 1];
      gone[i + 1] = gone[i] + math.sqrt(dx * dx + dy * dy);
    }
    final line = Float64List(2 * n), fast = Float64List(2 * n);
    var i = 0;
    for (var k = 0; k < n; k++) {
      final goal = shares[k] * gone[m];
      if (goal < gone[i]) i = 0;
      while (i < m - 1 && gone[i + 1] <= goal) {
        i++;
      }
      final long = gone[i + 1] - gone[i], j = (i + 1) % m;
      final t = long < 1e-9 ? 0.0 : ((goal - gone[i]) / long).clamp(0.0, 1.0);
      for (final c in const [0, 1]) {
        final a = 2 * i + c, b = 2 * j + c;
        line[2 * k + c] = at[a] + (at[b] - at[a]) * t;
        fast[2 * k + c] = speed[a] + (speed[b] - speed[a]) * t;
      }
    }
    at = line;
    speed = fast;
    waited = Float64List(n);
  }

  // The side that faces the way sets out first and draws the rest after it.
  void _wait(double wait) {
    final n = length;
    final (ax, ay) = middleOf(at);
    final (bx, by) = middleOf(to);
    var dx = bx - ax, dy = by - ay;
    final far = math.sqrt(dx * dx + dy * dy);
    far < unit * .008
        ? (dx, dy) = (.29, -.96)
        : (dx, dy) = (dx / far, dy / far);
    var low = double.infinity, high = -double.infinity;
    for (var i = 0; i < n; i++) {
      final along = at[2 * i] * dx + at[2 * i + 1] * dy;
      low = math.min(low, along);
      high = math.max(high, along);
    }
    final wide = math.max(high - low, unit * .008);
    for (var i = 0; i < n; i++) {
      final along = at[2 * i] * dx + at[2 * i + 1] * dy;
      waited[i] = -wait - (high - along) / wide * .07;
    }
    _setOut();
  }

  // How far its places are from where they go.
  double get _left {
    var sum = 0.0;
    for (var i = 0; i < at.length; i += 2) {
      final dx = at[i] - to[i], dy = at[i + 1] - to[i + 1];
      sum += math.sqrt(dx * dx + dy * dy);
    }
    return sum / length;
  }

  void _setOut() {
    _far = _left;
    // Sent on halfway it is no shape of its own yet, and stays round.
    _was = _round;
    _shown = null;
  }

  /// The line as it is seen. Halfway between two shapes it would have corners that
  /// neither of them has, as cut out of paper: it is the rounder the further it is
  /// from both.
  Float64List get shown => _shown ??= _rounded(_round * unit * .045);

  Float64List _rounded(double by) {
    final n = length;
    if (by < unit * .003) return at;
    final long = Float64List(n);
    for (var i = 0; i < n; i++) {
      final j = i + 1 == n ? 0 : i + 1;
      final dx = at[2 * j] - at[2 * i], dy = at[2 * j + 1] - at[2 * i + 1];
      long[i] = math.sqrt(dx * dx + dy * dy);
    }
    final found = Float64List(2 * n);
    final k = -.5 / (by * by);
    for (var i = 0; i < n; i++) {
      var w = (long[i] + long[i == 0 ? n - 1 : i - 1]) / 2 + 1e-9;
      var sum = w, x = at[2 * i] * w, y = at[2 * i + 1] * w;
      for (final way in const [1, -1]) {
        var gone = 0.0, j = i;
        for (var m = 1; m < n ~/ 3; m++) {
          gone += long[way == 1 ? j : (j == 0 ? n - 1 : j - 1)];
          if (gone > by * 2.6) break;
          j = (j + way + n) % n;
          w =
              (long[j] + long[j == 0 ? n - 1 : j - 1]) /
              2 *
              math.exp(k * gone * gone);
          sum += w;
          x += at[2 * j] * w;
          y += at[2 * j + 1] * w;
        }
      }
      found[2 * i] = x / sum;
      found[2 * i + 1] = y / sum;
    }
    return found;
  }

  void step(double d, double stiff, double damp) {
    final n = length;
    // Each place holds on to its neighbours, the nearer they are the more.
    final fine = math.min(n / 144 * (n / 144), 3.5);
    final hold = 900 * fine, drag = 40 * fine;
    // Liquid doesn't shrink: what is squeezed in one place swells in another.
    final lack = _full.abs() < unit * unit * 6e-5
        ? 0.0
        : ((_full - area) / _full).clamp(-.6, .6);
    final press = lack * _full.sign * 70 * n / 144;
    for (var i = 0; i < n; i++) {
      final a = 2 * (i == 0 ? n - 1 : i - 1), b = 2 * (i == n - 1 ? 0 : i + 1);
      final x = 2 * i, y = x + 1;
      waited[i] += d;
      final go = _smooth(waited[i] / .16);
      for (final c in const [0, 1]) {
        final k = x + c;
        final bent =
            (at[a + c] + at[b + c]) / 2 -
            at[k] -
            ((to[a + c] + to[b + c]) / 2 - to[k]) * go;
        speed[k] +=
            ((to[k] - at[k]) * stiff * go -
                speed[k] * damp +
                bent * hold +
                ((speed[a + c] + speed[b + c]) / 2 - speed[k]) * drag) *
            d;
      }
      speed[x] += (at[b + 1] - at[a + 1]) * press * go * d;
      speed[y] -= (at[b] - at[a]) * press * go * d;
    }
    for (var i = 0; i < at.length; i++) {
      at[i] += speed[i] * d;
    }
    // Most at the half, nothing at both ends, and less for a small change.
    final way = _far < 1e-9 ? 0.0 : (_left / _far).clamp(0.0, 1.0);
    final goal = math.min(
      4 * way * (1 - way) * _smooth(_far / (unit * .05)) + _was * way,
      1.0,
    );
    _round += (goal - _round) * (1 - math.exp(-d * 40));
    _shown = null;
  }

  /// What is left open behind a narrow place of the outside that closes, drawn
  /// [grow] wider all round, and how much of it is to be filled: a small rest would
  /// be seen as a pinprick.
  Iterable<(Path, double)> lakes(double grow) sync* {
    final n = length, near = grow + unit * .012, way = area.sign, line = shown;
    final most = unit * unit * .006;
    for (var i = 0; i < n; i++) {
      final x = line[2 * i], y = line[2 * i + 1];
      // The widest one from here that is small enough.
      var end = -1;
      double rest = 0, sum = 0;
      for (var k = 1; k < n ~/ 2; k++) {
        final j = (i + k) % n, before = (i + k - 1) % n;
        final dx = line[2 * j] - x, dy = line[2 * j + 1] - y;
        sum +=
            (line[2 * before] - x) * dy / 2 -
            (line[2 * before + 1] - y) * dx / 2;
        if (k < 5 || dx * dx + dy * dy > near * near) continue;
        // Inside out: what lies between is no part of the shape.
        final open = -sum * way;
        if (open > unit * unit * 1e-5 && open < most) (end, rest) = (k, open);
      }
      if (end < 0) continue;
      final path = Path()..moveTo(x, y);
      for (var k = 1; k <= end; k++) {
        final j = (i + k) % n;
        path.lineTo(line[2 * j], line[2 * j + 1]);
      }
      yield (path..close(), _smooth((most - rest) / (most * .7)));
      i += end;
    }
  }

  /// One smooth curve along the line. At rest it goes through every place, so that
  /// corners are as sharp as they were drawn.
  Path get curve {
    final n = length, line = shown;
    final soft = (_round * 5).clamp(0.0, 1.0) / 2;
    final path = Path();
    for (var i = 0; i < 2 * n; i += 2) {
      final h = i == 0 ? 2 * n - 2 : i - 2, j = i + 2 == 2 * n ? 0 : i + 2;
      final x = line[i], y = line[i + 1];
      final ax = x + (line[h] - x) * soft, ay = y + (line[h + 1] - y) * soft;
      i == 0 ? path.moveTo(ax, ay) : path.lineTo(ax, ay);
      if (soft == 0) continue;
      path.quadraticBezierTo(
        x,
        y,
        x + (line[j] - x) * soft,
        y + (line[j + 1] - y) * soft,
      );
    }
    return path..close();
  }
}

class _Hole {
  _Hole(double unit) : line = _Line(unit);

  final _Line line;
  bool isOpen = true;

  /// How large it is when it is all there.
  double full = 0;

  // It is never seen as a speck: it comes and goes at a good part of its size.
  static const _least = .3;

  /// Opens within a piece after [wait] seconds.
  void open(Ring ring, Offset place, double size, {required double wait}) {
    line.open(ring, place, size, from: _least, wait: wait);
    full = ring.area.abs() * size * size;
  }

  /// Fills up.
  void close() {
    isOpen = false;
    full = line.area.abs();
    line.close(to: _least);
  }

  /// How much of it is there, from 0 to 1.
  double get share {
    if (full == 0) return 1;
    const least = _least * _least;
    final area = line.area.abs();
    // A small one is gone sooner, or it would be seen as a speck after all.
    final small = math.min(line.unit * line.unit * .007, full * .85);
    return math.min(
      _smooth((area / full - least * 1.1) / (.24 - least)),
      _smooth((area / small - .45) / .5),
    );
  }
}

/// One piece of a shape on its way.
class _Body {
  _Body(this.unit) : outer = _Line(unit);

  final double unit;
  final _Line outer;
  final holes = <_Hole>[];

  /// The shape it belongs to.
  int owner = 0;

  /// Whether it goes into another piece, or to nothing, and is gone then.
  bool isLeaving = false;

  Iterable<_Line> get lines => [outer, for (final hole in holes) hole.line];

  void put(Piece piece, Offset place, double size) {
    outer.put(piece.outer, place, size);
    for (final ring in piece.holes) {
      holes.add(_Hole(unit)..line.put(ring, place, size));
    }
  }

  void open(Piece piece, Offset place, double size) {
    outer.open(piece.outer, place, size, wait: 0);
    for (final ring in piece.holes) {
      holes.add(_Hole(unit)..open(ring, place, size, wait: .05));
    }
  }

  void come(Piece piece, Offset place, double size, {required Offset from}) {
    outer.come(piece.outer, place, size, from: from);
    for (final ring in piece.holes) {
      holes.add(_Hole(unit)..open(ring, place, size, wait: .05));
    }
  }

  _Body copy() {
    final body = _Body(unit)
      ..owner = owner
      ..outer.copy(outer);
    for (final hole in holes) {
      body.holes.add(
        _Hole(unit)
          ..isOpen = hole.isOpen
          ..full = hole.full
          ..line.copy(hole.line),
      );
    }
    return body;
  }

  Iterable<void Function()> send(Piece piece, Offset place, double size) sync* {
    yield () => outer.send(piece.outer, place, size);
    // The holes nearest to each other belong together.
    final free = [...holes.where((hole) => hole.isOpen)];
    final left = [...piece.holes];
    Offset goal(Ring ring) =>
        place + Offset(ring.middle.$1, ring.middle.$2) * size;
    while (free.isNotEmpty && left.isNotEmpty) {
      var least = double.infinity;
      late _Hole near;
      late Ring becomes;
      for (final hole in free) {
        final (x, y) = middleOf(hole.line.at);
        for (final ring in left) {
          final far = identical(hole.line.ring, ring)
              ? -1.0
              : (goal(ring) - Offset(x, y)).distance;
          if (far < least) (least, near, becomes) = (far, hole, ring);
        }
      }
      free.remove(near);
      left.remove(becomes);
      // One that grows waits until there is room for it around it.
      final grows =
          becomes.area.abs() * size * size > near.line.area.abs() * 1.1;
      near.full = near.share == 1 ? 0 : becomes.area.abs() * size * size;
      yield () => near.line.send(becomes, place, size, wait: grows ? .08 : 0);
    }
    for (final ring in left) {
      holes.add(_Hole(unit)..open(ring, place, size, wait: .05));
    }
    for (final hole in free) {
      hole.close();
    }
  }

  void close({Offset? into}) {
    isLeaving = true;
    outer.close(into: into);
    for (final hole in holes) {
      hole.close();
    }
  }
}

/// The room one shape has in the line, and what is in it.
class _Room {
  _Room(this.owner);

  /// The shape it is of.
  int owner;
  final bodies = <_Body>[];

  /// Where it begins, how wide it is, and how large its shape is in it, from 0
  /// to 1; how fast those change, and where they go.
  final now = Float64List(4), speed = Float64List(4), to = Float64List(4);

  /// How high its shape has its middle, from which it grows.
  double middle = 0;

  /// The shape that stands in it, or null where it flows.
  Figure? still;

  /// The shape it has, or gets.
  Figure? shape;

  Offset get at => Offset(now[0], now[1]);
  double get wide => now[2];
  double get size => now[3];

  void put(Offset at, double wide, double size) {
    aim(at, wide, size);
    now.setAll(0, to);
  }

  void aim(Offset at, double wide, double size) => to
    ..[0] = at.dx
    ..[1] = at.dy
    ..[2] = wide
    ..[3] = size;

  /// How much of it is there. It is never seen as a speck.
  double get share => _smooth((size - .15) / .4);

  void step(double d, double go, double stiff, double damp) {
    for (var i = 0; i < 4; i++) {
      speed[i] += ((to[i] - now[i]) * stiff * go - speed[i] * damp) * d;
      now[i] += speed[i] * d;
    }
  }
}

/// Begins a layer that has room for the whole of [all].
///
/// Flutter makes a layer only as large as what is drawn in it says it is.
/// Letters that the system fits to the pixels, as on Android and Linux, can be
/// two pixels higher than they say, and a layer of their own cuts them off.
void saveWhole(Canvas canvas, Rect all, Paint paint) => canvas
  ..saveLayer(all, paint)
  ..drawRect(all, Paint()..blendMode = BlendMode.clear);

/// Shapes that flow into other shapes, each in a room of its own.
///
/// The rooms go from where they were to where they will be all at once, so that no
/// shape ever runs over its neighbour.
class ShapeFlow {
  /// For shapes about as high as [unit].
  ShapeFlow(this.unit);

  /// How high the shapes are, as a font size is.
  final double unit;

  /// Whether the outlines can flow into one another.
  static bool canPair(
    List<Placed>? from,
    List<Placed> to,
    ShapeFlow? moving, {
    List<int?>? becomes,
  }) {
    bool tooMuch(Placed shape) => shape.figure == Figure.untraced;
    if (to.any(tooMuch) || from != null && from.any(tooMuch)) return false;
    // A change can catch pieces still on their way into each other.
    if (moving == null) return true;
    // Lines on their way have to turn round within one frame. Twelve are a price whose digits all change.
    var left = 12;
    for (final room in moving._rooms) {
      if (room.owner < 0) continue;
      var lines = 0, bodies = 0;
      for (final body in room.bodies) {
        lines += 1 + body.holes.length;
        if (lines > Figure.mostLines) return false;
        if (body.outer.ring != null) bodies++;
      }
      final i = becomes?[room.owner];
      if (i == null || identical(room.shape, to[i].figure)) continue;
      final pieces = to[i].figure.pieces;
      if (bodies == 0 || pieces.isEmpty) continue;
      // Count the side with more pieces. Each of them may need a way.
      if (bodies > pieces.length) {
        left -= lines;
      } else {
        final ends = pieces.fold<int>(
          0,
          (n, piece) => n + 1 + piece.holes.length,
        );
        left -= bodies == pieces.length ? math.min(lines, ends) : ends;
      }
      if (left < 0) return false;
    }
    return true;
  }

  /// How many pairs of pieces were considered.
  @visibleForTesting
  static int candidates = 0;

  /// How many parts still move or stand in the line.
  @visibleForTesting
  int get roomCount => _rooms.length;

  final _rooms = <_Room>[];
  double _waited = 10;

  // How far all of it still had to go as it was sent, and has now: on the average
  // of its places, in the size of the shapes. It only grows less.
  double _far = 0, _left = 0;

  /// How much of the way is left, from 1 to 0.
  double get way => _far == 0 ? 0 : _left / _far;

  /// How far the shapes at rest have come into the place of the flow, from 0 to 1:
  /// in the last part of the way, by what is left of it. Over the longest ways
  /// later, or both would be seen beside each other.
  double get rest {
    if (_far == 0) return 1;
    final from = math.min(_far * .34, .05);
    final gone = ((from - _left) / (from * .97)).clamp(0.0, 1.0);
    return gone * gone * gone;
  }

  // How near the end it is, from 0 to 1. It is held back more and more then, so that
  // nothing goes past its place.
  double get _calm => _smooth((.5 - way) / .4);

  double _measure() {
    var sum = 0.0, count = 0;
    for (final room in _flowing) {
      final dx = room.now[0] - room.to[0], dy = room.now[1] - room.to[1];
      final off =
          math.sqrt(dx * dx + dy * dy) +
          (room.now[3] - room.to[3]).abs() * unit * .3;
      for (final body in room.bodies) {
        for (final line in body.lines) {
          // What closes is gone before the end.
          if (line.ring == null) continue;
          sum += (line._left + off) * line.length;
          count += line.length;
        }
      }
    }
    return count == 0 ? 0 : sum / count / unit;
  }

  Iterable<_Room> get _flowing => _rooms.where((room) => room.still == null);

  Iterable<_Body> get _bodies => _flowing.expand((room) => room.bodies);

  /// The shapes that are the same before and after, by their number, and how far
  /// each is from its place. They are not in the flow, and [draw] leaves them out:
  /// whoever shows them moves the picture they have at rest.
  List<(int, Offset)> get stills => [
    for (final room in _rooms)
      if (room.still case final shape? when shape.pieces.isNotEmpty)
        (
          room.owner,
          Offset(room.now[0] - room.to[0], room.now[1] - room.to[1]),
        ),
  ];

  /// Where the flow is, and where it goes.
  Rect get bounds {
    var left = double.infinity, top = double.infinity;
    var right = -double.infinity, low = -double.infinity;
    for (final room in _flowing) {
      for (final body in room.bodies) {
        for (final (line, place, size) in [
          (body.outer.at, room.now, room.size),
          (body.outer.to, room.to, 1.0),
        ]) {
          final down = place[1] + room.middle * (1 - size);
          for (var i = 0; i < line.length; i += 2) {
            final x = place[0] + line[i] * size, y = down + line[i + 1] * size;
            left = math.min(left, x);
            right = math.max(right, x);
            top = math.min(top, y);
            low = math.max(low, y);
          }
        }
      }
    }
    return left > right ? Rect.zero : Rect.fromLTRB(left, top, right, low);
  }

  // How much it moves.
  double _energy = 0;

  /// Whether it is there, and stands still.
  bool get isSettled => _isSettled;
  bool _isSettled = true;
  bool _interrupted = false;

  /// Shows [shapes] at once.
  void put(List<Placed> shapes) {
    _rooms.clear();
    for (final (i, shape) in shapes.indexed) {
      _rooms.add(
        _full(i, shape)
          ..put(shape.at, shape.wide, 1)
          ..still = shape.figure,
      );
    }
    _energy = _far = _left = 0;
    _isSettled = true;
  }

  // A room with all of [shape] in it.
  _Room _full(int owner, Placed shape) {
    final room = _Room(owner)
      ..middle = _middleOf(shape)
      ..shape = shape.figure;
    for (final piece in shape.figure.pieces) {
      room.bodies.add(_Body(unit)..put(piece, Offset.zero, shape.size));
    }
    return room;
  }

  // How high the middle of [shape] is, from its own place.
  static double _middleOf(Placed shape) {
    final pieces = shape.figure.pieces;
    if (pieces.isEmpty) return 0;
    var low = double.infinity, high = -double.infinity;
    for (final piece in pieces) {
      final line = piece.outer.places;
      for (var i = 1; i < line.length; i += 2) {
        low = math.min(low, line[i]);
        high = math.max(high, line[i]);
      }
    }
    return (low + high) / 2 * shape.size;
  }

  /// Sends them to [shapes], from wherever they are at the moment.
  ///
  /// [becomes] has for each of the shapes there are now the one it becomes, or
  /// null for one that goes. What goes closes where it is, what comes opens where
  /// it belongs, and the others make room.
  void aim(List<Placed> shapes, List<int?> becomes) {
    for (final match in turns(shapes, becomes)) {
      match();
    }
  }

  /// As [aim], one line after another. Each has to be done before the next is asked for, and the flow isn't to be shown before the last.
  Iterable<void Function()> turns(
    List<Placed> shapes,
    List<int?> becomes,
  ) sync* {
    _interrupted = !_isSettled;
    _waited = -.03;
    final order = [..._rooms.where((room) => room.to[3] == 1)];
    int? next(_Room room) =>
        room.owner < becomes.length ? becomes[room.owner] : null;
    final stays = {
      for (final room in order)
        if (next(room) case final i?) i: room,
    };
    // Before any of them is sent on its way: a new one opens at the end of the
    // one before it.
    final comes = <_Room>[];
    (int, _Room)? before;
    for (final (i, shape) in shapes.indexed) {
      if (stays[i] case final near?) {
        before = (i, near);
        continue;
      }
      final room = _full(i, shape);
      final after = before == null ? order.firstOrNull : null;
      if (before case (final k, final near) when _isBeside(shapes[k], shape)) {
        final isRight = shape.at.dx >= shapes[k].at.dx;
        room
          ..now[0] = near.now[0] + (isRight ? near.wide : 0)
          ..now[1] = near.now[1]
          ..speed[0] = near.speed[0] + (isRight ? near.speed[2] : 0);
      } else if (after != null &&
          (after.now[1] - shape.at.dy).abs() < unit / 2) {
        // The first of them, at the start of the line.
        final isLeft = shapes.length < 2 || shape.at.dx <= shapes.last.at.dx;
        room
          ..now[0] = after.now[0] + (isLeft ? 0 : after.wide)
          ..now[1] = after.now[1]
          ..speed[0] = after.speed[0] + (isLeft ? 0 : after.speed[2]);
      } else {
        room
          ..now[0] = shape.at.dx + shape.wide / 2
          ..now[1] = shape.at.dy;
      }
      room.aim(shape.at, shape.wide, 1);
      comes.add(room);
    }
    // One that goes closes at the start of the one after it.
    (_Room, Placed)? after;
    for (final room in order.reversed) {
      if (next(room) case final i?) {
        after = (room, shapes[i]);
        continue;
      }
      if (after case (final near, final shape)
          when (near.now[1] - room.now[1]).abs() < unit / 2) {
        final isLeft = room.now[0] <= near.now[0];
        room.aim(shape.at + Offset(isLeft ? 0 : shape.wide, 0), 0, 0);
      } else if (shapes.lastOrNull case final shape?) {
        // The last of them, at the end of the line.
        final isRight = order.length < 2 || room.now[0] >= order.first.now[0];
        room.aim(shape.at + Offset(isRight ? shape.wide : 0, 0), 0, 0);
      } else {
        room.aim(room.at + Offset(room.wide / 2, 0), 0, 0);
      }
      room.owner = -1;
      room.still = null;
    }
    for (final MapEntry(key: i, value: room) in stays.entries) {
      final shape = shapes[i];
      // What is the same after it as before takes no part in it, and only moves.
      if (identical(room.still ?? _arrived(room), shape.figure)) {
        room
          ..owner = i
          ..still = shape.figure
          ..aim(shape.at, shape.wide, 1);
        continue;
      }
      room.still = null;
      // One that was on its way into another goes along again. Left alone, it would
      // lie over the new shape as the old one until all is at rest.
      final own = [
        for (final body in room.bodies)
          if (body.outer.ring != null) body..isLeaving = false,
      ];
      if (own.isEmpty || shape.figure.pieces.isEmpty) {
        // To or from a space.
        if (own.isNotEmpty) {
          final old = _Room(-1)
            ..bodies.addAll(room.bodies)
            ..middle = room.middle
            ..now.setAll(0, room.now)
            ..speed.setAll(0, room.speed)
            ..aim(shape.at, 0, 0);
          _rooms.add(old);
        }
        room.bodies.clear();
        if (shape.figure.pieces.isNotEmpty) {
          room.bodies.addAll(_full(i, shape).bodies);
          room
            ..now[3] = 0
            ..speed[3] = 0;
        }
      } else {
        yield* _share(room.bodies, own, (
          figure: shape.figure,
          at: Offset.zero,
          size: shape.size,
          wide: shape.wide,
        ));
      }
      room
        ..owner = i
        ..shape = shape.figure
        ..middle = _middleOf(shape)
        ..aim(shape.at, shape.wide, 1);
    }
    _rooms.addAll(comes);
    _far = _left = _measure();
    _isSettled = false;
  }

  // The shape in [room] if that has come to rest before the others, and lies down
  // there for good.
  Figure? _arrived(_Room room) {
    final shape = room.shape;
    if (shape == null || (room.now[3] - 1).abs() > .002) return null;
    for (final body in room.bodies) {
      if (body.isLeaving) return null;
      for (final line in body.lines) {
        if (line.ring == null || line._left > unit * .002) return null;
      }
    }
    _lie(room);
    return shape;
  }

  bool _isBeside(Placed a, Placed b) => (a.at.dy - b.at.dy).abs() < unit / 2;

  static T _least<T>(Iterable<T> of, double Function(T) by) {
    var least = double.infinity;
    late T found;
    for (final one in of) {
      final now = by(one);
      if (now < least) (least, found) = (now, one);
    }
    return found;
  }

  static Offset _place(Piece piece, Placed shape) =>
      shape.at +
      Offset(piece.outer.middle.$1, piece.outer.middle.$2) * shape.size;

  // One that is much smaller than another is a drop of it, and doesn't become the
  // whole of it or come out of that.
  static bool _isDrop(double area, double of) => area.abs() < of.abs() * .4;

  // [body] becomes the same as [piece], and is that then.
  Iterable<void Function()> _join(_Body body, Piece piece, Placed shape) sync* {
    final size = shape.size;
    if (_isDrop(body.outer.area, piece.outer.area * size * size)) {
      final line = piece.outer.places;
      body.close(
        into: _within(body.outer.middle, [
          for (var i = 0; i < line.length; i += 8)
            shape.at + Offset(line[i], line[i + 1]) * size,
        ]),
      );
    } else {
      body.isLeaving = true;
      yield* body.send(piece, shape.at, size);
    }
  }

  // The place on a line that is the nearest to [from], and a bit into it.
  Offset _within(Offset from, List<Offset> line) {
    final near = _least(line, (place) => (place - from).distance);
    final off = near - from, far = math.max(off.distance, 1e-9);
    return near + off / far * unit * .05;
  }

  // The pieces of one shape become those of another: each the one that is nearest
  // and most like it, as both shapes lie on each other.
  Iterable<void Function()> _share(
    List<_Body> all,
    List<_Body> own,
    Placed shape,
  ) sync* {
    final pieces = [...shape.figure.pieces];
    Rect? from, to;
    Rect box(Float64List line) {
      var found = Rect.fromLTWH(line[0], line[1], 0, 0);
      for (var i = 2; i < line.length; i += 2) {
        found = found.expandToInclude(
          Rect.fromLTWH(line[i], line[i + 1], 0, 0),
        );
      }
      return found;
    }

    for (final body in own) {
      final one = box(body.outer.at);
      from = from?.expandToInclude(one) ?? one;
    }
    for (final piece in pieces) {
      final one = box(piece.outer.places);
      to = to?.expandToInclude(one) ?? one;
    }
    (double, double, double) seen(Float64List line, Rect whole) {
      final one = box(line), size = math.max(whole.longestSide, 1e-9);
      return (
        (one.center.dx - whole.center.dx) / size,
        (one.center.dy - whole.center.dy) / size,
        math.sqrt(areaOf(line).abs()) / size,
      );
    }

    final bodies = [for (final body in own) (body, seen(body.outer.at, from!))];
    final goals = [
      for (final piece in pieces) (piece, seen(piece.outer.places, to!)),
    ];
    double apart((double, double, double) a, (double, double, double) b) {
      final dx = a.$1 - b.$1, dy = a.$2 - b.$2;
      return math.sqrt(dx * dx + dy * dy) + .7 * (a.$3 - b.$3).abs();
    }

    final ways = [
      for (final body in bodies)
        for (final goal in goals)
          (
            identical(body.$1.outer.ring, goal.$1.outer)
                ? -1.0
                : apart(body.$2, goal.$2),
            body.$1,
            goal.$1,
          ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    assert(() {
      candidates += ways.length;
      return true;
    }());
    final sent = <_Body>{}, taken = <Piece>{}, was = <Piece, _Body>{};
    for (final (_, body, piece) in ways) {
      if (sent.contains(body) || taken.contains(piece)) continue;
      sent.add(body);
      taken.add(piece);
      was[piece] = body;
    }
    // A missing one comes out of the nearest one, as it is before that sets out.
    for (final (_, body, piece) in ways) {
      if (taken.contains(piece)) continue;
      taken.add(piece);
      final size = shape.size;
      if (_isDrop(piece.outer.area * size * size, body.outer.area)) {
        final line = body.outer.at;
        final drop = _Body(unit)
          ..come(
            piece,
            shape.at,
            size,
            from: _within(_place(piece, shape), [
              for (var i = 0; i < line.length; i += 2)
                Offset(line[i], line[i + 1]),
            ]),
          );
        all.add(drop);
        sent.add(drop);
        continue;
      }
      final copy = body.copy();
      all.add(copy);
      sent.add(copy);
      was[piece] = copy;
    }
    for (final MapEntry(key: piece, value: body) in was.entries) {
      yield* body.send(piece, shape.at, shape.size);
    }
    // One too many goes into the nearest.
    for (final (_, body, piece) in ways) {
      if (!sent.add(body)) continue;
      yield* _join(body, piece, shape);
    }
  }

  /// Moves on by [dt] seconds.
  void step(double dt) {
    const steps = 4;
    final d = dt / steps;
    for (var n = 0; n < steps; n++) {
      _waited += d;
      final go = _smooth(_waited / .16), calm = _calm;
      final stiff = 190 + 10 * calm, damp = 23 + 7 * calm;
      for (final room in _rooms) {
        room.step(d, go, stiff, damp);
        if (room.still != null) continue;
        for (final body in room.bodies) {
          body.outer.step(d, stiff, damp);
          for (final hole in body.holes) {
            hole.isOpen
                ? hole.line.step(d, stiff, damp)
                : hole.line.step(d, 260, math.max(30, damp));
          }
        }
      }
      _left = math.min(_left, _measure());
    }
    var speed = 0.0, off = 0.0, count = 0;
    void add(double x, double y, double fast) {
      speed += fast;
      off = math.max(off, x * x + y * y);
      count++;
    }

    var isThere = true;
    for (final room in _rooms) {
      if (room.still != null) {
        // Nobody sees less than this.
        for (final c in const [0, 1]) {
          isThere =
              isThere &&
              (room.now[c] - room.to[c]).abs() < unit * 3e-4 &&
              room.speed[c].abs() < unit * .01;
        }
        continue;
      }
      room.bodies.removeWhere(
        (body) =>
            body.outer.ring == null &&
            body.outer.area.abs() < unit * unit * 2e-4,
      );
      for (final c in const [0, 1]) {
        add(room.now[c] - room.to[c], 0, room.speed[c].abs());
      }
      add((room.now[3] - room.to[3]) * unit, 0, room.speed[3].abs() * unit);
      for (final body in room.bodies) {
        body.holes.removeWhere((hole) => !hole.isOpen && hole.share == 0);
        for (final line in body.lines) {
          final at = line.at, to = line.to, fast = line.speed;
          for (var i = 0; i < at.length; i += 2) {
            add(
              at[i] - to[i],
              at[i + 1] - to[i + 1],
              math.sqrt(fast[i] * fast[i] + fast[i + 1] * fast[i + 1]),
            );
          }
        }
      }
    }
    if (count > 0) speed /= unit * count;
    _energy += (speed - _energy) * (1 - math.exp(-dt * 12));
    _isSettled = rest == 1 && isThere;
    if (_isSettled) {
      _rest();
    } else if (_interrupted) {
      // In a single change even the last part of a departure sets the pace.
      // A flow sent on again may never come to rest.
      _rooms.removeWhere((room) => room.to[3] == 0 && room.share == 0);
    }
  }

  void _rest() {
    _rooms.removeWhere((room) => room.to[3] == 0);
    for (final room in _rooms) {
      room
        ..now.setAll(0, room.to)
        ..speed.fillRange(0, 4, 0);
      if (room.still == null) _lie(room);
      room.still = room.shape;
    }
  }

  void _lie(_Room room) {
    room.bodies.removeWhere((body) => body.isLeaving);
    for (final body in room.bodies) {
      for (final line in body.lines) {
        line.rest();
      }
    }
  }

  /// How often the lines cross themselves at the moment, where that shows.
  @visibleForTesting
  int get crossings => [
    for (final body in _bodies)
      for (final line in body.lines)
        ways.crossingsOf(line.shown, math.max(line.length ~/ 18, 5)),
  ].fold(0, (a, b) => a + b);

  /// How much of a liquid it is at the moment, from 0 to 1.
  double get loose => (_energy * .5).clamp(0.0, 1.0) * (1 - rest);

  /// Draws it as it is seen: in the place of the flow more and more of the shapes
  /// at rest, which [still] draws within [all].
  void drawInto(Canvas canvas, Rect all, void Function(Canvas canvas) still) {
    final rest = this.rest;
    if (rest < 1) draw(canvas, unit * .034 * loose);
    if (rest == 0) return;
    canvas
      ..saveLayer(
        all,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, rest)
          ..blendMode = BlendMode.dstOut,
      )
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..restore();
    saveWhole(
      canvas,
      all,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, rest)
        ..blendMode = BlendMode.plus,
    );
    still(canvas);
    canvas.restore();
  }

  /// Draws what flows, [grow] wider all round. At rest that is all of it.
  void draw(Canvas canvas, double grow) {
    for (final room in _isSettled ? _rooms : _flowing) {
      final size = room.size, share = room.share;
      if (share == 0 || room.bodies.isEmpty) continue;
      canvas
        ..save()
        ..translate(room.now[0], room.now[1] + room.middle * (1 - size))
        ..scale(size);
      if (share < 1) {
        canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, share));
      }
      _drawAll(canvas, room.bodies, grow);
      if (share < 1) canvas.restore();
      canvas.restore();
    }
  }

  void _drawAll(Canvas canvas, List<_Body> bodies, double grow) {
    const white = Color(0xFFFFFFFF);
    final fill = Paint()..color = white;
    final edge = Paint()
      ..color = white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = grow;
    // Holes are painted out, not cut out of the path: Path.combine leaves some of
    // them closed in the browser.
    for (final body in bodies) {
      final outer = body.outer.curve;
      final holes = [
        for (final hole in body.holes)
          if (hole.share case final share when share > 0)
            (hole.line.curve, share),
      ];
      if (holes.isNotEmpty) {
        canvas.saveLayer(outer.getBounds().inflate(grow + 2), Paint());
      }
      canvas.drawPath(outer, fill);
      if (grow > .1) canvas.drawPath(outer, edge);
      for (final (lake, share) in body.outer.lakes(grow)) {
        canvas.drawPath(
          lake,
          Paint()..color = Color.fromRGBO(255, 255, 255, share),
        );
      }
      if (holes.isEmpty) continue;
      for (final (hole, open) in holes) {
        canvas.drawPath(
          hole,
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, open)
            ..blendMode = BlendMode.dstOut,
        );
      }
      if (grow > .1) {
        // Only within the piece: a hole may reach its edge for a moment.
        canvas
          ..save()
          ..clipPath(outer);
        for (final (hole, open) in holes) {
          if (open == 1) canvas.drawPath(hole, edge);
        }
        canvas.restore();
      }
      canvas.restore();
    }
  }
}

enum _Kind { digit, letter, other }

final _number = RegExp(r'^\p{Nd}', unicode: true);
final _letter = RegExp(r'^\p{L}', unicode: true);

_Kind _kindOf(String part) => _number.hasMatch(part)
    ? _Kind.digit
    : _letter.hasMatch(part)
    ? _Kind.letter
    : _Kind.other;

/// Which part of a new text each part of the text before becomes; null for one
/// that goes.
///
/// A part that stays the same stays, and the rest goes by the end, as in a number
/// that gets one more digit at its start. A word that only gets longer stays at its
/// start.
List<int?> pairParts(List<String> from, List<String> to) {
  var same = 0;
  while (same < from.length &&
      same < to.length &&
      from[same] == to[same] &&
      _kindOf(from[same]) != _Kind.digit) {
    same++;
  }
  // What stays at the end stays in any case, and a long text needs no more looking.
  var n = from.length, m = to.length;
  while (n > same && m > same && from[n - 1] == to[m - 1]) {
    n--;
    m--;
  }
  return [
    for (var i = 0; i < same; i++) i,
    for (final one in _pairRest(from.sublist(same, n), to.sublist(same, m)))
      one == null ? null : one + same,
    for (var i = n; i < from.length; i++) i - n + m,
  ];
}

List<int?> _pairRest(List<String> from, List<String> to) {
  final n = from.length, m = to.length, wide = m + 1;
  const gap = 1.1;
  final was = [for (final one in from) _kindOf(one)];
  final will = [for (final one in to) _kindOf(one)];
  double cost(int i, int j) => from[i] == to[j]
      ? 0
      : was[i] == will[j]
      ? 1
      : 2.4;
  // The least for the first parts of both, so what is one too many is taken from
  // the start where it makes no difference.
  final sums = Float64List((n + 1) * wide);
  for (var i = 0; i <= n; i++) {
    for (var j = 0; j <= m; j++) {
      if (i == 0 || j == 0) {
        sums[i * wide + j] = (i + j) * gap;
        continue;
      }
      sums[i * wide + j] = math.min(
        sums[(i - 1) * wide + j - 1] + cost(i - 1, j - 1),
        math.min(sums[(i - 1) * wide + j], sums[i * wide + j - 1]) + gap,
      );
    }
  }
  final becomes = List<int?>.filled(n, null);
  for (var i = n, j = m; i > 0 && j > 0;) {
    final now = sums[i * wide + j];
    if ((now - sums[(i - 1) * wide + j - 1] - cost(i - 1, j - 1)).abs() <
        1e-9) {
      becomes[--i] = --j;
    } else if ((now - sums[(i - 1) * wide + j] - gap).abs() < 1e-9) {
      i--;
    } else {
      j--;
    }
  }
  return becomes;
}
