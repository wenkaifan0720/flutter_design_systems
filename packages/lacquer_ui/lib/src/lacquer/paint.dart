// Lacquer's materials, painted: the brass fill, the inlaid line, the
// turned knob, the cabochon, the engraved check, the lozenge chain, the
// Deco step and its double brass stringing, the sunburst fan, the
// eggshell mosaic band, the zigzag band, the speed lines, shagreen and
// ebony, the focus mark (lines inlaid at a part's ends) and the field's
// polished band.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'theme.dart';

/// The brass fill: lit at its top, shaded at its foot.
Shader lacquerBrassShader(LacquerColors c, Rect rect) => ui.Gradient.linear(
  rect.topCenter,
  rect.bottomCenter,
  [c.metalLight, c.metal, c.metalDark],
  lacquerBrassStops(c),
);

/// Where the brass fill's lit top, its metal and its shaded foot fall, top
/// to foot. In light mode the light text sits on the metal or darker, never on the
/// lit top, so they read across the middle where text stands.
List<double> lacquerBrassStops(LacquerColors c) =>
    c.brightness == ui.Brightness.dark ? const [0, 0.5, 1] : const [0, 0.3, 1];

/// Paints [path] in brass.
void lacquerPaintBrass(
  Canvas canvas,
  Path path,
  LacquerColors c, {
  double t = 1,
}) {
  final rect = path.getBounds();
  final paint = Paint()..shader = lacquerBrassShader(c, rect);
  if (t < 1) {
    canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, t));
    canvas.drawPath(path, paint);
    canvas.restore();
  } else {
    canvas.drawPath(path, paint);
  }
}

/// The slim line inlaid [inset] inside [outer]: a rect, or a rounded rect
/// concentric with [radius].
void lacquerPaintInlay(
  Canvas canvas,
  Rect outer,
  Color color, {
  double inset = 3,
  double radius = 0,
  double stroke = 1,
}) {
  if (color.a == 0) return;
  final r = outer.deflate(inset + stroke / 2);
  if (r.width <= 0 || r.height <= 0) return;
  canvas.drawRRect(
    RRect.fromRectAndRadius(r, Radius.circular(math.max(0, radius - inset))),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color,
  );
}

/// Two slim lines rising from their middle at [rect]'s start and end
/// ([t] how far they have risen): a button's and a chip's keyboard focus.
void lacquerPaintEndLines(
  Canvas canvas,
  Rect rect,
  Color color,
  double t, {
  double inset = 8,
  double stroke = 1.5,
  double reach = 0.5,
}) {
  if (t <= 0.01) return;
  final half = rect.height * reach / 2 * t;
  final paint = Paint()
    ..color = color.withValues(alpha: color.a * math.min(1, t * 1.6))
    ..strokeWidth = stroke;
  for (final x in [rect.left + inset, rect.right - inset]) {
    canvas.drawLine(
      Offset(x, rect.center.dy - half),
      Offset(x, rect.center.dy + half),
      paint,
    );
  }
}

/// The shape a small part's focus overlay takes.
enum LacquerOverlayShape {
  /// A rounded square round a checkbox.
  roundedSquare,

  /// A disc round a radio.
  disc,

  /// A pool along a switch's track.
  capsule,

  /// A band inside a field, brightest at its start.
  band,

  /// An oval behind a tab's label.
  oval,
}

