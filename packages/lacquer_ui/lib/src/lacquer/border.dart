// Lacquer's ornament as border: a large surface's frame (its strings and
// the pattern set into them) and a small part's trim (the brass hardware
// on or just inside its rim). Each is laid out once for its size and
// colours and kept as a few ready paths, so a list of patterned parts never
// lays out its patterns again as it scrolls or as a neighbour changes.
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ornaments.dart';
import 'theme.dart';
import 'paint.dart';

part 'border_inlay.dart';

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
      ..strokeCap = paint.strokeCap
      ..shader = paint.shader;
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
      a.strokeCap == b.strokeCap &&
      a.shader == b.shader;

  // Fills [local] with a linear gradient of [colors] at [stops] from [from]
  // to [to], each a fraction of [local]'s bounds (as an SVG gradient in its
  // object's bounding box), placed where [local] is.
  void fillShaded(
    Path local,
    List<Color> colors,
    List<double> stops,
    Offset from,
    Offset to,
  ) {
    final b = local.getBounds();
    final box = _m.multiplied(
      Matrix4.fromFloat64List(_m4(b.width, 0, 0, b.height, b.left, b.top)),
    );
    _add(
      local,
      Paint()
        ..shader = ui.Gradient.linear(
          from,
          to,
          colors,
          stops,
          TileMode.clamp,
          box.storage,
        ),
    );
  }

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

/// The frame's own geometry, for a part that keeps text clear of it.
abstract final class LacquerFrameMetrics {
  /// How far in from the edge a frame's pattern reaches along its sides:
  /// text stands further in than this.
  static double reach(
    LacquerFrame frame, {
    LacquerMount mount = LacquerMount.none,
    LacquerStructure structure = LacquerStructure.standard,
  }) {
    final simple = frame == LacquerFrame.ribbed || frame == LacquerFrame.plain;
    if (_wideBand(frame) ||
        (simple &&
            (mount != LacquerMount.none ||
                structure != LacquerStructure.standard))) {
      // Where the surface takes them; a reach is for any surface.
      return _bandInner + 0.5;
    }
    return simple ? lacquerStringingInset + 0.5 : _chevronInner + 0.5;
  }

  /// The space a part leaves round its content for [mount] at corners cut
  /// [cut] deep by [step]: the mount's reach in from the corner and 6
  /// clear of it; 0 for none.
  static double mountRoom(LacquerMount mount, double cut, LacquerStep step) =>
      switch (mount) {
        LacquerMount.palmette => 33,
        LacquerMount.mitredCap => 18,
        _ => 0,
      } +
      (mount == LacquerMount.none
          ? 0
          : step == LacquerStep.notch
          ? cut
          : cut / 2);
}

/// The frame a large part wears: the band, its pitch, the corner mount and
/// the strings' structure, each from the part's style slots
/// ([LacquerFrameSlots]) over the theme's [LacquerOrnament].
@immutable
class LacquerFrameChoice {
  /// A choice of each.
  const LacquerFrameChoice({
    required this.frame,
    this.pitch = LacquerPitch.open,
    this.mount = LacquerMount.none,
    this.structure = LacquerStructure.standard,
  });

  /// [layered]'s frame slots over [ornament]'s layers.
  factory LacquerFrameChoice.of(LacquerOrnament ornament, RawStyleOf layered) =>
      LacquerFrameChoice(
        frame: layered.slot(LacquerFrameSlots.frame) ?? ornament.frame,
        pitch: layered.slot(LacquerFrameSlots.pitch) ?? ornament.pitch,
        mount: layered.slot(LacquerFrameSlots.mount) ?? ornament.mount,
        structure:
            layered.slot(LacquerFrameSlots.structure) ?? ornament.structure,
      );

  /// The band.
  final LacquerFrame frame;

  /// Its pitch.
  final LacquerPitch pitch;

  /// The corner mount.
  final LacquerMount mount;

  /// The strings' structure.
  final LacquerStructure structure;

  /// This without its mount: where the part keeps no room for one.
  LacquerFrameChoice get unmounted => mount == LacquerMount.none
      ? this
      : LacquerFrameChoice(frame: frame, pitch: pitch, structure: structure);

  /// The slots that set this on a part's style, for a part that hands its
  /// frame to the panel it stands on.
  Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>> get slots => {
    LacquerFrameSlots.frame: WidgetStatePropertyAll<LacquerFrame>(frame),
    LacquerFrameSlots.pitch: WidgetStatePropertyAll<LacquerPitch>(pitch),
    LacquerFrameSlots.mount: WidgetStatePropertyAll<LacquerMount>(mount),
    LacquerFrameSlots.structure: WidgetStatePropertyAll<LacquerStructure>(
      structure,
    ),
  };

  @override
  bool operator ==(Object other) =>
      other is LacquerFrameChoice &&
      other.frame == frame &&
      other.pitch == pitch &&
      other.mount == mount &&
      other.structure == structure;

  @override
  int get hashCode => Object.hash(frame, pitch, mount, structure);
}

