// Lacquer's ornament as border: a large surface's frame (its strings and
// the pattern set into them) and a small part's trim (the brass hardware
// on or just inside its rim). Each is laid out once for its size and
// colours and kept as a few ready paths, so a list of patterned parts never
// lays out its patterns again as it scrolls or as a neighbour changes.
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'paint.dart';

// A pattern laid out: each run of marks in one paint, merged into one path,
// in the order they are drawn.
typedef _Laid = List<(Paint, Path)>;

// The few canvas calls a pattern makes, recorded as paths in place of
// drawing: the paths need no disposing, so a cache of them holds nothing a
// test's leak tracking or an app's memory has to give back.
class _Ops {
  final _Laid laid = [];
  Matrix4 _m = Matrix4.identity();
  final List<Matrix4> _saved = [];

  void save() => _saved.add(_m.clone());

  void restore() => _m = _saved.removeLast();

  void transform(Float64List m) =>
      _m = _m.multiplied(Matrix4.fromFloat64List(m));

  void translate(double dx, double dy) => transform(_m4(1, 0, 0, 1, dx, dy));

  void scale(double sx, double sy) => transform(_m4(sx, 0, 0, sy, 0, 0));

  void _add(Path local, Paint paint, {bool stroke = false}) {
    final spec = Paint()
      ..color = paint.color
      ..style = stroke ? PaintingStyle.stroke : paint.style
      ..strokeWidth = paint.strokeWidth
      ..strokeJoin = paint.strokeJoin
      ..strokeCap = paint.strokeCap;
    final placed = local.transform(_m.storage);
    if (laid.isNotEmpty && _same(laid.last.$1, spec)) {
      laid.last.$2.addPath(placed, Offset.zero);
    } else {
      laid.add((spec, Path()..addPath(placed, Offset.zero)));
    }
  }

  static bool _same(Paint a, Paint b) =>
      a.color == b.color &&
      a.style == b.style &&
      a.strokeWidth == b.strokeWidth &&
      a.strokeJoin == b.strokeJoin &&
      a.strokeCap == b.strokeCap;

  void drawPath(Path path, Paint paint) => _add(path, paint);

  void drawRect(Rect rect, Paint paint) => _add(Path()..addRect(rect), paint);

  void drawRRect(RRect rrect, Paint paint) =>
      _add(Path()..addRRect(rrect), paint);

  void drawCircle(Offset c, double radius, Paint paint) =>
      _add(Path()..addOval(Rect.fromCircle(center: c, radius: radius)), paint);

  void drawLine(Offset a, Offset b, Paint paint) => _add(
    Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy),
    paint,
    stroke: true,
  );
}

Float64List _m4(double a, double b, double cc, double d, double x, double y) =>
    Float64List.fromList([a, b, 0, 0, cc, d, 0, 0, 0, 0, 1, 0, x, y, 0, 1]);

/// Patterns kept by what they draw, the least recently used let go.
class _Kept {
  _Kept(this.capacity);

  final int capacity;
  final LinkedHashMap<Object, _Laid> _kept = LinkedHashMap<Object, _Laid>();

  _Laid of(Object key, void Function(_Ops ops) lay) {
    final hit = _kept.remove(key);
    if (hit != null) return _kept[key] = hit;
    final ops = _Ops();
    lay(ops);
    _kept[key] = ops.laid;
    while (_kept.length > capacity) {
      _kept.remove(_kept.keys.first);
    }
    return ops.laid;
  }
}

final _Kept _frames = _Kept(96);
final _Kept _trims = _Kept(256);

void _place(Canvas canvas, Offset at, _Laid laid) {
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  for (final (paint, path) in laid) {
    canvas.drawPath(path, paint);
  }
  canvas.restore();
}

/// The frame's own geometry, for a part that keeps words clear of it.
abstract final class LacquerFrameMetrics {
  /// How far in from the edge a frame's pattern reaches: words stand
  /// further in than this.
  static double reach(LacquerFrame frame) => switch (frame) {
    LacquerFrame.ribbed || LacquerFrame.plain => lacquerStringingInset + 0.5,
    LacquerFrame.chevron ||
    LacquerFrame.pearl ||
    LacquerFrame.meander ||
    LacquerFrame.rope ||
    LacquerFrame.stepped ||
    LacquerFrame.scallop => _chevronInner + 0.5,
  };
}