/// A polished brass overlay in [shape] round (or inside, for a band) [rect],
/// [t] how far it has come up. A quiet state layer, fainter than a line by
/// design.
void lacquerPaintOverlay(
  Canvas canvas,
  Rect rect,
  LacquerOverlayShape shape,
  Color color,
  double t, {
  TextDirection direction = TextDirection.ltr,
  double radius = 3,
  double strength = 1,
}) {
  if (t <= 0.01) return;
  final a = color.a * t * strength;
  final grow = 0.82 + 0.18 * t;
  switch (shape) {
    case LacquerOverlayShape.band:
      final ltr = direction == TextDirection.ltr;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()
          ..shader = ui.Gradient.linear(
            ltr ? rect.centerLeft : rect.centerRight,
            ltr ? rect.centerRight : rect.centerLeft,
            [
              color.withValues(alpha: a * 0.42),
              color.withValues(alpha: a * 0.16),
              color.withValues(alpha: 0),
            ],
            const [0, 0.5, 1],
          ),
      );
    case LacquerOverlayShape.roundedSquare:
    case LacquerOverlayShape.capsule:
      // A pool of polish in the part's own outline, its edge soft.
      final pad = (shape == LacquerOverlayShape.capsule ? 7.0 : 6.0) * grow;
      final outer = rect.inflate(pad);
      final r = shape == LacquerOverlayShape.capsule
          ? outer.shortestSide / 2
          : radius + pad;
      canvas.drawRRect(
        RRect.fromRectAndRadius(outer, Radius.circular(r)),
        Paint()
          ..color = color.withValues(alpha: a * 0.5)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.2 * grow),
      );
    case LacquerOverlayShape.disc:
      final r = (rect.shortestSide / 2 + 9) * grow;
      canvas.drawCircle(
        rect.center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            rect.center,
            r,
            [
              color.withValues(alpha: a * 0.62),
              color.withValues(alpha: a * 0.3),
              color.withValues(alpha: 0),
            ],
            const [0, 0.6, 1],
          ),
      );
    case LacquerOverlayShape.oval:
      final oval = Rect.fromCenter(
        center: rect.center,
        width: (rect.width + 44) * grow,
        height: (rect.height + 22) * grow,
      );
      canvas.save();
      canvas.translate(oval.center.dx, oval.center.dy);
      canvas.scale(1, oval.height / oval.width);
      canvas.drawCircle(
        Offset.zero,
        oval.width / 2,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            oval.width / 2,
            [
              color.withValues(alpha: a * 0.5),
              color.withValues(alpha: a * 0.22),
              color.withValues(alpha: 0),
            ],
            const [0, 0.55, 1],
          ),
      );
      canvas.restore();
  }
}

/// The same as [LacquerOverlayShape].
@Deprecated('Use LacquerOverlayShape. This was deprecated in lacquer_ui 4.1.0.')
enum LacquerWashShape {
  /// The same as [LacquerOverlayShape.roundedSquare].
  roundedSquare,

  /// The same as [LacquerOverlayShape.disc].
  disc,

  /// The same as [LacquerOverlayShape.capsule].
  capsule,

  /// The same as [LacquerOverlayShape.band].
  band,

  /// The same as [LacquerOverlayShape.oval].
  oval;

  /// This shape as a [LacquerOverlayShape].
  LacquerOverlayShape get overlayShape => LacquerOverlayShape.values[index];
}

/// The same as [lacquerPaintOverlay].
@Deprecated('Use lacquerPaintOverlay. This was deprecated in lacquer_ui 4.1.0.')
void lacquerPaintWash(
  Canvas canvas,
  Rect rect,
  LacquerWashShape shape,
  Color color,
  double t, {
  TextDirection direction = TextDirection.ltr,
  double radius = 3,
  double strength = 1,
}) => lacquerPaintOverlay(
  canvas,
  rect,
  shape.overlayShape,
  color,
  t,
  direction: direction,
  radius: radius,
  strength: strength,
);

/// The slider's thumb: a turned brass knob, [r] across, held by a tick at
/// each cardinal point inside its border, an ebony pin at its heart. [off] 1
/// dulls it.
void lacquerPaintTurnedThumb(
  Canvas canvas,
  Offset c0,
  double r,
  LacquerColors c, {
  double off = 0,
}) {
  lacquerPaintKnob(canvas, c0, r, c, off: off);
  final dull = off > 0.5;
  final tick = Paint()
    ..strokeWidth = 1
    ..color = dull ? Color.lerp(c.background, c.text, 0.3)! : c.metalDark;
  for (var k = 0; k < 4; k++) {
    final d = Offset.fromDirection(k * math.pi / 2);
    canvas.drawLine(c0 + d * (r - 1.5), c0 + d * (r - 4.5), tick);
  }
  canvas.drawCircle(
    c0,
    2.2,
    Paint()..color = dull ? Color.lerp(c.background, c.text, 0.1)! : c.ebony,
  );
  if (!dull) canvas.drawCircle(c0, 0.9, Paint()..color = c.metalLight);
}

