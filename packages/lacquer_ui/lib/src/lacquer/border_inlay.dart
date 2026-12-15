// The wide inlay frames: the diamond chain and the cloud scroll laid in a
// band 12.5 deep, the corner mounts (palmette, mitred cap) and the split
// rail. Each corner's mount is the same drawing, mirrored into its corner;
// the light falls from the top start.
part of 'border.dart';

// Where the inner string runs for the wide bands, a mount or a split rail.
const double _bandInner = 12.5;

// The middle of the wide band, between the strings: the motifs' axis.
const double _bandAxis = 7;

// Half the height of a band's motif.
const double _motifHalf = 3.65;

// How far apart a band's motifs repeat, at each pitch.
double _pitchOf(LacquerFrame frame, LacquerPitch pitch) => switch (frame) {
  LacquerFrame.diamondChain => pitch == LacquerPitch.dense ? 18 : 28,
  LacquerFrame.cloudScroll => pitch == LacquerPitch.dense ? 27 : 40,
  _ => 0,
};

bool _wideBand(LacquerFrame frame) =>
    frame == LacquerFrame.diamondChain || frame == LacquerFrame.cloudScroll;

// A lozenge [w] either side of [x] and [h] above and below [y].
Path _lozenge(double x, double y, double w, double h) => Path()
  ..moveTo(x - w, y)
  ..lineTo(x, y - h)
  ..lineTo(x + w, y)
  ..lineTo(x, y + h)
  ..close();

// The metal's three tones: its lit face, its own and its shaded face.
class _Metal {
  _Metal(this.line, LacquerColors c)
    : shine = Color.lerp(
        line,
        const Color(0xFFFFFFFF),
        c.brightness == Brightness.dark ? 0.45 : 0.22,
      )!,
      low = Color.lerp(
        line,
        const Color(0xFF000000),
        c.brightness == Brightness.dark ? 0.2 : 0.18,
      )!;

  final Color line;
  final Color shine;
  final Color low;

  // A cast plate lit from the top start: bright, metal, bright, metal, low
  // across it.
  void cap(_Ops ops, Path local) => ops.fillShaded(
    local,
    [shine, line, shine, line, low],
    const [0, 0.24, 0.47, 0.69, 1],
    const Offset(0.1, 0),
    const Offset(0.85, 1),
  );

  // The same plate turned from the light.
  void shade(_Ops ops, Path local) => ops.fillShaded(
    local,
    [line, low, line, low],
    const [0, 0.25, 0.6, 1],
    Offset.zero,
    const Offset(0.9, 0.8),
  );

  Paint get solid => Paint()..color = line;