// Where each frame's inner string runs; the outer one is on the edge.
const double _chevronInner = 8.5;
const double _pearlInner = 8.5;

/// Paints [frame] round [rect], its corners stepped across [cut]: the
/// strings and the pattern set into them, on a face of [fill]. [quiet] is a
/// card repeated in a list (the least of the pattern); with [foot] false
/// the bottom edge is left open (a sheet at the screen's foot).
void lacquerPaintFrame(
  Canvas canvas,
  Rect rect,
  double cut,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  Color? edge,
  bool foot = true,
  bool quiet = false,
  double stroke = 1,
}) {
  final line = edge ?? c.metal;
  final key = (rect.size, cut, foot, quiet, frame, c, fill, line, stroke);
  final laid = _frames.of(
    key,
    (canvas) => _drawFrame(
      canvas,
      Offset.zero & rect.size,
      cut,
      c,
      frame,
      fill: fill,
      line: line,
      foot: foot,
      quiet: quiet,
      stroke: stroke,
    ),
  );
  _place(canvas, rect.topLeft, laid);
}

void _strings(
  _Ops canvas,
  Rect r,
  double cut,
  Color color,
  bool foot,
  List<(double, double)> insetsAndWidths,
) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = color;
  for (final (inset, width) in insetsAndWidths) {
    final at = r.deflate(inset);
    if (at.width <= cut || at.height <= cut) continue;
    canvas.drawPath(
      lacquerDecoPath(
        foot ? at : Rect.fromLTRB(at.left, at.top, at.right, r.bottom),
        cut,
        foot: foot,
        open: !foot,
      ),
      paint..strokeWidth = width,
    );
  }
}

Float64List _m(double a, double b, double cc, double d, Offset o) =>
    Float64List.fromList([
      a,
      b,
      0,
      0,
      cc,
      d,
      0,
      0,
      0,
      0,
      1,
      0,
      o.dx,
      o.dy,
      0,
      1,
    ]);

// The eight places a corner's pattern repeats: each corner, along its
// horizontal and its vertical edge. In each, x runs along the edge away
// from the corner and y runs in from the edge.
Iterable<(Float64List, double)> _runs(Rect r, bool foot) sync* {
  final w = r.width, h = r.height;
  yield (_m(1, 0, 0, 1, r.topLeft), w);
  yield (_m(-1, 0, 0, 1, r.topRight), w);
  yield (_m(0, 1, 1, 0, r.topLeft), h);
  yield (_m(0, 1, -1, 0, r.topRight), h);
  if (foot) {
    yield (_m(1, 0, 0, -1, r.bottomLeft), w);
    yield (_m(-1, 0, 0, -1, r.bottomRight), w);
    yield (_m(0, -1, 1, 0, r.bottomLeft), h);
    yield (_m(0, -1, -1, 0, r.bottomRight), h);
  }
}

// Each edge whole: x runs along it from one corner to the other and y in
// from it; flat is a top or a bottom edge. A pattern laid out from x's
// middle, alike either way, comes out the same on all four.
Iterable<(Float64List, double, bool)> _edges(Rect r, bool foot) sync* {
  yield (_m(1, 0, 0, 1, r.topLeft), r.width, true);
  if (foot) yield (_m(1, 0, 0, -1, r.bottomLeft), r.width, true);
  yield (_m(0, 1, 1, 0, r.topLeft), r.height, false);
  yield (_m(0, 1, -1, 0, r.topRight), r.height, false);
}