/// A turned brass knob: concentric turnings, a border and a glint at the top
/// start. [off] dulls it (a switch at rest).
void lacquerPaintKnob(
  Canvas canvas,
  Offset centre,
  double radius,
  LacquerColors c, {
  double off = 0,
  TextDirection direction = TextDirection.ltr,
}) {
  final metal = Color.lerp(c.metal, _dull(c.metal), off)!;
  final light = Color.lerp(c.metalLight, _dull(c.metalLight), off)!;
  final rim = Color.lerp(const Color(0xFF000000), metal, 0.6)!;
  // A soft shadow under it, falling away from the light.
  canvas.drawCircle(
    centre.translate(0, 1),
    radius,
    Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
  );
  canvas.drawCircle(centre, radius, Paint()..color = rim);
  canvas.drawCircle(centre, radius - 1, Paint()..color = metal);
  final rings = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.6
    ..color = light.withValues(alpha: 0.75);
  for (var r = radius - 2.4; r > 1; r -= 1.8) {
    canvas.drawCircle(centre, r, rings);
  }
  final s = direction == TextDirection.ltr ? -1.0 : 1.0;
  final glint = centre.translate(s * radius * 0.28, -radius * 0.36);
  canvas.drawCircle(
    glint,
    radius * 0.32,
    Paint()
      ..shader = ui.Gradient.radial(glint, radius * 0.32, [
        const Color(0xBFFFFFFF).withValues(alpha: 0.75 * (1 - off * 0.6)),
        const Color(0x00FFFFFF),
      ]),
  );
}

Color _dull(Color x) {
  final hsl = HSLColor.fromColor(x);
  return hsl
      .withSaturation(hsl.saturation * 0.2)
      .withLightness(hsl.lightness * 0.75)
      .toColor();
}

/// A red cabochon set at [centre]: the chosen radio.
void lacquerPaintCabochon(
  Canvas canvas,
  Offset centre,
  double radius,
  LacquerColors c, {
  double t = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  if (t <= 0.01) return;
  final r = radius * (0.4 + 0.6 * t);
  final (lit, deep) = c.stone;
  canvas.drawCircle(
    centre,
    r,
    Paint()
      ..shader = ui.Gradient.radial(
        centre.translate(0, r * 0.2),
        r,
        [lit, deep],
        const [0, 0.85],
      ),
  );
  final s = direction == TextDirection.ltr ? -1.0 : 1.0;
  final glint = centre.translate(s * r * 0.3, -r * 0.4);
  canvas.drawCircle(
    glint,
    r * 0.3,
    Paint()
      ..shader = ui.Gradient.radial(glint, r * 0.3, [
        const Color(0xCCFFFFFF),
        const Color(0x00FFFFFF),
      ]),
  );
}

/// An engraved check on a brass plate, drawn to [t] along its stroke.
void lacquerPaintCheck(
  Canvas canvas,
  Rect plate,
  Color color,
  double t, {
  bool mixed = false,
  bool dark = true,
  @Deprecated('Use dark. This was deprecated in lacquer_ui 4.1.0.') bool? night,
}) {
  dark = night ?? dark;
  if (t <= 0.01) return;
  final w = plate.width;
  final path = Path();
  if (mixed) {
    path
      ..moveTo(plate.left + w * 0.28, plate.center.dy)
      ..lineTo(plate.left + w * (0.28 + 0.44 * t), plate.center.dy);
  } else {
    final a = Offset(plate.left + w * 0.27, plate.top + w * 0.52);
    final b = Offset(plate.left + w * 0.43, plate.top + w * 0.67);
    final d = Offset(plate.left + w * 0.74, plate.top + w * 0.33);
    final first = (b - a).distance;
    final total = first + (d - b).distance;
    final at = total * t;
    path.moveTo(a.dx, a.dy);
    if (at <= first) {
      final p = Offset.lerp(a, b, at / first)!;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(b.dx, b.dy);
      final p = Offset.lerp(b, d, (at - first) / (total - first))!;
      path.lineTo(p.dx, p.dy);
    }
  }
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  // The engraving's lit lip below the cut.
  canvas.drawPath(
    path.shift(const Offset(0, 1)),
    stroke..color = const Color(0x8CFFFFFF),
  );
  canvas.drawPath(path, stroke..color = color);
}

/// A lozenge [size] wide centred on [centre].
Path lacquerLozengePath(Offset centre, Size size) => Path()
  ..moveTo(centre.dx, centre.dy - size.height / 2)
  ..lineTo(centre.dx + size.width / 2, centre.dy)
  ..lineTo(centre.dx, centre.dy + size.height / 2)
  ..lineTo(centre.dx - size.width / 2, centre.dy)
  ..close();

/// A Deco fan standing on [base] (its foot's middle), [width] wide: three
/// arcs, eleven rays and a lozenge at its hub.
void lacquerPaintFan(
  Canvas canvas,
  Offset base,
  double width,
  Color color, {
  double stroke = 1,
}) {
  final k = width / 72;
  canvas.save();
  canvas.translate(base.dx - 36 * k, base.dy - 35.5 * k);
  canvas.scale(k);
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke / k
    ..color = color;
  for (final r in const [33.0, 25.0, 17.0]) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(36, 35), radius: r),
      math.pi,
      math.pi,
      false,
      line,
    );
  }
  for (var i = 0; i < 11; i++) {
    final a = math.pi + math.pi * (i + 1) / 12;
    final from = const Offset(36, 35) + Offset(math.cos(a), math.sin(a)) * 9;
    final to = const Offset(36, 35) + Offset(math.cos(a), math.sin(a)) * 33;
    canvas.drawLine(from, to, line);
  }
  canvas.drawLine(const Offset(2, 35.5), const Offset(70, 35.5), line);
  canvas.drawPath(
    lacquerLozengePath(const Offset(36, 31), const Size(8, 8)),
    Paint()..color = color,
  );
  canvas.restore();
}