  Paint stroke(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = line;
}

Paint _engrave(Color fill, double width, {double alpha = 1}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = fill.withValues(alpha: fill.a * alpha);

// Draws [draw] and its mirror across x = 0.
void _twice(_Ops ops, void Function() draw) {
  draw();
  ops
    ..save()
    ..scale(-1, 1);
  draw();
  ops.restore();
}

// Draws [draw] and its mirror across the corner's diagonal (x and y
// swapped): along the top edge and down the side.
void _bothArms(_Ops ops, void Function() draw) {
  draw();
  ops
    ..save()
    ..transform(_m4(0, 1, 1, 0, 0, 0));
  draw();
  ops.restore();
}

// One motif of [frame]'s band at pitch [p], centred on x = 0, the band's
// axis on y = 0.
void _motif(_Ops ops, LacquerFrame frame, double p, _Metal m) {
  final half = p / 2;
  if (frame == LacquerFrame.diamondChain) {
    final a = math.min(7.5, p * 0.33);
    ops
      ..drawPath(_lozenge(0, 0, a, _motifHalf), m.stroke(1))
      ..drawPath(_lozenge(0, 0, 2.1, 1.65), m.solid);
    _twice(ops, () {
      ops
        ..drawLine(Offset(a, 0), Offset(half - 1.3, 0), m.stroke(0.9))
        ..drawPath(
          Path()
            ..moveTo(half - 2.4, 0)
            ..lineTo(half, -2.45)
            ..lineTo(half, 2.45)
            ..close(),
          m.solid,
        );
    });
  } else {
    // Two curls returning on a shared stem, drawn for a pitch of 40 and
    // drawn out or in along the band.
    final u = p / 40;
    _twice(ops, () {
      ops
        ..drawPath(
          Path()
            ..moveTo(0, 3.5)
            ..cubicTo(4 * u, 3.5, 5 * u, -3.55, 10.7 * u, -3.55)
            ..cubicTo(17.3 * u, -3.55, 17.2 * u, 3.35, 12.7 * u, 3.35)
            ..cubicTo(8.5 * u, 3.35, 8.9 * u, -1.1, 11.5 * u, -1.1)
            ..cubicTo(12.65 * u, -1.1, 13 * u, 0.1, 12.2 * u, 0.7)
            ..moveTo(15.75 * u, -0.25)
            ..quadraticBezierTo(16.45 * u, -2.55, 20 * u, -2.55),
          m.stroke(1),
        )
        ..drawPath(
          Path()
            ..moveTo(0.1 * u, 0.6)
            ..quadraticBezierTo(1 * u, -3.8, 5.2 * u, -3.55)
            ..quadraticBezierTo(3.1 * u, -1.15, 0.1 * u, 0.6)
            ..close(),
          m.solid,
        );
    });
  }
}

// [frame]'s keystone, centred on x = 0, the band's axis on y = 0.
void _wideStone(_Ops ops, LacquerFrame frame, _Metal m, Color jewel) {
  if (frame == LacquerFrame.diamondChain) {
    ops.drawPath(_lozenge(0, 0, 8.5, 4.65), m.stroke(1.05));
    m.cap(ops, _lozenge(0, 0, 4.85, 2.6));
    ops.drawPath(_lozenge(0, 0, 1.75, 1.45), Paint()..color = jewel);
  } else {
    _twice(ops, () {
      ops
        ..drawPath(
          Path()
            ..moveTo(0, 4)
            ..quadraticBezierTo(1, 1.5, 6, -1)
            ..lineTo(3, -3.4)
            ..quadraticBezierTo(1, -4, 0, -4),
          m.stroke(1),
        )
        ..drawPath(
          Path()
            ..moveTo(3.5, 4)
            ..lineTo(7, 0.2)
            ..lineTo(8.5, 2.1)
            ..close(),
          m.solid,
        );
    });
    ops.drawPath(_lozenge(0, -0.7, 1.4, 2.3), m.solid);
  }
}

// [frame]'s band along one edge [length] long, its axis on y = 0: whole
// motifs out from the keystone at the middle, [nearEnd] and [farEnd] kept
// bare at the two ends, alike each way but for what each end leaves.
// [quiet]: the keystone alone.
void _wideRun(
  _Ops ops,
  LacquerFrame frame,
  double p,
  double length,
  double nearEnd,
  double farEnd,
  _Metal m,
  Color jewel, {
  required bool quiet,
}) {
  final cx = length / 2;
  if (cx < math.min(nearEnd, farEnd) + 11) return;
  ops
    ..save()
    ..translate(cx, 0);
  for (final (s, end) in [(1.0, farEnd), (-1.0, nearEnd)]) {
    final n = quiet ? 0 : math.max(0, ((cx - end - 11) / p).floor());
    ops
      ..save()
      ..scale(s, 1);
    for (var k = 0; k < n; k++) {
      ops
        ..save()
        ..translate(11 + (k + 0.5) * p, 0);
      _motif(ops, frame, p, m);
      ops.restore();
    }
    if (n > 0 && frame == LacquerFrame.diamondChain) {
      // The last spearhead closed into a lozenge.
      final x = 11 + n * p;
      ops.drawPath(
        Path()
          ..moveTo(x, -2.45)
          ..lineTo(x + 2.4, 0)
          ..lineTo(x, 2.45)
          ..close(),
        m.solid,
      );
    }
    ops.restore();
  }
  _wideStone(ops, frame, m, jewel);
  ops.restore();
}

// The cut's depth at a corner, for its mount: the shallower of its two
// reaches.
double _cornerDepth(_Cut cut, {required bool top, required bool left}) =>
    math.min(
      cut.at(top: top, left: left, along: true),
      cut.at(top: top, left: left, along: false),
    );

// Whether [size] has room for a mount at its corners cut [d] deep.
bool _mountFits(Size size, double d, bool foot) =>
    size.width > (d + 36) * 2 && size.height > (d + 31) * (foot ? 2 : 1);

// Whether a surface of [size] wears [mount]: not a card in a list, not one
// too small for it.
bool _mounted(
  Size size,
  _Cut cut,
  LacquerMount mount, {
  required bool foot,
  required bool quiet,
}) => !quiet && mount != LacquerMount.none && _mountFits(size, cut.most, foot);

// Whether [r] takes a split rail: one tall enough to break its sides.
bool _splits(Rect r, LacquerStructure structure) =>
    structure == LacquerStructure.splitRail && r.height > 105;

// [mount] at the top-left corner, cut [d] deep by [step], the inner string
// [i] in: in the corner's own space, x along the top edge and y down the
// side. [litTop] lights its arm along the edge, [litSide] its arm down the
// side.
void _mount(
  _Ops ops,
  LacquerMount mount,
  LacquerStep step,
  double d,
  double i,
  _Metal m,
  Color fill, {
  required bool litTop,
  required bool litSide,
}) {
  final axis = i / 2 + 0.75;
  if (mount == LacquerMount.mitredCap) {
    List<Offset> points(double j) => switch (step) {
      LacquerStep.notch => [Offset(d + j, d + j), Offset(d + j, j)],
      LacquerStep.clip => [
        Offset(d / 2 + j / math.sqrt2, d / 2 + j / math.sqrt2),
        Offset(d + j * (math.sqrt2 - 1), j),
      ],
      LacquerStep.setback => [
        Offset(d / 2 + j, d / 2 + j),
        Offset(d + j, d / 2 + j),
        Offset(d + j, j),
      ],
    };
    final reach = d + 24;
    final outer = points(1.4), inner = points(i - 0.65);
    final plate = Path()..moveTo(outer.first.dx, outer.first.dy);
    for (final o in [
      ...outer.skip(1),
      Offset(reach, 1.4),
      Offset(reach + 4, axis),
      Offset(reach, i - 0.65),
      ...inner.reversed,
    ]) {
      plate.lineTo(o.dx, o.dy);
    }
    plate.close();
    final line = points(3.3);
    final engraved = Path()..moveTo(line.first.dx, line.first.dy);
    for (final o in line.skip(1)) {
      engraved.lineTo(o.dx, o.dy);
    }
    engraved
      ..lineTo(reach - 1.1, line.last.dy)
      ..lineTo(reach + 1.5, axis)
      ..lineTo(reach - 1.1, i - 2.6)
      ..lineTo(d + i + 2, i - 2.6);
    void arm(bool lit) {
      lit ? m.cap(ops, plate) : m.shade(ops, plate);
      ops
        ..drawPath(plate, m.stroke(0.8))
        ..drawPath(engraved, _engrave(fill, 0.8, alpha: 0.82))
        ..drawCircle(Offset(reach - 5, axis - 0.25), 2, Paint()..color = fill)
        ..drawCircle(
          Offset(reach - 5, axis - 0.25),
          1.1,
          Paint()..color = lit ? m.shine : m.line,
        )
        ..drawLine(
          Offset(reach + 6, 2),
          Offset(reach + 6, i - 1),
          m.stroke(1.2),
        );
    }

    arm(litTop);
    ops
      ..save()
      ..transform(_m4(0, 1, 1, 0, 0, 0));
    arm(litSide);
    ops
      ..restore()
      ..drawLine(outer.first, inner.first, _engrave(fill, 0.95));
    return;
  }
  // The palmette: a stem along each rail, then the leaves on the diagonal
  // over a lacquer backing that stops the strings beneath them.
  final q =
      switch (step) {
        LacquerStep.notch => d + 9,
        LacquerStep.clip => d / 2 + 10,
        LacquerStep.setback => d / 2 + 13,
      } +
      3;
  _bothArms(ops, () {
    ops
      ..drawLine(Offset(q + 14, i + 4), Offset(q + 21, i + 4), m.stroke(0.94))
      ..drawPath(_lozenge(q + 22, i + 4, 2.6, 1.4), m.solid);
  });
  ops
    ..save()
    ..translate(q - 6, q - 6)
    ..transform(
      _m4(math.sqrt1_2, -math.sqrt1_2, math.sqrt1_2, math.sqrt1_2, 0, 0),
    );
  final backing = Path()
    ..moveTo(0, -4)
    ..lineTo(4, -1)
    ..quadraticBezierTo(10, 1, 13, 1)
    ..quadraticBezierTo(20, 2, 20, 10)
    ..quadraticBezierTo(20, 18.5, 12, 18.5)
    ..lineTo(10, 20)
    ..quadraticBezierTo(3, 17, 0, 24)
    ..quadraticBezierTo(-3, 17, -10, 20)
    ..lineTo(-12, 18.5)
    ..quadraticBezierTo(-20, 18.5, -20, 10)
    ..quadraticBezierTo(-20, 2, -13, 1)
    ..quadraticBezierTo(-10, 1, -4, -1)
    ..close();
  ops
    ..drawPath(backing, Paint()..color = fill)
    ..drawPath(backing, _engrave(fill, 1.4));
  _twice(ops, () {
    m.cap(
      ops,
      Path()
        ..moveTo(1, 6)
        ..quadraticBezierTo(2.7, 9.6, 3.5, 14.5)
        ..quadraticBezierTo(4.2, 17.5, 11.5, 19.6)
        ..quadraticBezierTo(8, 14, 9, 11.9)
        ..quadraticBezierTo(9.4, 8.8, 1, 6)
        ..close(),
    );
    ops.drawPath(
      Path()
        ..moveTo(1.3, 6)
        ..quadraticBezierTo(6, 10.5, 7, 14.5),
      _engrave(fill, 0.78),
    );
    m.cap(
      ops,
      Path()
        ..moveTo(2.8, 5.2)
        ..quadraticBezierTo(9.6, 5.8, 10.4, 10.8)
        ..quadraticBezierTo(10.9, 13.3, 16.5, 13.5)
        ..quadraticBezierTo(14.2, 11, 15, 9.5)
        ..quadraticBezierTo(15.5, 4.1, 10.1, 4.1)
        ..quadraticBezierTo(5.6, 4.5, 4, 2.7)
        ..close(),
    );
    ops
      ..drawPath(
        Path()
          ..moveTo(7, 6)
          ..quadraticBezierTo(11.5, 8.1, 12.25, 10.5),
        _engrave(fill, 0.79),
      )
      ..drawPath(
        Path()
          ..moveTo(13, 16)
          ..quadraticBezierTo(19, 17.5, 19, 10)
          ..quadraticBezierTo(19, 3, 12.5, 2.55),
        m.stroke(0.86),
      );
  });
  m.cap(
    ops,
    Path()
      ..moveTo(0, 4)
      ..cubicTo(-5, 13, -1, 17, -1.5, 21)
      ..lineTo(0, 25)
      ..lineTo(1.5, 21)
      ..cubicTo(1, 17, 5, 13, 0, 4)
      ..close(),
  );
  ops.drawLine(const Offset(0, 7), const Offset(0, 19), _engrave(fill, 0.7));
  final collar = Path()
    ..moveTo(-5, 3)
    ..quadraticBezierTo(0, 0, 5, 3)
    ..lineTo(3, 6)
    ..quadraticBezierTo(0, 4, -3, 6)
    ..close();
  ops
    ..drawPath(collar, Paint()..color = fill)
    ..drawPath(collar, m.stroke(1));
  m.cap(ops, _lozenge(0, 1, 2.9, 3));
  ops.restore();
}

// The inner string at [inset], broken for 2 × [gap] at the middle of each
// side: a top piece from one break round the top corners to the other,
// and a bottom piece the same way round the bottom corners (or, with no
// foot, straight down to the open edge).
void _splitString(
  _Ops ops,
  Rect r,
  _Cut cut,
  Color color,
  bool foot,
  double inset,
  double width, {
  double gap = 15,
}) {
  final at = r.deflate(inset);
  final mid = r.center.dy;
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter
    ..strokeWidth = width
    ..color = color;
  BorderRadius cuts(bool top) {
    final c = cut.cuts ?? BorderRadius.circular(cut.cut);
    final k = cut._inward(c, inset);
    return top
        ? BorderRadius.only(topLeft: k.topLeft, topRight: k.topRight)
        : BorderRadius.only(topLeft: k.bottomLeft, topRight: k.bottomRight);
  }

  ops.drawPath(
    lacquerCutPath(
      Rect.fromLTRB(at.left, at.top, at.right, mid - gap),
      cuts(true),
      step: cut.step,
      foot: false,
      open: true,
    ),
    paint,
  );
  if (!foot) {
    for (final x in [at.left, at.right]) {
      ops.drawLine(Offset(x, mid + gap), Offset(x, r.bottom), paint);
    }
    return;
  }
  // The bottom piece: the top piece's outline drawn upside down.
  final h = at.bottom - (mid + gap);
  ops
    ..save()
    ..translate(0, at.bottom)
    ..scale(1, -1)
    ..drawPath(
      lacquerCutPath(
        Rect.fromLTRB(at.left, 0, at.right, h),
        cuts(false),
        step: cut.step,
        foot: false,
        open: true,
      ),
      paint,
    )
    ..restore();
}

// The tips that stop a split rail at each side's break, centred on the
// side's middle, x running in from the edge: a diamond at each end of the
// inner string's break and two bars across the gap between the strings
// (at 5.5 and 8.5 for the wide bands' string at 12.5).
void _splitEnds(_Ops ops, double inner, _Metal m) {
  final a = inner * 0.44, b = inner * 0.68;
  ops
    ..drawPath(
      _lozenge(inner, 15, 2, 3.6)
        ..addPath(_lozenge(inner, -15, 2, 3.6), Offset.zero),
      m.solid,
    )
    ..drawLine(Offset(a, -9), Offset(a, 9), m.stroke(1.4))
    ..drawLine(Offset(b, -5), Offset(b, 5), m.stroke(0.9));
}

// The split rail's tips on both sides of [r], its inner string at [inner].
void _splitSides(_Ops ops, Rect r, double inner, _Metal m) {
  for (final (x, s) in [(0.0, 1.0), (r.width, -1.0)]) {
    ops
      ..save()
      ..translate(x, r.height / 2)
      ..scale(s, 1);
    _splitEnds(ops, inner, m);
    ops.restore();
  }
}

// [mount] at each corner of [r] (the top two only without [foot]), the
// inner string at [inner]; lit from the top and the reading start.
void _mounts(
  _Ops ops,
  Rect r,
  _Cut cut,
  LacquerMount mount,
  double inner,
  _Metal m,
  Color fill, {
  required bool foot,
  required TextDirection direction,
}) {
  final rtl = direction == TextDirection.rtl;
  for (final (x, y, sx, sy, top, left) in [
    (0.0, 0.0, 1.0, 1.0, true, true),
    (r.width, 0.0, -1.0, 1.0, true, false),
    if (foot) ...[
      (r.width, r.height, -1.0, -1.0, false, false),
      (0.0, r.height, 1.0, -1.0, false, true),
    ],
  ]) {
    ops
      ..save()
      ..translate(x, y)
      ..scale(sx, sy);
    _mount(
      ops,
      mount,
      cut.step,
      _cornerDepth(cut, top: top, left: left),
      inner,
      m,
      fill,
      litTop: top,
      litSide: left != rtl,
    );
    ops.restore();
  }
}

// The wide frames: strings, the band's runs and keystones, the split rail
// and the mounts.
void _drawWideFrame(
  _Ops ops,
  Rect r,
  _Cut cut,
  LacquerColors c,
  LacquerFrame frame, {
  required Color fill,
  required Color line,
  required bool foot,
  required bool quiet,
  required double stroke,
  required LacquerPitch pitch,
  required LacquerMount mount,
  required LacquerStructure structure,
  required TextDirection direction,
}) {
  final m = _Metal(line, c);
  final outer = 1.5 * stroke;
  final split = _splits(r, structure) ? 15.0 : 0.0;
  const i = _bandInner;
  _strings(ops, r, cut, line, foot, [(outer / 2, outer)]);
  if (split > 0) {
    _splitString(ops, r, cut, line, foot, i, stroke, gap: split);
  } else {
    _strings(ops, r, cut, line, foot, [(i, stroke)]);
  }
  final d = cut.most;
  final mounted = _mounted(r.size, cut, mount, foot: foot, quiet: quiet);
  if (frame == LacquerFrame.ribbed) {
    // The crosscuts, clear of a mount.
    final cuts = Paint()..color = line;
    final n = quiet ? 2 : 3;
    for (final (mx, length, depth) in _runs(r, foot, cut)) {
      final start = mounted ? depth + 34 : (depth + i + 3).roundToDouble();
      if (start + 5 * n > length / 2) continue;
      ops
        ..save()
        ..transform(mx);
      for (var k = 0; k < n; k++) {
        final x = start + 5 * k;
        ops.drawRect(Rect.fromLTRB(x, outer, x + stroke, i), cuts);
      }
      ops.restore();
    }
  }
  final p = _pitchOf(frame, pitch);
  if (p > 0) {
    final reserve = mounted ? 36.0 : 13.0;
    for (final (mx, length, flat, far, near) in _edges(r, foot, cut)) {
      if (!flat) continue;
      ops
        ..save()
        ..transform(mx)
        ..translate(0, _bandAxis);
      _wideRun(
        ops,
        frame,
        p,
        length,
        near + reserve + 5,
        far + reserve + 5,
        m,
        c.lacquer,
        quiet: quiet,
      );
      ops.restore();
    }
    if (split == 0 && r.height > 2 * (d + (mounted ? 48 : 28))) {
      // A keystone at each side's middle, turned to face in.
      for (final (x, turn) in [(_bandAxis, 1.0), (r.width - _bandAxis, -1.0)]) {
        ops
          ..save()
          ..translate(x, r.height / 2)
          ..transform(_m4(0, turn, -turn, 0, 0, 0));
        _wideStone(ops, frame, m, c.lacquer);
        ops.restore();
      }
    }
  }
  if (split > 0) _splitSides(ops, r, i, m);
  if (mounted) {
    _mounts(ops, r, cut, mount, i, m, fill, foot: foot, direction: direction);
  }
}

// The wide bands across an app bar's band: the strings, the motifs out
// from the keystone at the middle, a split rail's break in the lower
// string.
void _drawWideBand(
  _Ops ops,
  Rect b,
  LacquerColors c,
  LacquerFrame frame,
  LacquerPitch pitch,
  LacquerStructure structure,
) {
  final m = _Metal(c.metal, c);
  final cx = b.center.dx.roundToDouble();
  ops.drawRect(Rect.fromLTRB(b.left, b.top + 1, b.right, b.top + 2.5), m.solid);
  if (structure == LacquerStructure.splitRail) {
    final y = b.bottom - 1.5;
    ops
      ..drawLine(Offset(b.left, y), Offset(cx - 15, y), m.stroke(1))
      ..drawLine(Offset(cx + 15, y), Offset(b.right, y), m.stroke(1))
      ..drawPath(
        _lozenge(cx - 15, b.bottom - 2.5, 3.4, 1.9)
          ..addPath(_lozenge(cx + 15, b.bottom - 2.5, 3.4, 1.9), Offset.zero),
        m.solid,
      );
  } else {
    ops.drawRect(
      Rect.fromLTRB(b.left, b.bottom - 2, b.right, b.bottom - 1),
      m.solid,
    );
  }
  if (frame == LacquerFrame.ribbed) {
    for (final dx in [-5.0, 0.0, 5.0]) {
      ops.drawRect(
        Rect.fromLTRB(cx + dx, b.top + 2.5, cx + dx + 1, b.bottom - 2),
        m.solid,
      );
    }
  }
  final p = _pitchOf(frame, pitch);
  if (p > 0) {
    ops
      ..save()
      ..translate(b.left, b.center.dy + 0.2)
      ..scale(1, 0.84);
    _wideRun(ops, frame, p, b.width, 4, 4, m, c.lacquer, quiet: false);
    ops.restore();
  }
}