// The chevron's keystone, in an edge's own space: a lozenge flush between
// the strings at [x], outlined, with a solid lozenge at its heart.
void _lozengeStone(
  _Ops canvas,
  double x,
  double top,
  double bottom,
  Color line,
  double stroke,
) {
  final at = Offset(x, (top + bottom) / 2);
  final size = Size(16, bottom - top);
  canvas
    ..drawPath(
      lacquerLozengePath(at, Size(size.width - stroke, size.height - stroke)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = line,
    )
    ..drawPath(lacquerLozengePath(at, size * 0.42), Paint()..color = line);
}

// The pearl frame's keystone: a brass tablet flush between the strings,
// three speed lines engraved across it.
void _speedStone(
  _Ops canvas,
  double x,
  double top,
  double bottom,
  Color line,
  Color engraving,
) {
  final tablet = Rect.fromLTRB(x - 10, top, x + 10, bottom);
  canvas.drawRect(tablet, Paint()..color = line);
  final mid = tablet.center.dy, gap = math.min(1.6, tablet.height / 4);
  final cut = Paint()..color = engraving;
  for (final (dy, half) in [(-gap, 6.0), (0.0, 8.0), (gap, 6.0)]) {
    canvas.drawRect(
      Rect.fromLTRB(x - half, mid + dy - 0.4, x + half, mid + dy + 0.4),
      cut,
    );
  }
}

// A zigzag of half-pitch [step] between [top] and [bottom], from [from] out
// to [to] (to the right; the caller mirrors it), starting at the top.
Path _zigzag(double from, double to, double top, double bottom, double step) {
  final path = Path()..moveTo(from, top);
  var x = from, up = true;
  while (x + step <= to) {
    x += step;
    up = !up;
    path.lineTo(x, up ? top : bottom);
  }
  return path;
}

// [frame]'s run between the strings, from its keystone at [cx] out to [to]
// (to the right; the caller mirrors it for the left), between [top] and
// [bottom] held [inset] clear of them. [brass] fills, [fret] strokes.
void _run(
  _Ops canvas,
  LacquerFrame frame,
  double cx,
  double to,
  double top,
  double bottom,
  Paint brass,
  Paint fret, {
  required double inset,
}) {
  final t = top + inset, b = bottom - inset;
  switch (frame) {
    case LacquerFrame.chevron:
      canvas.drawPath(_zigzag(cx + 11, to, t, b, 7), fret);
    case LacquerFrame.pearl:
      _pearls(
        canvas,
        cx + 15,
        to,
        (top + bottom) / 2,
        brass,
        r: inset < 1.2 ? 1.4 : 1.6,
      );
    case LacquerFrame.meander:
      canvas.drawPath(_meander(cx + 12, to, t, b), fret);
    case LacquerFrame.rope:
      canvas.drawPath(_rope(cx + 13, to, t, b), fret);
    case LacquerFrame.stepped:
      canvas.drawPath(_steps(cx + 12, to, t, b), fret);
    case LacquerFrame.scallop:
      canvas.drawPath(_scallops(cx + 13, to, t, b), fret);
    case LacquerFrame.ribbed:
    case LacquerFrame.plain:
      break;
  }
}

// [frame]'s keystone at [x], flush between the strings.
void _stone(
  _Ops canvas,
  LacquerFrame frame,
  double x,
  double top,
  double bottom,
  Color line,
  Color fill,
  double stroke,
) {
  final h = bottom - top, mid = (top + bottom) / 2;
  final solid = Paint()..color = line;
  final outline = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = line;
  switch (frame) {
    case LacquerFrame.chevron:
      _lozengeStone(canvas, x, top, bottom, line, stroke);
    case LacquerFrame.pearl:
      _speedStone(canvas, x, top, bottom, line, fill);
    case LacquerFrame.meander:
      // A square key: an outlined square with a solid square at its heart.
      final s = h - stroke;
      canvas
        ..drawRect(
          Rect.fromCenter(center: Offset(x, mid), width: s + 4, height: s),
          outline,
        )
        ..drawRect(
          Rect.fromCenter(
            center: Offset(x, mid),
            width: s * 0.5,
            height: s * 0.42,
          ),
          solid,
        );
    case LacquerFrame.rope:
      // The knot: a ring with a brass bead in it.
      canvas
        ..drawCircle(Offset(x, mid), (h - stroke) / 2, outline)
        ..drawCircle(Offset(x, mid), h * 0.2, solid)
        ..drawRect(
          Rect.fromLTRB(x - 9, mid - 0.5, x - h / 2 - 1, mid + 0.5),
          solid,
        )
        ..drawRect(
          Rect.fromLTRB(x + h / 2 + 1, mid - 0.5, x + 9, mid + 0.5),
          solid,
        );
    case LacquerFrame.stepped:
      // A ziggurat tablet: three steps up to a flat crown, alike both ways.
      final step = h / 3;
      canvas.drawPath(
        Path()
          ..moveTo(x - 9, bottom)
          ..lineTo(x - 9, bottom - step)
          ..lineTo(x - 6, bottom - step)
          ..lineTo(x - 6, bottom - 2 * step)
          ..lineTo(x - 3, bottom - 2 * step)
          ..lineTo(x - 3, top)
          ..lineTo(x + 3, top)
          ..lineTo(x + 3, bottom - 2 * step)
          ..lineTo(x + 6, bottom - 2 * step)
          ..lineTo(x + 6, bottom - step)
          ..lineTo(x + 9, bottom - step)
          ..lineTo(x + 9, bottom)
          ..close(),
        solid,
      );
    case LacquerFrame.scallop:
      // A fan risen from the lower string, two ribs cut into it.
      final r = h;
      canvas.drawPath(
        Path()
          ..moveTo(x - r, bottom)
          ..arcToPoint(Offset(x + r, bottom), radius: Radius.circular(r))
          ..close(),
        solid,
      );
      final rib = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = fill;
      canvas.drawPath(
        Path()
          ..moveTo(x - r * 0.55, bottom)
          ..arcToPoint(
            Offset(x + r * 0.55, bottom),
            radius: Radius.circular(r * 0.55),
          ),
        rib,
      );
    case LacquerFrame.ribbed:
    case LacquerFrame.plain:
      break;
  }
}

// A running key (Greek meander) from [from] out to [to]: each key rises,
// runs over, turns down and in, and drops back to the lower line, 8 wide.
Path _meander(double from, double to, double top, double bottom) {
  final mid = (top + bottom) / 2;
  final path = Path()..moveTo(from, bottom);
  var x = from;
  while (x + 8 <= to) {
    path
      ..lineTo(x, top)
      ..lineTo(x + 5.5, top)
      ..lineTo(x + 5.5, mid)
      ..lineTo(x + 2.75, mid)
      ..lineTo(x + 2.75, bottom)
      ..lineTo(x + 8, bottom);
    x += 8;
  }
  return path;
}

// A cable: short twists slanting the same way from [from] out to [to], 3
// apart (the caller's mirror turns the left half, so the twists meet at
// the knot).
Path _rope(double from, double to, double top, double bottom) {
  final path = Path();
  final lean = (bottom - top) * 0.6;
  for (var x = from; x + lean <= to; x += 3) {
    path
      ..moveTo(x, bottom)
      ..lineTo(x + lean, top);
  }
  return path;
}

// A stepped fret: the line climbs two steps to a crown and down two, 12 a
// repeat, from [from] out to [to].
Path _steps(double from, double to, double top, double bottom) {
  final step = (bottom - top) / 2;
  final path = Path()..moveTo(from, bottom);
  var x = from;
  while (x + 12 <= to) {
    path
      ..lineTo(x + 1.5, bottom)
      ..lineTo(x + 1.5, bottom - step)
      ..lineTo(x + 3.5, bottom - step)
      ..lineTo(x + 3.5, top)
      ..lineTo(x + 6.5, top)
      ..lineTo(x + 6.5, bottom - step)
      ..lineTo(x + 8.5, bottom - step)
      ..lineTo(x + 8.5, bottom)
      ..lineTo(x + 12, bottom);
    x += 12;
  }
  return path;
}

// Seigaiha's waves as a row of scallops risen from the lower line, each as
// wide as twice the band is tall, from [from] out to [to].
Path _scallops(double from, double to, double top, double bottom) {
  final r = bottom - top;
  final path = Path()..moveTo(from, bottom);
  for (var x = from; x + 2 * r <= to; x += 2 * r) {
    path.arcToPoint(Offset(x + 2 * r, bottom), radius: Radius.circular(r));
  }
  return path;
}

// Pearls and batons from [from] out to [to] (to the right), on [y]: a
// pearl, a baton, a pearl, ending on a pearl.
void _pearls(
  _Ops canvas,
  double from,
  double to,
  double y,
  Paint brass, {
  double r = 1.6,
  double period = 22,
  double bar = 1.5,
}) {
  for (var p = from; p <= to; p += period) {
    canvas.drawCircle(Offset(p, y), r, brass);
    if (p + period <= to) {
      canvas.drawRect(
        Rect.fromLTRB(p + 6, y - bar / 2, p + period - 6, y + bar / 2),
        brass,
      );
    }
  }
}

void _drawFrame(
  _Ops canvas,
  Rect r,
  double cut,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  required Color line,
  required bool foot,
  required bool quiet,
  required double stroke,
}) {
  final outer = 1.5 * stroke;
  switch (frame) {
    case LacquerFrame.plain:
      // The two strings alone.
      _strings(canvas, r, cut, line, foot, [
        (outer / 2, outer),
        (lacquerStringingInset, stroke),
      ]);
    case LacquerFrame.ribbed:
      const gap = lacquerStringingInset;
      _strings(canvas, r, cut, line, foot, [(outer / 2, outer), (gap, stroke)]);
      // Three crosscuts (two on a quiet card) at 5 centres either side of
      // each corner, where both strings run straight.
      final cuts = Paint()..color = line;
      final n = quiet ? 2 : 3;
      for (final (m, length) in _runs(r, foot)) {
        final start = gap + cut + 3;
        if (start + 5 * n > length / 2) continue;
        canvas
          ..save()
          ..transform(m);
        for (var k = 0; k < n; k++) {
          final x = (start + 5 * k).roundToDouble();
          canvas.drawRect(Rect.fromLTRB(x, outer, x + stroke, gap), cuts);
        }
        canvas.restore();
      }
    case LacquerFrame.chevron:
    case LacquerFrame.pearl:
    case LacquerFrame.meander:
    case LacquerFrame.rope:
    case LacquerFrame.stepped:
    case LacquerFrame.scallop:
      final inner = frame == LacquerFrame.pearl ? _pearlInner : _chevronInner;
      _strings(canvas, r, cut, line, foot, [
        (outer / 2, outer),
        (inner, stroke),
      ]);
      final top = outer, bottom = inner - stroke / 2;
      final brass = Paint()..color = line;
      final fret = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.miter
        ..color = line;
      for (final (m, length, flat) in _edges(r, foot)) {
        final cx = length / 2;
        // Words run beside the long sides: they keep their strings plain
        // but for the keystone; the run is on the top and the bottom only,
        // and only on a card that stands alone.
        final end = length - (inner + cut + 4);
        canvas
          ..save()
          ..transform(m);
        if (flat && !quiet) {
          for (final s in [1.0, -1.0]) {
            canvas.save();
            if (s < 0) {
              canvas
                ..translate(length, 0)
                ..scale(-1, 1);
            }
            _run(canvas, frame, cx, end, top, bottom, brass, fret, inset: 1.2);
            canvas.restore();
          }
        }
        _stone(canvas, frame, cx, top, bottom, line, fill, stroke);
        canvas.restore();
      }
  }
}