/// The vermilion seal: a square stone with a white border and an
/// exclamation, [size] wide, centred on [centre].
void lacquerPaintSeal(Canvas canvas, Offset centre, double size, Color seal) {
  final k = size / 20;
  final r = Rect.fromCenter(center: centre, width: 18 * k, height: 18 * k);
  canvas.drawRRect(
    RRect.fromRectAndRadius(r, Radius.circular(3.5 * k)),
    Paint()..color = seal,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(r.deflate(2 * k), Radius.circular(2 * k)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 * k
      ..color = const Color(0x8CFFFFFF),
  );
  canvas.drawLine(
    Offset(centre.dx, centre.dy - 4.8 * k),
    Offset(centre.dx, centre.dy + 1.4 * k),
    Paint()
      ..strokeWidth = 2.2 * k
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFFFFF),
  );
  canvas.drawCircle(
    Offset(centre.dx, centre.dy + 4.6 * k),
    1.3 * k,
    Paint()..color = const Color(0xFFFFFFFF),
  );
}

/// The Deco step round [rect]: each corner stepped twice, [cut] the steps'
/// whole extent, alike on all four. With [foot] false the bottom corners
/// stay square (a sheet at the screen's foot); with [open] too the path
/// leaves the bottom edge undrawn, for stringing.
Path lacquerDecoPath(
  Rect rect,
  double cut, {
  bool foot = true,
  bool open = false,
}) {
  final c = math.max(0.0, math.min(cut, rect.shortestSide / 2));
  return lacquerCutPath(rect, BorderRadius.circular(c), foot: foot, open: open);
}