/// The deepest cut of [outline]'s corners and how it is cut: a
/// [LacquerDecoBorder]'s, or none for any other outline.
(double, LacquerStep) lacquerOutlineCut(
  OutlinedBorder outline,
  TextDirection direction,
) {
  if (outline is! LacquerDecoBorder) return (0, LacquerStep.setback);
  final c = outline.corners?.resolve(direction);
  final cut = c == null
      ? outline.cut
      : [
          c.topLeft,
          c.topRight,
          c.bottomLeft,
          c.bottomRight,
        ].fold(0.0, (m, r) => math.max(m, math.max(r.x, r.y)));
  return (cut, outline.step);
}

// Where each frame's inner string runs; the outer one is on the edge.
const double _chevronInner = 8.5;
const double _pearlInner = 8.5;

/// Paints [frame] round [rect], its corners stepped across [cut]: the
/// strings and the pattern set into them, on a surface of [fill]. [quiet] is a
/// card repeated in a list (the least of the pattern); [single] is a frame
/// set inside another frame (one string, no pattern); with [foot] false the
/// bottom edge is left open (a sheet at the screen's foot).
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
  bool single = false,
  double stroke = 1,
  BorderRadius? cuts,
  LacquerStep step = LacquerStep.setback,
  ShapeBorder? shape,
  TextDirection direction = TextDirection.ltr,
  LacquerPitch pitch = LacquerPitch.open,
  LacquerMount mount = LacquerMount.none,
  LacquerStructure structure = LacquerStructure.standard,
}) {
  final line = edge ?? c.metal;
  final cutOf = _Cut(cut, cuts, step, shape, direction);
  final key = (
    rect.size,
    cutOf,
    foot,
    quiet,
    single,
    frame,
    c,
    fill,
    line,
    stroke,
    (pitch, mount, structure),
  );
  final laid = _frames.of(
    key,
    (canvas) => _drawFrame(
      canvas,
      Offset.zero & rect.size,
      cutOf,
      c,
      // Any other outline takes the two plain strings: a fret is laid only
      // along a cut's straight runs.
      shape == null ? frame : LacquerFrame.plain,
      fill: fill,
      line: line,
      foot: foot,
      quiet: quiet,
      single: single,
      stroke: stroke,
      // A mount and a split rail follow a cut's corners and sides only.
      pitch: pitch,
      mount: shape == null ? mount : LacquerMount.none,
      structure: shape == null ? structure : LacquerStructure.standard,
      direction: direction,
    ),
  );
  _place(canvas, rect.topLeft, laid);
}

/// [frame] round [outline] in [rect]: along a [LacquerDecoBorder]'s cut its
/// strings, runs and keystones; along any other outline its two strings.
/// [side], when it has a width, borders the outline over the frame.
void lacquerPaintOutlineFrame(
  Canvas canvas,
  Rect rect,
  OutlinedBorder outline,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  Color? edge,
  bool quiet = false,
  bool single = false,
  double stroke = 1,
  BorderSide? side,
  TextDirection direction = TextDirection.ltr,
  LacquerPitch pitch = LacquerPitch.open,
  LacquerMount mount = LacquerMount.none,
  LacquerStructure structure = LacquerStructure.standard,
}) {
  final deco = outline is LacquerDecoBorder ? outline : null;
  lacquerPaintFrame(
    canvas,
    rect,
    deco?.cut ?? 0,
    c,
    frame,
    fill: fill,
    edge: edge,
    foot: deco?.foot ?? true,
    quiet: quiet,
    single: single,
    stroke: stroke,
    cuts: deco?.corners?.resolve(direction),
    step: deco?.step ?? LacquerStep.setback,
    shape: deco == null ? outline : null,
    direction: direction,
    pitch: pitch,
    mount: mount,
    structure: structure,
  );
  if (side != null && side.style != BorderStyle.none && side.width > 0) {
    outline.copyWith(side: side).paint(canvas, rect, textDirection: direction);
  }
}

// A frame's outline: the Deco cut on all four ([cut], as 0.3 drew it), each
// corner its own ([cuts], by [step]), or any other [shape].
@immutable
class _Cut {
  const _Cut(this.cut, this.cuts, this.step, this.shape, this.direction);

  final double cut;
  final BorderRadius? cuts;
  final LacquerStep step;
  final ShapeBorder? shape;
  final TextDirection direction;

  bool get _legacy => cuts == null && step == LacquerStep.setback;

  // The deepest cut, for whether a string still fits inside.
  double get most => cuts == null
      ? cut
      : [
          cuts!.topLeft,
          cuts!.topRight,
          cuts!.bottomLeft,
          cuts!.bottomRight,
        ].fold(0.0, (m, r) => math.max(m, math.max(r.x, r.y)));

  // How far the cut at a corner reaches along an edge: [top] the top or the
  // bottom one, [start] the left end, [horizontal] along the top or bottom.
  double at({required bool top, required bool left, required bool along}) {
    final c = cuts;
    if (c == null) return cut;
    final r = top
        ? (left ? c.topLeft : c.topRight)
        : (left ? c.bottomLeft : c.bottomRight);
    return along ? r.x : r.y;
  }