/// Paints [frame]'s band across [band] (under an app bar): its strings and
/// its pattern at the centre, running clean to both ends (the band spans
/// its pane, so its ends meet the pane's edges, never a fade).
void lacquerPaintFrameBand(
  Canvas canvas,
  Rect band,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
}) {
  final key = ('band', band.size, c, frame, fill);
  final laid = _frames.of(
    key,
    (canvas) => _drawBand(canvas, Offset.zero & band.size, c, frame, fill),
  );
  // Laid out once, placed as it is.
  _place(canvas, band.topLeft, laid);
}

void _drawBand(
  _Ops canvas,
  Rect b,
  LacquerColors c,
  LacquerFrame frame,
  Color fill,
) {
  final line = Paint()..color = c.metal;
  final cx = b.center.dx.roundToDouble();
  switch (frame) {
    case LacquerFrame.plain:
      // The two strings alone, end to end.
      canvas
        ..drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, b.top + 2.5), line)
        ..drawRect(
          Rect.fromLTRB(b.left, b.bottom - 2, b.right, b.bottom - 1),
          line,
        );
    case LacquerFrame.ribbed:
      canvas
        ..drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, b.top + 2.5), line)
        ..drawRect(
          Rect.fromLTRB(b.left, b.bottom - 2, b.right, b.bottom - 1),
          line,
        );
      for (final dx in [-5.0, 0.0, 5.0]) {
        canvas.drawRect(
          Rect.fromLTRB(cx + dx, b.top + 2.5, cx + dx + 1, b.bottom - 2),
          line,
        );
      }
    case LacquerFrame.chevron:
    case LacquerFrame.pearl:
    case LacquerFrame.meander:
    case LacquerFrame.rope:
    case LacquerFrame.stepped:
    case LacquerFrame.scallop:
      final top = b.top + 2.5, bottom = b.bottom - 2;
      final fret = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.miter
        ..color = c.metal;
      canvas
        ..drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, top), line)
        ..drawRect(Rect.fromLTRB(b.left, bottom, b.right, b.bottom - 1), line);
      for (final s in [1.0, -1.0]) {
        canvas.save();
        if (s < 0) {
          canvas
            ..translate(2 * cx, 0)
            ..scale(-1, 1);
        }
        _run(canvas, frame, cx, b.right, top, bottom, line, fret, inset: 1);
        canvas.restore();
      }
      _stone(canvas, frame, cx, top, bottom, c.metal, fill, 1);
  }
}