/// The outline round [rect] with each corner cut as [step] says, [cuts]
/// each corner's depth (a corner's `x` along the top or the bottom edge,
/// its `y` along the side). Cuts that overrun a side scale down together,
/// as a rounded rectangle's radii do. With [foot] false the bottom corners
/// stay square; with [open] too the path leaves the bottom edge undrawn.
Path lacquerCutPath(
  Rect rect,
  BorderRadius cuts, {
  LacquerStep step = LacquerStep.setback,
  bool foot = true,
  bool open = false,
}) {
  final l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
  var tl = cuts.topLeft, tr = cuts.topRight;
  var br = foot ? cuts.bottomRight : Radius.zero;
  var bl = foot ? cuts.bottomLeft : Radius.zero;
  double d(double v) => math.max(0.0, v);
  tl = Radius.elliptical(d(tl.x), d(tl.y));
  tr = Radius.elliptical(d(tr.x), d(tr.y));
  br = Radius.elliptical(d(br.x), d(br.y));
  bl = Radius.elliptical(d(bl.x), d(bl.y));
  var k = 1.0;
  void fit(double length, double a, double b) {
    if (a + b > length && a + b > 0) k = math.min(k, length / (a + b));
  }

  fit(rect.width, tl.x, tr.x);
  fit(rect.width, bl.x, br.x);
  fit(rect.height, tl.y, bl.y);
  fit(rect.height, tr.y, br.y);
  if (k < 1) {
    tl = tl * k;
    tr = tr * k;
    br = br * k;
    bl = bl * k;
  }
  final p = Path();
  if (!foot && open) {
    p.moveTo(l, b);
  } else {
    p.moveTo(l, b - bl.y);
  }
  // Each corner from the edge the path comes along to the one it leaves
  // by: [vertical] first when it comes along a side.
  void corner(
    double kx,
    double ky,
    double sx,
    double sy,
    Radius depth, {
    required bool vertical,
    bool last = false,
  }) {
    final dx = depth.x, dy = depth.y;
    if (dx == 0 || dy == 0) {
      if (!last) p.lineTo(kx, ky);
      return;
    }
    final a = vertical ? Offset(kx, ky + sy * dy) : Offset(kx + sx * dx, ky);
    final z = vertical ? Offset(kx + sx * dx, ky) : Offset(kx, ky + sy * dy);
    p.lineTo(a.dx, a.dy);
    switch (step) {
      case LacquerStep.setback:
        if (vertical) {
          p
            ..lineTo(kx + sx * (dx / 2), ky + sy * dy)
            ..lineTo(kx + sx * (dx / 2), ky + sy * (dy / 2))
            ..lineTo(kx + sx * dx, ky + sy * (dy / 2));
        } else {
          p
            ..lineTo(kx + sx * dx, ky + sy * (dy / 2))
            ..lineTo(kx + sx * (dx / 2), ky + sy * (dy / 2))
            ..lineTo(kx + sx * (dx / 2), ky + sy * dy);
        }
      case LacquerStep.notch:
        p.lineTo(kx + sx * dx, ky + sy * dy);
      case LacquerStep.clip:
        break;
    }
    if (!last) p.lineTo(z.dx, z.dy);
  }

  corner(l, t, 1, 1, tl, vertical: true);
  corner(r, t, -1, 1, tr, vertical: false);
  if (foot) {
    corner(r, b, -1, -1, br, vertical: true);
    corner(l, b, 1, -1, bl, vertical: false, last: true);
    p.close();
  } else if (open) {
    p.lineTo(r, b);
  } else {
    p
      ..lineTo(r, b)
      ..close();
  }
  return p;
}

/// Where the inner line of the double stringing runs, in from the edge.
const double lacquerStringingInset = 6.25;