  // The outline [inset] in from [r]'s, parallel to it: a line drawn along
  // it keeps its distance from the edge round the corners as along the
  // sides. A curve's radius is the outline's less the inset (never below
  // 0); a step keeps its size; a chamfer moves in by the inset.
  Path path(Rect r, double inset, {required bool foot, required bool open}) {
    final at = r.deflate(inset);
    final box = foot ? at : Rect.fromLTRB(at.left, at.top, at.right, r.bottom);
    if (shape case final s?) {
      return s is OutlinedBorder
          ? s
                .copyWith(side: BorderSide(width: inset))
                .getInnerPath(r, textDirection: direction)
          : s.getOuterPath(box, textDirection: direction);
    }
    if (_legacy) return lacquerDecoPath(box, cut, foot: foot, open: open);
    return lacquerCutPath(
      box,
      _inward(cuts ?? BorderRadius.circular(cut), inset),
      step: step,
      foot: foot,
      open: open,
    );
  }

  // [cuts] for an outline [inset] in: a chamfer's line moved in by [inset]
  // (its depth along each side shrinks by a little less than the inset); a
  // square step the same size.
  BorderRadius _inward(BorderRadius cuts, double inset) {
    if (step != LacquerStep.clip || inset == 0) return cuts;
    Radius chamfer(Radius r) {
      final dx = r.x, dy = r.y;
      if (dx <= 0 || dy <= 0) return r;
      final s = math.sqrt(1 / (dx * dx) + 1 / (dy * dy));
      return Radius.elliptical(
        math.max(0.0, dx + inset * (dx * s - dx / dy - 1)),
        math.max(0.0, dy + inset * (dy * s - dy / dx - 1)),
      );
    }

    return BorderRadius.only(
      topLeft: chamfer(cuts.topLeft),
      topRight: chamfer(cuts.topRight),
      bottomLeft: chamfer(cuts.bottomLeft),
      bottomRight: chamfer(cuts.bottomRight),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Cut &&
      other.cut == cut &&
      other.cuts == cuts &&
      other.step == step &&
      other.shape == shape &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(cut, cuts, step, shape, direction);
}

void _strings(
  _Ops canvas,
  Rect r,
  _Cut cut,
  Color color,
  bool foot,
  List<(double, double)> insetsAndWidths,
) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = color;
  final most = cut.most;
  for (final (inset, width) in insetsAndWidths) {
    final at = r.deflate(inset);
    if (at.width <= most || at.height <= most) continue;
    canvas.drawPath(
      cut.path(r, inset, foot: foot, open: !foot),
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
// Each comes with how far its corner's cut reaches along it.
Iterable<(Float64List, double, double)> _runs(
  Rect r,
  bool foot,
  _Cut cut,
) sync* {
  final w = r.width, h = r.height;
  double at(bool top, bool left, bool along) =>
      cut.at(top: top, left: left, along: along);
  yield (_m(1, 0, 0, 1, r.topLeft), w, at(true, true, true));
  yield (_m(-1, 0, 0, 1, r.topRight), w, at(true, false, true));
  yield (_m(0, 1, 1, 0, r.topLeft), h, at(true, true, false));
  yield (_m(0, 1, -1, 0, r.topRight), h, at(true, false, false));
  if (foot) {
    yield (_m(1, 0, 0, -1, r.bottomLeft), w, at(false, true, true));
    yield (_m(-1, 0, 0, -1, r.bottomRight), w, at(false, false, true));
    yield (_m(0, -1, 1, 0, r.bottomLeft), h, at(false, true, false));
    yield (_m(0, -1, -1, 0, r.bottomRight), h, at(false, false, false));
  }
}

// Each edge whole: x runs along it from one corner to the other and y in
// from it; flat is a top or a bottom edge. A pattern laid out from x's
// middle, alike either way, comes out the same on all four.
// Each comes with how far the cuts at its far end (x at its length) and at
// its near end (x at 0) reach along it.
Iterable<(Float64List, double, bool, double, double)> _edges(
  Rect r,
  bool foot,
  _Cut cut,
) sync* {
  double at(bool top, bool left, bool along) =>
      cut.at(top: top, left: left, along: along);
  yield (
    _m(1, 0, 0, 1, r.topLeft),
    r.width,
    true,
    at(true, false, true),
    at(true, true, true),
  );
  if (foot) {
    yield (
      _m(1, 0, 0, -1, r.bottomLeft),
      r.width,
      true,
      at(false, false, true),
      at(false, true, true),
    );
  }
  yield (
    _m(0, 1, 1, 0, r.topLeft),
    r.height,
    false,
    foot ? at(false, true, false) : 0,
    at(true, true, false),
  );
  yield (
    _m(0, 1, -1, 0, r.topRight),
    r.height,
    false,
    foot ? at(false, false, false) : 0,
    at(true, false, false),
  );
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
  switch (frame.name) {
    case 'chevron':
      canvas.drawPath(_zigzag(cx + 11, to, t, b, 7), fret);
    case 'pearl':
      _pearls(
        canvas,
        cx + 15,
        to,
        (top + bottom) / 2,
        brass,
        r: inset < 1.2 ? 1.4 : 1.6,
      );
    case 'meander':
      canvas.drawPath(_meander(cx + 12, to, t, b), fret);
    case 'rope':
      canvas.drawPath(_rope(cx + 13, to, t, b), fret);
    case 'stepped':
      canvas.drawPath(_steps(cx + 12, to, t, b), fret);
    case 'scallop':
      canvas.drawPath(_scallops(cx + 13, to, t, b), fret);
    case 'beading':
      _pearls(
        canvas,
        cx + 8,
        to,
        (top + bottom) / 2,
        brass,
        r: inset < 1.2 ? 1.1 : 1.3,
        period: 4.5,
        bar: 0,
      );
    case 'dentil':
      // Square teeth hung from the upper string, two wide, two apart.
      for (var x = cx + 9; x + 2 <= to; x += 4) {
        canvas.drawRect(
          Rect.fromLTRB(x, top, x + 2, top + (bottom - top) * 0.62),
          brass,
        );
      }
    case 'custom':
      canvas.drawPath(frame.painter!.run(cx + 12, to, t, b), fret);
    default:
      // Ribbed, plain and the sunburst: the strings run plain.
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
  switch (frame.name) {
    case 'chevron':
      _lozengeStone(canvas, x, top, bottom, line, stroke);
    case 'pearl':
      _speedStone(canvas, x, top, bottom, line, fill);
    case 'meander':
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
    case 'rope':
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
    case 'stepped':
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
    case 'scallop':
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
    case 'beading':
      // A larger pearl.
      canvas.drawCircle(Offset(x, mid), h * 0.4, solid);
    case 'dentil':
      // A brass tablet the height of the band.
      canvas.drawRect(Rect.fromLTRB(x - 4, top, x + 4, bottom), solid);
    case 'sunburst':
      // A sun half risen from the lower string, its rays reaching to the
      // upper one and out along the band.
      final r = h * 0.42;
      canvas.drawPath(
        Path()
          ..moveTo(x - r, bottom)
          ..arcToPoint(Offset(x + r, bottom), radius: Radius.circular(r))
          ..close(),
        solid,
      );
      final reach = h - stroke / 2;
      for (final deg in const [14.0, 32, 52, 72, 90, 108, 128, 148, 166]) {
        final a = deg * math.pi / 180;
        final s = math.sin(a);
        final length = math.min(reach / s, 2.8 * h);
        final d = Offset(math.cos(a), -s);
        canvas.drawLine(
          Offset(x, bottom) + d * (r + 1.2),
          Offset(x, bottom) + d * length,
          outline,
        );
      }
    case 'custom':
      if (frame.painter!.keystone(x, top, bottom) case final stone?) {
        canvas.drawPath(stone, solid);
      }
    default:
      // Ribbed and plain: no keystone.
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
    if (bar > 0 && p + period <= to) {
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
  _Cut cut,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  required Color line,
  required bool foot,
  required bool quiet,
  required bool single,
  required double stroke,
  LacquerPitch pitch = LacquerPitch.open,
  LacquerMount mount = LacquerMount.none,
  LacquerStructure structure = LacquerStructure.standard,
  TextDirection direction = TextDirection.ltr,
}) {
  final outer = 1.5 * stroke;
  final simple = frame == LacquerFrame.plain || frame == LacquerFrame.ribbed;
  // The strings as drawn move out to the wide band only for a mount or a
  // split rail the surface takes: a card in a list, a short or a small one
  // keeps them where they are.
  final mounted = _mounted(r.size, cut, mount, foot: foot, quiet: quiet);
  final split = _splits(r, structure);
  if (!single && (_wideBand(frame) || (simple && (mounted || split)))) {
    _drawWideFrame(
      canvas,
      r,
      cut,
      c,
      frame,
      fill: fill,
      line: line,
      foot: foot,
      quiet: quiet,
      stroke: stroke,
      pitch: pitch,
      mount: mount,
      structure: structure,
      direction: direction,
    );
    return;
  }
  if (single) {
    // Inside another frame: one string, so the frame round it leads.
    _strings(canvas, r, cut, line, foot, [(stroke / 2, stroke)]);
  } else if (frame == LacquerFrame.plain) {
    // The two strings alone.
    _strings(canvas, r, cut, line, foot, [
      (outer / 2, outer),
      (lacquerStringingInset, stroke),
    ]);
  } else if (frame == LacquerFrame.ribbed) {
    const gap = lacquerStringingInset;
    _strings(canvas, r, cut, line, foot, [(outer / 2, outer), (gap, stroke)]);
    // Three crosscuts (two on a quiet card) at 5 centres either side of
    // each corner, where both strings run straight.
    final cuts = Paint()..color = line;
    final n = quiet ? 2 : 3;
    for (final (m, length, depth) in _runs(r, foot, cut)) {
      final start = gap + depth + 3;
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
  } else {
    final inner = frame == LacquerFrame.pearl ? _pearlInner : _chevronInner;
    // A split rail breaks the inner string at each side's middle; a mount
    // sits on the band at each corner, the runs stopping clear of it.
    _strings(canvas, r, cut, line, foot, [(outer / 2, outer)]);
    if (split) {
      _splitString(canvas, r, cut, line, foot, inner, stroke);
    } else {
      _strings(canvas, r, cut, line, foot, [(inner, stroke)]);
    }
    final top = outer, bottom = inner - stroke / 2;
    final brass = Paint()..color = line;
    final fret = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.miter
      ..color = line;
    for (final (m, length, flat, far, near) in _edges(r, foot, cut)) {
      final cx = length / 2;
      canvas
        ..save()
        ..transform(m);
      if (flat && !quiet) {
        // Words run beside the long sides: they keep their strings plain
        // but for the keystone; the run is on the top and the bottom only,
        // and only on a card that stands alone. Each half runs to the cut
        // at its own end.
        for (final s in [1.0, -1.0]) {
          final end =
              length - ((s > 0 ? far : near) + (mounted ? 41 : inner + 4));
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
      if (flat || !split) {
        _stone(canvas, frame, cx, top, bottom, line, fill, stroke);
      }
      canvas.restore();
    }
    if (split || mounted) {
      final m = _Metal(line, c);
      if (split) _splitSides(canvas, r, inner, m);
      if (mounted) {
        _mounts(
          canvas,
          r,
          cut,
          mount,
          inner,
          m,
          fill,
          foot: foot,
          direction: direction,
        );
      }
    }
  }
}

/// How tall [frame]'s band stands under an app bar: 14 for the wide bands,
/// 9 for the rest.
double lacquerFrameBandHeight(LacquerFrame frame) => _wideBand(frame) ? 14 : 9;

/// Paints [frame]'s band across [band] (under an app bar): its strings and
/// its pattern at the centre, running clean to both ends (the band spans
/// its pane, so its ends meet the pane's edges, never a fade).
void lacquerPaintFrameBand(
  Canvas canvas,
  Rect band,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  LacquerPitch pitch = LacquerPitch.open,
  LacquerStructure structure = LacquerStructure.standard,
}) {
  final key = ('band', band.size, c, frame, fill, pitch, structure);
  final laid = _frames.of(
    key,
    (canvas) =>
        _wideBand(frame) ||
            (structure != LacquerStructure.standard &&
                (frame == LacquerFrame.plain || frame == LacquerFrame.ribbed))
        ? _drawWideBand(
            canvas,
            Offset.zero & band.size,
            c,
            frame,
            pitch,
            structure,
          )
        : _drawBand(
            canvas,
            Offset.zero & band.size,
            c,
            frame,
            fill,
            split: structure == LacquerStructure.splitRail,
          ),
  );
  // Laid out once, placed as it is.
  _place(canvas, band.topLeft, laid);
}

void _drawBand(
  _Ops canvas,
  Rect b,
  LacquerColors c,
  LacquerFrame frame,
  Color fill, {
  bool split = false,
}) {
  final line = Paint()..color = c.metal;
  final cx = b.center.dx.roundToDouble();
  if (split) {
    // A split rail: the lower string broken under the keystone, a diamond
    // at each end of the break, the runs starting beyond it.
    final top = b.top + 2.5, bottom = b.bottom - 2;
    final m = _Metal(c.metal, c);
    final fret = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeJoin = StrokeJoin.miter
      ..color = c.metal;
    canvas
      ..drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, top), line)
      ..drawRect(Rect.fromLTRB(b.left, bottom, cx - 15, b.bottom - 1), line)
      ..drawRect(Rect.fromLTRB(cx + 15, bottom, b.right, b.bottom - 1), line)
      ..drawPath(
        _lozenge(cx - 15, b.bottom - 1.5, 3.4, 1.9)
          ..addPath(_lozenge(cx + 15, b.bottom - 1.5, 3.4, 1.9), Offset.zero),
        m.solid,
      );
    for (final s in [1.0, -1.0]) {
      canvas.save();
      if (s < 0) {
        canvas
          ..translate(2 * cx, 0)
          ..scale(-1, 1);
      }
      _run(canvas, frame, cx + 8, b.right, top, bottom, line, fret, inset: 1);
      canvas.restore();
    }
    _stone(canvas, frame, cx, top, bottom, c.metal, fill, 1);
    return;
  }
  if (frame == LacquerFrame.plain) {
    // The two strings alone, end to end.
    canvas
      ..drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, b.top + 2.5), line)
      ..drawRect(
        Rect.fromLTRB(b.left, b.bottom - 2, b.right, b.bottom - 1),
        line,
      );
  } else if (frame == LacquerFrame.ribbed) {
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
  } else {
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

/// Each corner's radius of [outline] round [rect] in [direction], scaled
/// down together where they overrun a side (as an `RRect`'s are): a rounded
/// rectangle's, a stadium's ends, a `RawCornerBorder`'s (a full corner half
/// the shorter side, at most its `maxRadius`). Any other outline, or none:
/// [radius] at all four.
///
/// ```dart
/// lacquerCornerRadii(const StadiumBorder(), const Rect.fromLTWH(0, 0, 120, 40))
/// ```
BorderRadius lacquerCornerRadii(
  ShapeBorder? outline,
  Rect rect, {
  double radius = 0,
  TextDirection direction = TextDirection.ltr,
}) {
  final border = RawCornerBorder.maybeFrom(outline);
  final BorderRadius given;
  if (border == null) {
    given = BorderRadius.circular(radius);
  } else {
    final half = rect.shortestSide / 2;
    final full = Radius.circular(math.min(half, border.maxRadius ?? half));
    final r = border.borderRadius.resolve(direction);
    final outer = border.getOuterPath(rect, textDirection: direction);
    // A corner of no radius is square or full (a stadium's end its style's
    // corners named): a full one leaves the corner's own point outside.
    Radius at(Radius radius, Offset corner, Offset inward) => border.full
        ? full
        : radius == Radius.zero && !outer.contains(corner + inward)
        ? full
        : radius;
    given = BorderRadius.only(
      topLeft: at(r.topLeft, rect.topLeft, const Offset(0.5, 0.5)),
      topRight: at(r.topRight, rect.topRight, const Offset(-0.5, 0.5)),
      bottomRight: at(
        r.bottomRight,
        rect.bottomRight,
        const Offset(-0.5, -0.5),
      ),
      bottomLeft: at(r.bottomLeft, rect.bottomLeft, const Offset(0.5, -0.5)),
    );
  }
  final rr = given.toRRect(rect).scaleRadii();
  return BorderRadius.only(
    topLeft: rr.tlRadius,
    topRight: rr.trRadius,
    bottomRight: rr.brRadius,
    bottomLeft: rr.blRadius,
  );
}

/// Whether [outline] is a rectangle with round corners (a rounded
/// rectangle, a stadium, a round `RawCornerBorder`): one an `RRect` draws,
/// [lacquerCornerRadii] gives its corners.
///
/// ```dart
/// lacquerIsRound(const StadiumBorder())
/// ```
bool lacquerIsRound(ShapeBorder? outline) => switch (outline) {
  RoundedRectangleBorder() || StadiumBorder() => true,
  final RawCornerBorder b =>
    b.style == RawCornerStyle.round && b.styles == null,
  _ => false,
};

/// Paints [level]'s trim for [shape] inside [rect] in [line] (nothing for
/// [LacquerTrim.none]). The part's corners are [outline]'s
/// ([lacquerCornerRadii]), else [radius] at all four; the outline stays the
/// part's. Every line follows them, [LacquerTrim.inset] in all the way
/// round: a corner no rounder than the filet's bevel keeps the bevel and
/// square hardware (Lacquer's own); a rounder one bends the filet, the
/// équerres and the pins' places round the corner's own curve, its radius
/// the corner's less the inset.
void lacquerPaintTrim(
  Canvas canvas,
  Rect rect,
  LacquerTrim level,
  Color line, {
  LacquerTrimShape shape = LacquerTrimShape.filet,
  double radius = 2,
  ShapeBorder? outline,
  TextDirection direction = TextDirection.ltr,
  double stroke = 1,
}) {
  if (level.isNone || line.a <= 0.01 || rect.width < 12 || rect.height < 12) {
    return;
  }
  final box = Offset.zero & rect.size;
  // A capsule's trim with no outline given follows a capsule.
  final corners = outline == null && shape == LacquerTrimShape.capsule
      ? BorderRadius.circular(box.height / 2)
      : lacquerCornerRadii(outline, box, radius: radius, direction: direction);
  final key = (rect.size, level, shape, line, corners, stroke);
  final laid = _trims.of(
    key,
    (canvas) => _drawTrim(canvas, box, level, line, shape, corners, stroke),
  );
  _place(canvas, rect.topLeft, laid);
}

// The filet's bevel at a corner no rounder than it.
const double _bevel = 2.5;

void _drawTrim(
  _Ops canvas,
  Rect r,
  LacquerTrim level,
  Color line,
  LacquerTrimShape shape,
  BorderRadius corners,
  double stroke,
) {
  final rich = level.secondLine;
  final brass = Paint()..color = line;
  final string = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = line;
  void stud(Offset at, [double s = 3.5]) =>
      canvas.drawPath(lacquerLozengePath(at, Size(s, s)), brass);
  // A rectangle [i] in; [open] leaves its foot off (an arch). Each corner
  // bevelled across [bevel] while the part's corner, [i] in, is no rounder
  // than that; else that corner's curve, [i] in.
  Path filet(double i, double bevel, {bool open = false}) {
    final f = r.deflate(i);
    Radius? curve(Radius outer) {
      final x = math.max(0.0, outer.x - i), y = math.max(0.0, outer.y - i);
      return x <= bevel && y <= bevel ? null : Radius.elliptical(x, y);
    }

    final tl = curve(corners.topLeft), tr = curve(corners.topRight);
    final br = curve(corners.bottomRight), bl = curve(corners.bottomLeft);
    final p = Path();
    if (open) {
      p
        ..moveTo(f.left, r.bottom)
        ..lineTo(f.left, f.top + (tl?.y ?? bevel));
    } else {
      p.moveTo(f.left, f.top + (tl?.y ?? bevel));
    }
    if (tl == null) {
      p.lineTo(f.left + bevel, f.top);
    } else {
      p.arcToPoint(Offset(f.left + tl.x, f.top), radius: tl);
    }
    p.lineTo(f.right - (tr?.x ?? bevel), f.top);
    if (tr == null) {
      p.lineTo(f.right, f.top + bevel);
    } else {
      p.arcToPoint(Offset(f.right, f.top + tr.y), radius: tr);
    }
    if (open) {
      p.lineTo(f.right, r.bottom);
    } else {
      p.lineTo(f.right, f.bottom - (br?.y ?? bevel));
      if (br == null) {
        p.lineTo(f.right - bevel, f.bottom);
      } else {
        p.arcToPoint(Offset(f.right - br.x, f.bottom), radius: br);
      }
      p.lineTo(f.left + (bl?.x ?? bevel), f.bottom);
      if (bl == null) {
        p.lineTo(f.left, f.bottom - bevel);
      } else {
        p.arcToPoint(Offset(f.left, f.bottom - bl.y), radius: bl);
      }
      p.close();
    }
    return p;
  }

  // The four corners: where each sits, which way is in from it along x and
  // y, and the part's radius there.
  final quarters = [
    (r.topLeft, 1.0, 1.0, corners.topLeft),
    (r.topRight, -1.0, 1.0, corners.topRight),
    (r.bottomRight, -1.0, -1.0, corners.bottomRight),
    (r.bottomLeft, 1.0, -1.0, corners.bottomLeft),
  ];

  final w = r.width, h = r.height;
  switch (shape) {
    case LacquerTrimShape.filet:
      if (!level.filet) break;
      final i = level.inset;
      canvas.drawPath(filet(i, _bevel), string);
      if (rich) {
        stud(Offset(r.left + i, r.center.dy));
        stud(Offset(r.right - i, r.center.dy));
        if (h >= 36) {
          stud(Offset(r.center.dx, r.top + i));
          stud(Offset(r.center.dx, r.bottom - i));
        }
      }
    case LacquerTrimShape.brackets:
      if (!level.equerres) break;
      final i = level.inset - 0.5;
      final weight = rich ? 1.5 * stroke : stroke;
      final arm = math.min(rich ? 7.0 : 5.0, r.shortestSide * 0.24);
      // Where each équerre's centre line runs, in from the edge, and each
      // corner's curve there (null: a square corner).
      final c = i + weight / 2;
      Radius? curve(Radius outer) {
        final x = outer.x - c, y = outer.y - c;
        return x > 0 && y > 0 ? Radius.elliptical(x, y) : null;
      }

      final bend = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeJoin = StrokeJoin.miter
        ..color = line;
      // How far along each side from its corner an équerre reaches.
      final reachX = <double>[], reachY = <double>[];
      for (final (corner, sx, sy, outer) in quarters) {
        final x = corner.dx + sx * i, y = corner.dy + sy * i;
        final bent = curve(outer);
        if (bent == null) {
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
          reachX.add(i + arm);
          reachY.add(i + arm);
        } else {
          // Round the corner's own curve, an arm on past either end.
          final cx = corner.dx + sx * c, cy = corner.dy + sy * c;
          canvas.drawPath(
            Path()
              ..moveTo(cx, cy + sy * (bent.y + arm))
              ..lineTo(cx, cy + sy * bent.y)
              ..arcToPoint(
                Offset(cx + sx * bent.x, cy),
                radius: bent,
                clockwise: sx * sy > 0,
              )
              ..lineTo(cx + sx * (bent.x + arm), cy),
            bend,
          );
          reachX.add(c + bent.x + arm);
          reachY.add(c + bent.y + arm);
        }
      }
      if (rich) {
        // The open filet: a hairline along each side between the
        // équerres, clear of them by three.
        final f = r.deflate(i + 0.5);
        final hairline = Paint()
          ..strokeWidth = stroke
          ..color = line;
        // Corners 0 to 3: top left, top right, bottom right, bottom left.
        final sides = [
          (
            Offset(r.left + reachX[0] + 3, f.top),
            Offset(r.right - reachX[1] - 3, f.top),
          ),
          (
            Offset(r.left + reachX[3] + 3, f.bottom),
            Offset(r.right - reachX[2] - 3, f.bottom),
          ),
          (
            Offset(f.left, r.top + reachY[0] + 3),
            Offset(f.left, r.bottom - reachY[3] - 3),
          ),
          (
            Offset(f.right, r.top + reachY[1] + 3),
            Offset(f.right, r.bottom - reachY[2] - 3),
          ),
        ];
        for (final (a, b) in sides) {
          if ((b - a).distance >= 6 && (b.dx >= a.dx && b.dy >= a.dy)) {
            canvas.drawLine(a, b, hairline);
          }
        }
      }
    case LacquerTrimShape.pins:
      if (!level.pins) break;
      final s = rich ? 3.0 : 2.0;
      final i = level.inset - 0.5;
      // A pin's centre, in from the edge; at a corner rounder than that,
      // the pin sits on the corner's own curve, that far in.
      final c = i + s / 2;
      final pins = <Rect>[];
      final along = <double>[];
      for (final (corner, sx, sy, outer) in quarters) {
        final x = outer.x - c, y = outer.y - c;
        if (x > 0 && y > 0) {
          final pin = Rect.fromCenter(
            center:
                corner +
                Offset(
                  sx * (outer.x - x * math.sqrt1_2),
                  sy * (outer.y - y * math.sqrt1_2),
                ),
            width: s,
            height: s,
          );
          pins.add(pin);
          // The hairline starts past the curve, where the side runs
          // straight.
          along.add(
            math.max(
              (sx > 0 ? pin.right - r.left : r.right - pin.left) + 2,
              outer.x,
            ),
          );
        } else {
          pins.add(
            Rect.fromLTWH(
              sx > 0 ? r.left + i : r.right - i - s,
              sy > 0 ? r.top + i : r.bottom - i - s,
              s,
              s,
            ),
          );
          along.add(i + s + 2);
        }
      }
      for (final pin in pins) {
        canvas.drawRect(pin, brass);
      }
      if (rich) {
        // A hairline strung from pin to pin along the top and the bottom,
        // open at the sides: never a closed ring, which focus might be
        // taken for.
        final hairline = Paint()
          ..strokeWidth = stroke
          ..color = line;
        for (final (y, start, end) in [
          (r.top + i + s / 2, along[0], along[1]),
          (r.bottom - i - s / 2, along[3], along[2]),
        ]) {
          if (w - start - end >= 6) {
            canvas.drawLine(
              Offset(r.left + start, y),
              Offset(r.right - end, y),
              hairline,
            );
          }
        }
      }
    case LacquerTrimShape.circle:
      if (!level.ticks) break;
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
      if (!level.ticks) break;
      final cx = r.center.dx.roundToDouble();
      for (final dx in [-3.0, 2.0]) {
        canvas
          ..drawRect(Rect.fromLTWH(cx + dx, r.top + 2, stroke, 3), brass)
          ..drawRect(Rect.fromLTWH(cx + dx, r.bottom - 5, stroke, 3), brass);
      }
      if (rich) {
        // An inner filet 5.5 in, concentric with the track's corners.
        Radius inward(Radius c) => Radius.elliptical(
          math.max(0.0, c.x - 5.5),
          math.max(0.0, c.y - 5.5),
        );
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            r.deflate(5.5),
            topLeft: inward(corners.topLeft),
            topRight: inward(corners.topRight),
            bottomRight: inward(corners.bottomRight),
            bottomLeft: inward(corners.bottomLeft),
          ),
          string,
        );
      }
    case LacquerTrimShape.rules:
      if (!level.filet) break;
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
      if (!level.filet) break;
      final i = level.inset;
      canvas.drawPath(filet(i, _bevel, open: true), string);
      if (rich) {
        stud(Offset(r.center.dx, r.top + i));
        stud(Offset(r.left + i, r.center.dy));
        stud(Offset(r.right - i, r.center.dy));
      }
  }
}

/// Paints a small part's trim over its surface (a menu, a toast): [level]'s
/// line work in [color], following [shape].
class LacquerTrimPainter extends CustomPainter {
  /// A trim.
  const LacquerTrimPainter(
    this.level,
    this.color, {
    this.shape = LacquerTrimShape.brackets,
    this.radius = 2,
    this.outline,
    this.direction = TextDirection.ltr,
    this.stroke = 1,
  });

  /// How much line work.
  final LacquerTrim level;

  /// Its brass.
  final Color color;

  /// The outline it follows.
  final LacquerTrimShape shape;

  /// The part's corner, on all four, when [outline] is null.
  final double radius;

  /// The part's own outline, whose corners the trim follows
  /// ([lacquerPaintTrim]).
  final ShapeBorder? outline;

  /// The reading direction [outline]'s corners resolve in.
  final TextDirection direction;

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
    outline: outline,
    direction: direction,
    stroke: stroke,
  );

  @override
  bool shouldRepaint(LacquerTrimPainter old) =>
      old.level != level ||
      old.color != color ||
      old.shape != shape ||
      old.radius != radius ||
      old.outline != outline ||
      old.direction != direction ||
      old.stroke != stroke;
}

/// Paints the lacquer plaque a chosen tab stands on across [rect], [t] of
/// it (0 to 1): the palette's lacquer, its filet arch in light brass.
void lacquerPaintPlaque(
  Canvas canvas,
  Rect rect,
  LacquerThemeData theme,
  double t, {
  ShapeBorder? outline,
  TextDirection direction = TextDirection.ltr,
}) {
  if (t <= 0.01) return;
  final c = theme.colors;
  final radius = theme.shapeScheme.corners.extraSmall;
  final paint = Paint()..color = c.lacquer.withValues(alpha: t);
  if (outline == null) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      paint,
    );
  } else {
    canvas.drawPath(
      outline.getOuterPath(rect, textDirection: direction),
      paint,
    );
  }
  lacquerPaintTrim(
    canvas,
    rect,
    theme.trim,
    c.lineOnLacquer.withValues(alpha: t),
    shape: LacquerTrimShape.arch,
    radius: radius,
    outline: outline,
    direction: direction,
    stroke: theme.stroke,
  );
}