/// The outline a small part's trim follows, and so the trim it takes: one
/// family of brass hardware (Ruhlmann's corner mounts, a Cartier bezel's
/// filet, pins and ticks), set on or just inside an outline that stays the
/// part's own, never stepped.
enum LacquerTrimShape {
  /// A rectangle at a hair's radius (a button, a plate): a filet, its
  /// corners bevelled, 3.5 in; rich, a stud on it at each edge's middle.
  filet,

  /// A rectangle (a field, a menu, a toast): an équerre at each corner;
  /// rich, heavier, with an open filet between them.
  brackets,

  /// A rectangle (a chip, a segment, a checkbox): a pin at each corner;
  /// rich, a hairline strung between them along the top and the bottom.
  pins,

  /// A disc (a radio): a tick at each cardinal point inside the bezel;
  /// rich, an inner ring.
  circle,

  /// A capsule (a switch's track): a clasp of two ticks at 12 and at 6;
  /// rich, an inner filet.
  capsule,

  /// Only a top and a bottom edge (a list row): a hairline on each, a
  /// lozenge finial at either end; rich, a lozenge at each one's middle.
  rules,

  /// A plaque open at its foot (the chosen tab): a filet arch over it;
  /// rich, a stud at the middle of each of its three sides.
  arch,
}