/// Double brass stringing inside [rect], stepped with its [cut] corners: a
/// line and a half at the edge and a hairline [lacquerStringingInset] in, the
/// fill showing between them (Ruhlmann's stringing round a panel).
void lacquerPaintStringing(
  Canvas canvas,
  Rect rect,
  double cut,
  Color color, {
  bool foot = true,
  double outer = 1.5,
  double inner = 1,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter
    ..color = color;
  canvas.drawPath(
    lacquerDecoPath(rect.deflate(outer / 2), cut, foot: foot, open: !foot),
    paint..strokeWidth = outer,
  );
  final inside = rect.deflate(lacquerStringingInset);
  if (inside.width <= cut || inside.height <= cut) return;
  canvas.drawPath(
    lacquerDecoPath(
      foot
          ? inside
          : Rect.fromLTRB(inside.left, inside.top, inside.right, rect.bottom),
      cut,
      foot: foot,
      open: !foot,
    ),
    paint..strokeWidth = inner,
  );
}

/// A sunburst fan rising from [hub] (the centre of a top edge), [radius]
/// tall: thirteen brass rays on a lacquer half-disc of [backing], an arc
/// along their tips and a stepped plinth at their foot. Symmetric about its
/// middle ray. One per surface.
void lacquerPaintSunburst(
  Canvas canvas,
  Offset hub,
  double radius,
  LacquerColors c, {
  required Color backing,
}) {
  final r = radius;
  canvas.drawArc(
    Rect.fromCircle(center: hub, radius: r + 1),
    math.pi,
    math.pi,
    true,
    Paint()..color = backing,
  );
  const n = 13;
  const step = math.pi / n;
  final rays = Path();
  for (var i = 0; i < n; i++) {
    final a0 = math.pi + i * step + step * 0.25;
    final a1 = a0 + step * 0.5;
    rays
      ..moveTo(hub.dx, hub.dy)
      ..lineTo(hub.dx + r * math.cos(a0), hub.dy + r * math.sin(a0))
      ..lineTo(hub.dx + r * math.cos(a1), hub.dy + r * math.sin(a1))
      ..close();
  }
  canvas.drawPath(
    rays,
    Paint()
      ..shader = ui.Gradient.linear(hub.translate(0, -r), hub, [
        c.metalLight,
        c.metalDark,
      ]),
  );
  canvas.drawArc(
    Rect.fromCircle(center: hub.translate(0, -0.5), radius: r),
    math.pi,
    math.pi,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * r / 20
      ..color = c.metal,
  );
  final k = r / 20;
  final plinth = Path()
    ..moveTo(hub.dx - 9 * k, hub.dy)
    ..lineTo(hub.dx - 9 * k, hub.dy - 4 * k)
    ..lineTo(hub.dx - 5 * k, hub.dy - 4 * k)
    ..lineTo(hub.dx - 5 * k, hub.dy - 8 * k)
    ..lineTo(hub.dx + 5 * k, hub.dy - 8 * k)
    ..lineTo(hub.dx + 5 * k, hub.dy - 4 * k)
    ..lineTo(hub.dx + 9 * k, hub.dy - 4 * k)
    ..lineTo(hub.dx + 9 * k, hub.dy)
    ..close();
  canvas.drawPath(plinth, Paint()..color = c.metal);
}

// One 48 by 12 tile of crushed eggshell (coquille d'œuf): sixteen pieces,
// each a tone (0 the palest, 2 the deepest).
const List<(int, List<double>)> _shell = [
  (1, [0, 0, 4.35, 0, 6.59, 7.30, 0, 6.54]),
  (1, [4.35, 0, 10.78, 0, 11.62, 6.06, 6.59, 7.30]),
  (0, [10.78, 0, 18.84, 0, 19.09, 4.60, 11.62, 6.06]),
  (0, [18.84, 0, 23.86, 0, 22.53, 6.09, 19.09, 4.60]),
  (1, [23.86, 0, 30.11, 0, 30.56, 4.52, 22.53, 6.09]),
  (0, [30.11, 0, 35.07, 0, 35.62, 4.70, 30.56, 4.52]),
  (2, [35.07, 0, 40.51, 0, 41.73, 6.56, 35.62, 4.70]),
  (1, [40.51, 0, 48, 0, 48, 6.40, 41.73, 6.56]),
  (1, [0, 6.40, 6.59, 7.30, 7.42, 12, 0, 12]),
  (2, [6.59, 7.30, 11.62, 6.06, 13.14, 12, 7.42, 12]),
  (0, [11.62, 6.06, 19.09, 4.60, 18.09, 12, 13.14, 12]),
  (1, [19.09, 4.60, 22.53, 6.09, 22.65, 12, 18.09, 12]),
  (1, [22.53, 6.09, 30.56, 4.52, 30.51, 12, 22.65, 12]),
  (1, [30.56, 4.52, 35.62, 4.70, 35.72, 12, 30.51, 12]),
  (2, [35.62, 4.70, 41.73, 6.56, 42.66, 12, 35.72, 12]),
  (0, [41.73, 6.56, 48, 6.40, 48, 12, 42.66, 12]),
];

final List<Path> _shellTones = () {
  final tones = [Path(), Path(), Path()];
  for (final (tone, xy) in _shell) {
    final piece = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      piece.lineTo(xy[i], xy[i + 1]);
    }
    piece.close();
    tones[tone].addPath(piece, Offset.zero);
  }
  return tones;
}();

final Path _shellJoints = () {
  final all = Path();
  for (final tone in _shellTones) {
    all.addPath(tone, Offset.zero);
  }
  return all;
}();

// Crushed eggshell set in the ebony: small angular chips in the shell's
// three ivories, scattered on a fixed pattern so a part draws the same
// every time.
void _paintEggshellChips(Canvas canvas, Rect r, LacquerColors c, double t) {
  final (mid, deep, _) = c.eggshellMosaic;
  final tones = [
    for (final tone in [c.eggshell, mid, deep])
      Paint()..color = tone.withValues(alpha: tone.a * t),
  ];
  var seed = 7;
  double next() {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed / 0x7fffffff;
  }

  for (var y = r.top + 1.5; y < r.bottom; y += 5) {
    for (
      var x = r.left + 1.5 + (y ~/ 5).isOdd.hashCode % 2 * 2.5;
      x < r.right;
      x += 5
    ) {
      final cx = x + next() * 2, cy = y + next() * 2;
      final s = 1.2 + next() * 1.3;
      final a = next() * math.pi;
      final path = Path();
      for (var k = 0; k < 4; k++) {
        final ang = a + k * math.pi / 2 + (next() - 0.5) * 0.6;
        final d = s * (0.7 + next() * 0.4);
        final p = Offset(cx + d * math.cos(ang), cy + d * math.sin(ang));
        k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), tones[(next() * 3).floor().clamp(0, 2)]);
    }
  }
}

// Amboyna's burl in the ebony: small curled knots, each a few rings round a
// dark eye, in the ebony's lighter figure, on a fixed pattern.
void _paintBurl(Canvas canvas, Rect r, LacquerColors c, double t) {
  final figure = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8
    ..color = c.ebonyGrain.withValues(alpha: c.ebonyGrain.a * t);
  final eye = Paint()
    ..color = Color.lerp(c.ebony, c.ebonyGrain, 0.7)!.withValues(alpha: t);
  var seed = 11;
  double next() {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed / 0x7fffffff;
  }

  for (var y = r.top + 3; y < r.bottom + 3; y += 7) {
    for (
      var x = r.left + 3 + next() * 3;
      x < r.right + 3;
      x += 8 + next() * 3
    ) {
      final o = Offset(x, y + (next() - 0.5) * 3);
      canvas.drawCircle(o, 0.8, eye);
      for (final k in [1.8, 3.0]) {
        final start = next() * 2 * math.pi;
        canvas.drawArc(
          Rect.fromCenter(center: o, width: 2 * k * 1.3, height: 2 * k),
          start,
          math.pi * (1.1 + next() * 0.6),
          false,
          figure,
        );
      }
    }
  }
}

/// The eggshell mosaic band across [band], under a brass line: pieces of
/// crushed eggshell in three ivories with dark joints, laid out from the
/// band's centre and mirrored, so both halves match. A band only: never
/// behind text.
void lacquerPaintEggshellBand(Canvas canvas, Rect band, LacquerColors c) {
  final (mid, deep, joint) = c.eggshellMosaic;
  final tones = [c.eggshell, mid, deep];
  final k = band.height / 12;
  final tile = 48 * k;
  canvas.save();
  canvas.clipRect(band);
  canvas.drawRect(band, Paint()..color = joint);
  final fills = [for (final t in tones) Paint()..color = t];
  final joints = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9
    ..color = joint;
  final centre = band.center.dx;
  for (var x = 0.0; x < band.width / 2 + tile; x += tile) {
    for (final side in const [1.0, -1.0]) {
      canvas.save();
      canvas.translate(centre + side * x, band.top);
      canvas.scale(side * k, k);
      for (var i = 0; i < 3; i++) {
        canvas.drawPath(_shellTones[i], fills[i]);
      }
      canvas.drawPath(_shellJoints, joints..strokeWidth = 0.9 / k);
      canvas.restore();
    }
  }
  canvas.restore();
  canvas.drawLine(
    band.topLeft,
    band.topRight,
    Paint()
      ..strokeWidth = 1
      ..color = c.metal,
  );
}

/// The band under an app bar: ebony between two brass lines, a brass
/// zigzag along it, fading out alike at both ends.
void lacquerPaintZigzagBand(Canvas canvas, Rect band, LacquerColors c) {
  canvas.saveLayer(band, Paint());
  canvas.drawRect(band, Paint()..color = c.ebony);
  final line = Paint()
    ..strokeWidth = 1
    ..color = c.metal;
  canvas.drawLine(
    band.topLeft.translate(0, 0.5),
    band.topRight.translate(0, 0.5),
    line,
  );
  canvas.drawLine(
    band.bottomLeft.translate(0, -0.5),
    band.bottomRight.translate(0, -0.5),
    line,
  );
  final hi = band.top + 2.5, lo = band.bottom - 2.5;
  final zig = Path();
  // A peak stands at the centre; the teeth run out alike either side.
  final centre = band.center.dx;
  final from = centre - ((centre - band.left) / 12).ceil() * 12;
  zig.moveTo(from, hi);
  for (var x = from; x < band.right + 12; x += 12) {
    zig
      ..lineTo(x + 6, lo)
      ..lineTo(x + 12, hi);
  }
  canvas.drawPath(
    zig,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.miter
      ..color = c.metal,
  );
  canvas.drawRect(
    band,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = ui.Gradient.linear(
        band.centerLeft,
        band.centerRight,
        const [
          Color(0x00000000),
          Color(0xFF000000),
          Color(0xFF000000),
          Color(0x00000000),
        ],
        const [0, 0.14, 0.86, 1],
      ),
  );
  canvas.restore();
}