/// Paints [level]'s trim for [shape] inside [rect] in [line] (nothing for
/// [LacquerTrim.none]). [radius] is the part's own corner; the outline
/// stays the part's.
void lacquerPaintTrim(
  Canvas canvas,
  Rect rect,
  LacquerTrim level,
  Color line, {
  LacquerTrimShape shape = LacquerTrimShape.filet,
  double radius = 2,
  double stroke = 1,
}) {
  if (level == LacquerTrim.none ||
      line.a <= 0.01 ||
      rect.width < 12 ||
      rect.height < 12) {
    return;
  }
  final key = (rect.size, level, shape, line, radius, stroke);
  final laid = _trims.of(
    key,
    (canvas) => _drawTrim(
      canvas,
      Offset.zero & rect.size,
      level,
      line,
      shape,
      radius,
      stroke,
    ),
  );
  _place(canvas, rect.topLeft, laid);
}

void _drawTrim(
  _Ops canvas,
  Rect r,
  LacquerTrim level,
  Color line,
  LacquerTrimShape shape,
  double radius,
  double stroke,
) {
  final rich = level == LacquerTrim.rich;
  final brass = Paint()..color = line;
  final string = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = line;
  void stud(Offset at, [double s = 3.5]) =>
      canvas.drawPath(lacquerLozengePath(at, Size(s, s)), brass);
  // A rectangle [i] in, its corners bevelled across [bevel]; [open] leaves
  // its foot off (an arch).
  Path filet(double i, double bevel, {bool open = false}) {
    final f = r.deflate(i);
    final p = Path();
    if (open) {
      p
        ..moveTo(f.left, r.bottom)
        ..lineTo(f.left, f.top + bevel);
    } else {
      p.moveTo(f.left, f.top + bevel);
    }
    p
      ..lineTo(f.left + bevel, f.top)
      ..lineTo(f.right - bevel, f.top)
      ..lineTo(f.right, f.top + bevel);
    if (open) {
      p.lineTo(f.right, r.bottom);
    } else {
      p
        ..lineTo(f.right, f.bottom - bevel)
        ..lineTo(f.right - bevel, f.bottom)
        ..lineTo(f.left + bevel, f.bottom)
        ..lineTo(f.left, f.bottom - bevel)
        ..close();
    }
    return p;
  }

  final w = r.width, h = r.height;
  switch (shape) {
    case LacquerTrimShape.filet:
      const i = 3.5;
      canvas.drawPath(filet(i, 2.5), string);
      if (rich) {
        stud(Offset(r.left + i, r.center.dy));
        stud(Offset(r.right - i, r.center.dy));
        if (h >= 36) {
          stud(Offset(r.center.dx, r.top + i));
          stud(Offset(r.center.dx, r.bottom - i));
        }
      }
    case LacquerTrimShape.brackets:
      const i = 3.0;
      final weight = rich ? 1.5 * stroke : stroke;
      final arm = math.min(rich ? 7.0 : 5.0, r.shortestSide * 0.24);
      for (final (x, sx) in [(r.left + i, 1.0), (r.right - i, -1.0)]) {
        for (final (y, sy) in [(r.top + i, 1.0), (r.bottom - i, -1.0)]) {
          canvas
            ..drawRect(
              Rect.fromPoints(
                Offset(x, y),
                Offset(x + sx * arm, y + sy * weight),
              ),
              brass,
            )
            ..drawRect(
              Rect.fromPoints(
                Offset(x, y),
                Offset(x + sx * weight, y + sy * arm),
              ),
              brass,
            );
        }
      }
      if (rich) {
        // The open filet: a hairline along each side between the
        // équerres, clear of them by three.
        final f = r.deflate(i + 0.5);
        final reach = i + arm + 3;
        final hairline = Paint()
          ..strokeWidth = stroke
          ..color = line;
        if (w - 2 * reach >= 6) {
          canvas
            ..drawLine(
              Offset(r.left + reach, f.top),
              Offset(r.right - reach, f.top),
              hairline,
            )
            ..drawLine(
              Offset(r.left + reach, f.bottom),
              Offset(r.right - reach, f.bottom),
              hairline,
            );
        }
        if (h - 2 * reach >= 6) {
          canvas
            ..drawLine(
              Offset(f.left, r.top + reach),
              Offset(f.left, r.bottom - reach),
              hairline,
            )
            ..drawLine(
              Offset(f.right, r.top + reach),
              Offset(f.right, r.bottom - reach),
              hairline,
            );
        }
      }
    case LacquerTrimShape.pins:
      final s = rich ? 3.0 : 2.0;
      const i = 3.0;
      for (final x in [r.left + i, r.right - i - s]) {
        for (final y in [r.top + i, r.bottom - i - s]) {
          canvas.drawRect(Rect.fromLTWH(x, y, s, s), brass);
        }
      }
      if (rich && w - 2 * (i + s + 2) >= 6) {
        // A hairline strung from pin to pin along the top and the bottom,
        // open at the sides: never a closed ring, which focus might be
        // taken for.
        final hairline = Paint()
          ..strokeWidth = stroke
          ..color = line;
        for (final y in [r.top + i + s / 2, r.bottom - i - s / 2]) {
          canvas.drawLine(
            Offset(r.left + i + s + 2, y),
            Offset(r.right - i - s - 2, y),
            hairline,
          );
        }
      }
    case LacquerTrimShape.circle:
      final o = r.center, rad = r.shortestSide / 2;
      final tick = Paint()
        ..strokeWidth = stroke
        ..color = line;
      for (var k = 0; k < 4; k++) {
        final d = Offset.fromDirection(k * math.pi / 2);
        canvas.drawLine(o + d * (rad - 1.5), o + d * (rad - 4), tick);
      }
      if (rich) {
        canvas.drawCircle(
          o,
          rad - 5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.75 * stroke
            ..color = line,
        );
      }
    case LacquerTrimShape.capsule:
      final cx = r.center.dx.roundToDouble();
      for (final dx in [-3.0, 2.0]) {
        canvas
          ..drawRect(Rect.fromLTWH(cx + dx, r.top + 2, stroke, 3), brass)
          ..drawRect(Rect.fromLTWH(cx + dx, r.bottom - 5, stroke, 3), brass);
      }
      if (rich) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(5.5), Radius.circular(h / 2 - 5.5)),
          string,
        );
      }
    case LacquerTrimShape.rules:
      final hairline = Paint()
        ..strokeWidth = stroke
        ..color = line;
      for (final y in [r.top + 1.5, r.bottom - 1.5]) {
        canvas.drawLine(
          Offset(r.left + 8, y),
          Offset(r.right - 8, y),
          hairline,
        );
        canvas
          ..drawPath(
            lacquerLozengePath(Offset(r.left + 5, y), const Size(5, 3.5)),
            brass,
          )
          ..drawPath(
            lacquerLozengePath(Offset(r.right - 5, y), const Size(5, 3.5)),
            brass,
          );
        if (rich && w >= 56) {
          canvas.drawPath(
            lacquerLozengePath(Offset(r.center.dx, y), const Size(6, 3.5)),
            brass,
          );
        }
      }
    case LacquerTrimShape.arch:
      const i = 3.5;
      canvas.drawPath(filet(i, 2.5, open: true), string);
      if (rich) {
        stud(Offset(r.center.dx, r.top + i));
        stud(Offset(r.left + i, r.center.dy));
        stud(Offset(r.right - i, r.center.dy));
      }
  }
}

/// Paints a small part's trim over its face (a menu, a toast): [level]'s
/// line work in [color], following [shape].
class LacquerTrimPainter extends CustomPainter {
  /// A trim.
  const LacquerTrimPainter(
    this.level,
    this.color, {
    this.shape = LacquerTrimShape.brackets,
    this.radius = 2,
    this.stroke = 1,
  });

  /// How much line work.
  final LacquerTrim level;

  /// Its brass.
  final Color color;

  /// The outline it follows.
  final LacquerTrimShape shape;

  /// The part's corner.
  final double radius;

  /// The line's width.
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintTrim(
    canvas,
    Offset.zero & size,
    level,
    color,
    shape: shape,
    radius: radius,
    stroke: stroke,
  );

  @override
  bool shouldRepaint(LacquerTrimPainter old) =>
      old.level != level ||
      old.color != color ||
      old.shape != shape ||
      old.radius != radius ||
      old.stroke != stroke;
}

/// Paints the lacquer plaque a chosen tab stands on across [rect], [t] of
/// it (0 to 1): the palette's lacquer, its filet arch in light brass.
void lacquerPaintPlaque(
  Canvas canvas,
  Rect rect,
  LacquerThemeData theme,
  double t,
) {
  if (t <= 0.01) return;
  final c = theme.colors;
  final radius = theme.shapeScheme.corners.extraSmall;
  canvas.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(radius)),
    Paint()..color = c.lacquer.withValues(alpha: t),
  );
  lacquerPaintTrim(
    canvas,
    rect,
    theme.trim,
    c.lineOnLacquer.withValues(alpha: t),
    shape: LacquerTrimShape.arch,
    radius: radius,
    stroke: theme.stroke,
  );
}