/// Three speed lines across [rect] (a line and two hairlines), running
/// out at its end: a section's rule.
void lacquerPaintSpeedLines(
  Canvas canvas,
  Rect rect,
  Color color, {
  TextDirection direction = TextDirection.ltr,
}) {
  final ltr = direction == TextDirection.ltr;
  final paint = Paint()
    ..shader = ui.Gradient.linear(
      ltr ? rect.centerLeft : rect.centerRight,
      ltr ? rect.centerRight : rect.centerLeft,
      [color, color, color.withValues(alpha: 0)],
      const [0, 0.8, 1],
    );
  final y = rect.center.dy - 5.5;
  canvas.drawRect(Rect.fromLTWH(rect.left, y + 2, rect.width, 2), paint);
  canvas.drawRect(Rect.fromLTWH(rect.left, y + 6, rect.width, 1), paint);
  canvas.drawRect(Rect.fromLTWH(rect.left, y + 9, rect.width, 1), paint);
}

/// Shagreen (galuchat) filling [shape]: its green with a fine grain of
/// paler dots ([LacquerGrain.none]: the green alone).
void lacquerPaintShagreen(
  Canvas canvas,
  RRect shape,
  LacquerColors c, {
  double t = 1,
  LacquerGrain grain = LacquerGrain.ebonyGaluchat,
}) {
  if (t <= 0.01) return;
  if (grain == LacquerGrain.none) {
    canvas.drawRRect(shape, Paint()..color = c.shagreen.withValues(alpha: t));
    return;
  }
  canvas.save();
  canvas.clipRRect(shape);
  canvas.drawRRect(shape, Paint()..color = c.shagreen.withValues(alpha: t));
  final big = Paint()
    ..color = Color.lerp(
      c.shagreen,
      const Color(0xFFFFFFFF),
      0.22,
    )!.withValues(alpha: t);
  final small = Paint()
    ..color = Color.lerp(
      c.shagreen,
      const Color(0xFFFFFFFF),
      0.13,
    )!.withValues(alpha: t);
  final r = shape.outerRect;
  for (var y = r.top + 2; y < r.bottom; y += 4) {
    for (var x = r.left + 2; x < r.right; x += 4) {
      canvas.drawCircle(Offset(x, y), 0.9, big);
      canvas.drawCircle(Offset(x + 2, y + 2), 0.6, small);
    }
  }
  canvas.restore();
}

/// Ebony filling [shape] in [grain]'s figure: Macassar's slanting grain,
/// crushed eggshell set in it, amboyna's curled knots, or the ebony alone.
void lacquerPaintEbony(
  Canvas canvas,
  RRect shape,
  LacquerColors c, {
  double t = 1,
  LacquerGrain grain = LacquerGrain.ebonyGaluchat,
}) {
  if (t <= 0.01) return;
  if (grain == LacquerGrain.none) {
    canvas.drawRRect(shape, Paint()..color = c.ebony.withValues(alpha: t));
    return;
  }
  canvas.save();
  canvas.clipRRect(shape);
  canvas.drawRRect(shape, Paint()..color = c.ebony.withValues(alpha: t));
  final r = shape.outerRect;
  if (grain == LacquerGrain.coquilleDOeuf) {
    _paintEggshellChips(canvas, r, c, t);
    canvas.restore();
    return;
  }
  if (grain == LacquerGrain.amboyna) {
    _paintBurl(canvas, r, c, t);
    canvas.restore();
    return;
  }
  final lines = Paint()..strokeWidth = 1;
  final lean = r.height * 0.18;
  var i = 0;
  for (var x = r.left - lean; x < r.right + lean; x += 4, i++) {
    lines.color =
        (i.isEven ? c.ebonyGrain : Color.lerp(c.ebony, c.ebonyGrain, 0.5)!)
            .withValues(alpha: t);
    canvas.drawLine(Offset(x, r.bottom), Offset(x + lean, r.top), lines);
  }
  canvas.restore();
}
