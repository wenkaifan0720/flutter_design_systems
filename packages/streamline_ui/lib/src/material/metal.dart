// Streamline's three materials on a canvas: chrome, enamel and catalin, and
// the one lamp they reflect. Internal: parts paint through a [Metal] made from
// the theme in force.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'paint.dart';
import 'touch.dart';

/// The painters for one theme.
class Metal {
  /// The painters for [theme], lit from the top start of [rtl]'s reading.
  Metal(this.theme, {this.rtl = false})
    : colors = theme.colors,
      night = theme.colors.brightness == Brightness.dark;

  /// The [Metal] for the theme and the reading direction in force.
  factory Metal.of(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final key = (theme, rtl);
    final cached = _cache[key];
    if (cached != null) return cached;
    if (_cache.length > 8) _cache.clear();
    return _cache[key] = Metal(theme, rtl: rtl);
  }

  static final Map<(StreamlineThemeData, bool), Metal> _cache = {};

  /// Whether the page reads right to left: the light then falls from the
  /// top right, so chrome's glints sit at the top-right corner.
  final bool rtl;

  /// The theme the painters draw in.
  final StreamlineThemeData theme;

  /// The theme's palette.
  final StreamlineColors colors;

  /// Whether this is the Space night.
  final bool night;

  /// The theme's effects.
  StreamlineEffects get effects => theme.effects;

  /// Chrome's finish.
  StreamlineFinish get finish => effects.finish;

  /// Cards, panels and bars.
  Color get enamel => colors.enamel;

  /// The dark gap a part is set in.
  Color get gapColor => colors.well;

  /// Legends engraved in chrome.
  Color get engraveInk => colors.engraved;

  /// The lamp behind a focused part.
  Color get focusLamp => colors.lamp;

  /// The lamp's core, where it lights a light surface most (cream, chrome,
  /// catalin, enamel): deep amber by day.
  Color get focusCore => colors.lampCore;

  /// The colour of on and chosen.
  Color get accent => colors.accent;

  /// Custard catalin.
  Color get neutral => colors.neutral;

  /// What chrome's speculars are made of: the sun by day, the cream lamps by
  /// Space night.
  Color get spec => colors.highlight;

  // ---- chrome

  /// Chrome trim's reflection from top to foot: sky, an eased horizon, the
  /// dark ground, one warm bounce.
  (List<Color>, List<double>) chromeRamp([StreamlineFinish? f]) =>
      switch (f ?? finish) {
        StreamlineFinish.mirror => (
          night
              ? const [
                  Color(0xFF2C3554),
                  Color(0xFF2A3351),
                  Color(0xFF3A4362),
                  Color(0xFF4E5573),
                  Color(0xFF12172B),
                  Color(0xFF1A2038),
                  Color(0xFF8E7E60),
                  Color(0xFF5F5545),
                ]
              : const [
                  Color(0xFFDCE5EC),
                  Color(0xFFFFFFFF),
                  Color(0xFFD0D7DD),
                  Color(0xFF7E868E),
                  Color(0xFF2E343A),
                  Color(0xFF4A5158),
                  Color(0xFFB9C0C6),
                  Color(0xFF8A9299),
                ],
          const [0.0, 0.3, 0.42, 0.52, 0.62, 0.78, 0.92, 1.0],
        ),
        StreamlineFinish.satin =>
          night
              ? (
                  const [
                    Color(0xFF5E6786),
                    Color(0xFFB3A88C),
                    Color(0xFF525B7A),
                    Color(0xFF2B3250),
                    Color(0xFF252C47),
                    Color(0xFF8E7D5E),
                  ],
                  const [0.0, 0.13, 0.36, 0.62, 0.82, 1.0],
                )
              : (
                  const [
                    Color(0xFFF3F5F7),
                    Color(0xFFE2E7EB),
                    Color(0xFFA2AAB2),
                    Color(0xFF8C949C),
                    Color(0xFFC3C9CE),
                  ],
                  const [0.0, 0.34, 0.6, 0.8, 1.0],
                ),
        StreamlineFinish.brushed => (
          night
              ? const [
                  Color(0xFF545D7B),
                  Color(0xFF3C4463),
                  Color(0xFF2F3653),
                  Color(0xFF4E4D55),
                ]
              : const [
                  Color(0xFFEEF1F3),
                  Color(0xFFC9CED3),
                  Color(0xFFADB4BA),
                  Color(0xFFBEC4C9),
                ],
          const [0.0, 0.55, 0.86, 1.0],
        ),
      };

  /// Small parts on satin take the brushed ramp.
  StreamlineFinish finishFor(double height) =>
      finish == StreamlineFinish.satin && height < 34
      ? StreamlineFinish.brushed
      : finish;

  static const List<double> _chromeStops = [
    0.0,
    0.34,
    0.47,
    0.48,
    0.56,
    0.8,
    0.93,
    1.0,
  ];

  /// The finish's reflection sampled, for parts that take single tones from
  /// it (skirts, rings, a lip).
  late final List<Color> chrome = () {
    final (cs, ss) = chromeRamp();
    return [for (final t in _chromeStops) rampAt(cs, ss, t)];
  }();

  /// The colour of the ramp [cs] at [ss] at [t].
  static Color rampAt(List<Color> cs, List<double> ss, double t) {
    for (var i = 0; i < ss.length - 1; i++) {
      if (t <= ss[i + 1]) {
        final span = ss[i + 1] - ss[i];
        return Color.lerp(
          cs[i],
          cs[i + 1],
          span == 0 ? 0 : ((t - ss[i]) / span).clamp(0.0, 1.0),
        )!;
      }
    }
    return cs.last;
  }

  /// Chrome trim's reflection over [r].
  Paint chromePaint(Rect r) {
    final (cs, ss) = chromeRamp(finishFor(r.height));
    return vgrad(r, cs, ss);
  }

  /// The lamp caught in chrome: a crisp short highlight [inset] inside [r]'s
  /// edge, round the top-start corner (top right in [rtl]) and along the top
  /// for [length], brightest where the corner meets the top, tapering at
  /// both ends.
  void glint(
    Canvas c,
    RRect r, {
    double inset = 1,
    double length = 30,
    double weight = 1.5,
    double strength = 1,
  }) {
    if (strength <= 0) return;
    if (rtl) {
      // The light falls from the top right: the glint at that corner.
      c
        ..save()
        ..translate(2 * r.center.dx, 0)
        ..scale(-1, 1);
      _glint(c, _mirror(r), inset, length, weight, strength);
      c.restore();
      return;
    }
    _glint(c, r, inset, length, weight, strength);
  }

  static RRect _mirror(RRect r) => RRect.fromLTRBAndCorners(
    r.left,
    r.top,
    r.right,
    r.bottom,
    topLeft: r.trRadius,
    topRight: r.tlRadius,
    bottomLeft: r.brRadius,
    bottomRight: r.blRadius,
  );

  void _glint(
    Canvas c,
    RRect r,
    double inset,
    double length,
    double weight,
    double strength,
  ) {
    final rad = math.max(1.0, r.tlRadius.x - inset);
    final o = Offset(r.left + inset + rad, r.top + inset + rad);
    final edge =
        (Path()
              ..addArc(
                Rect.fromCircle(center: o, radius: rad),
                math.pi,
                math.pi * 0.5,
              )
              ..lineTo(
                math.max(
                  o.dx,
                  r.right - inset - math.max(1.0, r.trRadius.x - inset),
                ),
                r.top + inset,
              ))
            .computeMetrics()
            .first;
    final span = rad * math.pi * 0.34 + length;
    final from = (rad * math.pi * 0.16).clamp(
      0.0,
      math.max(0.0, edge.length - span),
    );
    const n = 18;
    final paint = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < n; i++) {
      final a = edge.getTangentForOffset(from + span * i / n)!.position;
      final b = edge.getTangentForOffset(from + span * (i + 1) / n)!.position;
      // Peak a third of the way along: where the corner turns into the top.
      final u = (i + 0.5) / n;
      final k = math.sin(
        math.pi * (u < 0.35 ? u / 0.7 : 0.5 + (u - 0.35) / 1.3),
      );
      paint
        ..strokeWidth = weight * (0.3 + 0.7 * k)
        ..color = withA(spec, (night ? 0.9 : 1) * k * strength);
      c.drawLine(a, b, paint);
    }
  }

  /// A chrome bezel round [r] with a rolled inner lip; returns the face.
  RRect bezel(Canvas c, RRect r, double w, {double shadow = 1}) {
    softShadow(
      c,
      r,
      blur: 8,
      dy: 3,
      color: Color.fromRGBO(0, 0, 0, (night ? 0.6 : 0.28) * shadow),
    );
    c.drawRRect(r, chromePaint(r.outerRect));
    final lip = r.deflate(w * 0.45);
    final (cs, ss) = chromeRamp(finishFor(r.height));
    c.drawRRect(
      lip,
      vgrad(
        lip.outerRect,
        cs.reversed.toList(),
        ss.reversed.map((s) => 1 - s).toList(),
      ),
    );
    c.drawRRect(
      r.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x55101418),
    );
    if (r.width > 26 && w > 2) {
      glint(
        c,
        r,
        inset: w * 0.3,
        length: math.min(r.width * 0.22, 34.0),
        weight: math.min(1.7, w * 0.45),
      );
    }
    return r.deflate(w);
  }

  /// A seat cut into a surface's enamel: a shadowed recess with a thin chrome
  /// line at the cut; returns the face.
  RRect seat(Canvas c, RRect r, {double depth = 1, Color? ground}) {
    c.drawRRect(
      r.deflate(0.7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = chromePaint(r.outerRect).shader,
    );
    final well = r.deflate(1.4);
    c.drawRRect(
      well,
      fill(darken(ground ?? enamel, (night ? 0.45 : 0.3) * depth)),
    );
    innerShadowAll(
      c,
      well,
      2.4,
      Color.fromRGBO(
        0,
        0,
        0,
        (night ? 0.8 : 0.45) * math.min(1.0, depth * 1.6),
      ),
      dy: 1.4,
    );
    return r.deflate(3.4);
  }

  /// A bezel on the page or a seat on a framed surface; returns the face.
  /// Focus: the lamp behind spills past the foot and lights the rim from
  /// below; the face keeps its own colour.
  RRect frame(
    Canvas c,
    RRect r,
    double w,
    bool seated, {
    double shadow = 1,
    double focus = 0,
  }) {
    if (focus > 0) footLamp(c, r, focus);
    final face = seated ? seat(c, r) : bezel(c, r, w, shadow: shadow);
    if (focus > 0) {
      // A seat's chrome lip is thin: its lamp spills a little onto the
      // ground round it, so that it reads at 3:1 there too. By day a small
      // part's lamp would be only a lip at its foot: it climbs higher up the
      // rim and spills a little further below, still from below.
      final small = !night && r.height < 40;
      final lit = !seated
          ? r
          : small
          ? r.inflate(2.2).shift(const Offset(0, 0.9))
          : r.inflate(1.5);
      rimLamp(c, lit, face, focus, from: small ? 0.1 : 0.3);
    }
    return face;
  }

  /// Focus: lamp light spilling past a part's foot.
  void footLamp(Canvas c, RRect r, double focus) {
    final glow = effects.lampGlow;
    if (glow <= 0) return;
    c.drawRRect(
      r.shift(const Offset(0, 3)),
      Paint()
        ..color = withA(focusLamp, 0.55 * focus * glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  /// Focus: the rim between [outer] and [inner] lit from below, the light
  /// starting [from] down the rim (0 its top, 1 its foot).
  void rimLamp(
    Canvas c,
    RRect outer,
    RRect inner,
    double focus, {
    double from = 0.3,
  }) {
    c.save();
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(outer)
        ..addRRect(inner),
    );
    c.drawRect(
      outer.outerRect,
      vgrad(
        outer.outerRect,
        [
          withA(focusLamp, 0),
          withA(focusLamp, 0.4 * focus),
          // The core at the lower edge: what reads at 3:1 by day.
          withA(focusCore, 0.95 * focus),
        ],
        [from, (1 + from) / 2, 1],
      ),
    );
    c.restore();
  }

  /// The dark gap a piece of hardware is set in; for focus the lamp behind
  /// lights it from below and spills a little past its foot.
  void gap(Canvas c, RRect r, double focus, {double shadow = 1}) {
    softShadow(
      c,
      r,
      blur: 6,
      dy: 2,
      color: Color.fromRGBO(0, 0, 0, (night ? 0.5 : 0.22) * shadow),
    );
    c.drawRRect(r, fill(gapColor));
    if (focus > 0) {
      final glow = effects.lampGlow;
      if (glow > 0) {
        c.drawRRect(
          r.shift(const Offset(0, 3)),
          Paint()
            ..color = withA(focusLamp, 0.42 * focus * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
      }
      c.drawRRect(
        r,
        vgrad(
          r.outerRect,
          [
            withA(focusLamp, 0),
            withA(focusLamp, 0.35 * focus),
            withA(focusLamp, 0.95 * focus),
          ],
          const [0.25, 0.6, 1],
        ),
      );
    }
    c.drawRRect(
      r.inflate(0.6).shift(const Offset(0, 0.7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = night ? const Color(0x1FFFFFFF) : const Color(0x8CFFFFFF),
    );
  }

  // ---- catalin

  /// A catalin face: cast resin with depth and a narrow polish. It travels
  /// into its bezel when pressed or latched; the lamp's reflection follows a
  /// mouse pointer over it ([StreamlineEffects.glossReflection]).
  void catalin(Canvas c, RRect face, Color base, PV v, {double latch = 0}) {
    final travel = 1.6 * v.press + 1.2 * latch;
    final dim = 0.07 * v.press + 0.05 * latch;
    final f = face.shift(Offset(0, travel.clamp(0.0, 3.0)));
    c.save();
    c.clipRRect(face);
    c.drawRRect(
      f,
      vgrad(
        f.outerRect,
        [
          lighten(base, 0.16 - dim),
          darken(base, dim),
          darken(base, 0.12 + dim),
        ],
        const [0, 0.55, 1],
      ),
    );
    c.drawRRect(
      f,
      radial(f.center, f.longestSide * 0.6, [
        withA(lighten(base, 0.5), 0.22),
        withA(base, 0),
      ]),
    );
    final gloss = RRect.fromLTRBAndCorners(
      f.left + 3,
      f.top + 1.5,
      f.right - 3,
      f.top + f.height * 0.24,
      topLeft: f.tlRadius,
      topRight: f.trRadius,
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    c.drawRRect(
      gloss,
      vgrad(gloss.outerRect, [
        const Color(0x4DFFFFFF),
        const Color(0x00FFFFFF),
      ]),
    );
    innerShadowTop(
      c,
      face,
      1.5 + 3.5 * (v.press + latch).clamp(0.0, 1.0),
      Color.fromRGBO(0, 0, 0, 0.28 + 0.22 * v.press),
    );
    streak(c, f, v, gloss: true);
    c.restore();
  }

  // ---- chrome plates a legend sits on

  // The horizon is low so the engraving reads on the calm middle.
  List<Color> get _plate => night
      ? const [
          Color(0xFF2B3453),
          Color(0xFF2A3351),
          Color(0xFF3B4463),
          Color(0xFF4F5674),
          Color(0xFF12162A),
          Color(0xFF1A2036),
          Color(0xFF7D6E55),
          Color(0xFF5E5444),
        ]
      : const [
          Color(0xFFE6EDF2),
          Color(0xFFFFFFFF),
          Color(0xFFD9DFE4),
          Color(0xFF8A929A),
          Color(0xFF30363C),
          Color(0xFF5E666D),
          Color(0xFFC6CBD0),
          Color(0xFF9DA4AA),
        ];

  /// A chrome plate's reflection; [shift] moves its horizon (a press drops
  /// it).
  (List<Color>, List<double>) plateRamp(double shift) {
    switch (finish) {
      case StreamlineFinish.satin:
        final h = (0.66 + shift).clamp(0.4, 0.86);
        if (night) {
          return (
            const [
              Color(0xFF5C6585),
              Color(0xFFB9AD8F),
              Color(0xFF545D7C),
              Color(0xFF2F3654),
              Color(0xFF272D48),
              Color(0xFF8A7A5C),
            ],
            [
              0.0,
              0.12 + shift,
              0.34 + shift,
              h,
              math.min(0.97, h + 0.16),
              1.0,
            ].map((v) => v.clamp(0.0, 1.0)).toList(),
          );
        }
        return (
          const [
            Color(0xFFF5F7F9),
            Color(0xFFE7EBEE),
            Color(0xFFB4BBC1),
            Color(0xFF9EA6AD),
            Color(0xFFC9CED2),
          ],
          [0.0, (0.3 + shift).clamp(0.0, h), h, math.min(0.97, h + 0.16), 1.0],
        );
      case StreamlineFinish.brushed:
        final d = (-shift * 0.6).clamp(0.0, 0.2);
        final cs = night
            ? const [
                Color(0xFF535C7A),
                Color(0xFF414A69),
                Color(0xFF363D5A),
                Color(0xFF45464F),
              ]
            : const [
                Color(0xFFF0F3F5),
                Color(0xFFD8DDE1),
                Color(0xFFC0C6CB),
                Color(0xFFCDD2D6),
              ];
        return (
          [for (final c in cs) darken(c, d)],
          [0.0, (0.6 + shift).clamp(0.2, 0.85), 0.9, 1.0],
        );
      case StreamlineFinish.mirror:
        final h = (0.72 + shift).clamp(0.1, 0.9);
        // White passes into light grey from mid-face, through mid grey into
        // the dark, and rises gently to the bounce: no band edge anywhere.
        final s = [
          0.0,
          math.min(0.26 + shift, h - 0.3),
          h - 0.22,
          h - 0.04,
          h + 0.08,
          h + 0.16,
          math.max(h + 0.22, 0.96),
          1.0,
        ];
        return (_plate, s.map((v) => v.clamp(0.0, 1.0)).toList());
    }
  }

  /// A chrome plate's reflection over [r], its horizon moved by [shift].
  Paint platePaint(Rect r, {double shift = 0}) {
    final (cs, ss) = plateRamp(shift);
    return vgrad(r, cs, ss);
  }

  // ---- the lamp's reflection under a mouse pointer

  // Eight stops, as the mirror plate has: drawn the way the plate is.
  static const List<double> _bellStops = [
    0.0,
    0.16,
    0.3,
    0.42,
    0.58,
    0.7,
    0.84,
    1.0,
  ];

  /// exp(-((u - 0.5) / 0.2)^2), lowered to 0 at both ends.
  static final List<double> _bell = [
    for (final u in _bellStops)
      ((math.exp(-math.pow((u - 0.5) / 0.2, 2)) - math.exp(-6.25)) /
              (1 - math.exp(-6.25)))
          .clamp(0.0, 1.0),
  ];

  /// The lamp's reflection: one upright streak, wide and soft at its sides,
  /// exactly under the pointer.
  ///
  /// In chrome, a mirror, each band of the face is lifted toward the lamp in
  /// one pass: lifting by s and fading that in by the bell is the lamp's
  /// colour at s times the bell. Cream on navy shows far more than white on
  /// silver, so by Space night it is half as strong.
  ///
  /// In a key's [gloss] its light adds to the face's own (see [_glossDose]).
  /// In a window's [glass], over a dial that fills most of a field, it is the
  /// gloss's strength in the chrome's way: brighter, it would be a bar there.
  ///
  /// [at] puts its middle elsewhere than the pointer: on a knob the pointer
  /// is beside.
  void streak(
    Canvas c,
    RRect f,
    PV v, {
    bool gloss = false,
    bool glass = false,
    double? at,
  }) {
    final t = v.touch;
    final strength = gloss || glass
        ? effects.glossReflection
        : effects.reflection;
    if (strength <= 0 || t == null || t.hover <= 0.01) return;
    final x = at ?? t.pos.dx;
    final w = (f.width * 0.1).clamp(8.0, 20.0);
    final s = gloss
        ? _glossDose(f.width)
        : strength * (night ? 0.5 * 0.45 : 0.55);
    c.drawRRect(
      f,
      Paint()
        ..blendMode = gloss ? BlendMode.plus : BlendMode.srcOver
        ..shader = LinearGradient(
          colors: [for (final q in _bell) withA(spec, q * s * t.hover)],
          stops: _bellStops,
        ).createShader(Rect.fromLTRB(x - 3 * w, f.top, x + 3 * w, f.bottom)),
    );
  }

  /// The lamp's reflection in flat enamel with no rim to stand in (a row, a
  /// text key, a drum): the streak's light gone soft at its ends too, under
  /// the pointer. On a low face it keeps to the middle and is gone before the
  /// edges over and under it, which nothing else shows.
  void spot(Canvas c, RRect f, PV v) {
    final t = v.touch;
    if (effects.glossReflection <= 0 || t == null || t.hover <= 0.01) return;
    final s = _glossDose(f.width) * t.hover;
    final wide = f.height.clamp(36.0, 60.0);
    final high = math.min(wide, 0.64 * f.height);
    // How far from the middle its own middle may go.
    final play = math.max(0.0, f.height / 2 - high);
    final middle = f.center.dy;
    c.drawRRect(
      f,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [for (final q in _bell.skip(4)) withA(spec, q * s)],
          [for (final u in _bellStops.skip(4)) 2 * u - 1],
          TileMode.clamp,
          (Matrix4.translationValues(
            t.pos.dx.clamp(f.left, f.right),
            t.pos.dy.clamp(middle - play, middle + play),
            0,
          )..scaleByDouble(wide, high, 1, 1)).storage,
        ),
    );
  }

  // The opacity of the lamp's light added to a glossy face [width] wide. Its
  // peak lifts a pale face and a dark one alike, by day and by night: 24
  // levels of 255 where the face is 40 wide or less, 17 where it is 120 or
  // more, since a small key shows less of the reflection.
  double _glossDose(double width) {
    final levels = 24 - 7 * ((width - 40) / 80).clamp(0.0, 1.0);
    final scale =
        effects.glossReflection / StreamlineEffects.standard.glossReflection;
    final brightest = math.max(spec.r, math.max(spec.g, spec.b)) * 255;
    return math.min(1, scale * levels / (brightest * _bell[4]));
  }

  // ---- hardware

  /// A legend cut into chrome: dark in the groove, lit on its lower lip.
  TextStyle engraved({double? size}) => theme.textTheme.legend.copyWith(
    color: engraveInk,
    fontSize: size,
    shadows: [
      if (night)
        const Shadow(offset: Offset(0, -0.8), color: Color(0xB3000000))
      else
        const Shadow(offset: Offset(0, 1), color: Color(0xA6FFFFFF)),
    ],
  );

  /// [text] in [style], centred on [center].
  void label(Canvas c, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  /// The travel of a chrome key into its gap.
  static double plateTravel(PV v) => (1.8 * v.press).clamp(0.0, 1.8);

  /// A chrome plate in its gap: it travels in when pressed and its horizon
  /// drops with it.
  void chromeKey(Canvas c, RRect r, PV v) {
    gap(c, r, v.focus);
    final f = r.deflate(2.6).shift(Offset(0, plateTravel(v)));
    c.save();
    c.clipRRect(r.deflate(1.1));
    c.drawRRect(f, platePaint(f.outerRect, shift: 0.1 * v.press));
    streak(c, f, v);
    glint(
      c,
      f,
      inset: 2.2,
      length: math.min(f.width * 0.24, 32.0),
      weight: 1.4,
    );
    c.drawRRect(
      f.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = vgrad(
          f.outerRect,
          [
            withA(spec, night ? 0.75 : 0.9),
            withA(spec, 0),
            withA(spec, 0),
            const Color(0x59000000),
          ],
          const [0, 0.3, 0.7, 1],
        ).shader,
    );
    if (v.press > 0) {
      c.drawRRect(f, fill(Color.fromRGBO(0, 0, 0, 0.07 * v.press)));
    }
    c.restore();
  }

  /// A faceted jewel lamp in a chrome bezel: coloured glass, dim when off,
  /// lit from behind when on. [color] is the glass; the accent when null.
  /// [glow] scales the light it throws round it (a row of large lamps side
  /// by side throws less each).
  void jewel(
    Canvas c,
    Offset o,
    double r,
    double lit, {
    Color? color,
    double dash = 0,
    double glow = 1,
  }) {
    final col = color ?? (night ? accent : const Color(0xFFE0362C));
    if (lit > 0 && glow > 0) {
      c.drawCircle(
        o,
        r * 3.4,
        radial(
          o,
          r * 3.4,
          [
            withA(lighten(col, 0.3), 0.95 * lit * glow * effects.lampGlow),
            withA(col, 0.45 * lit * glow * effects.lampGlow),
            withA(col, 0),
          ],
          const [0, 0.4, 1],
        ),
      );
    }
    c.drawCircle(
      o,
      r + 1.9,
      radial(o - Offset(r * 0.4, r * 0.5), r * 2.2, [
        chrome[0],
        chrome[2],
        chrome[3],
      ]),
    );
    c.drawCircle(o, r + 0.5, fill(darken(gapColor, 0.1)));
    final smoke = Color.lerp(
      night ? const Color(0xFF3E4458) : const Color(0xFF62656C),
      col,
      0.08,
    )!;
    final hi = Color.lerp(
      lighten(smoke, 0.34),
      Color.lerp(col, const Color(0xFFFFEBC0), 0.6)!,
      lit,
    )!;
    final mid = Color.lerp(
      smoke,
      Color.lerp(col, const Color(0xFFFFE0A0), 0.25)!,
      lit,
    )!;
    final lo = Color.lerp(darken(smoke, 0.38), col, lit)!;
    const n = 8;
    Offset at(int i, double rad) {
      final a = i * 2 * math.pi / n + math.pi / n;
      return o + Offset(math.cos(a), math.sin(a)) * rad;
    }

    // Eight facets round a flat table, lit from the top start.
    for (var i = 0; i < n; i++) {
      final facet = Path()
        ..moveTo(at(i, r).dx, at(i, r).dy)
        ..lineTo(at(i + 1, r).dx, at(i + 1, r).dy)
        ..lineTo(at(i + 1, r * 0.52).dx, at(i + 1, r * 0.52).dy)
        ..lineTo(at(i, r * 0.52).dx, at(i, r * 0.52).dy)
        ..close();
      final face = (i + 0.5) * 2 * math.pi / n + math.pi / n;
      final facing = (1 + math.cos(face + 2.36)) / 2;
      c.drawPath(facet, fill(Color.lerp(lo, hi, facing)!));
    }
    final table = Path()
      ..addPolygon([for (var i = 0; i < n; i++) at(i, r * 0.52)], true);
    c.drawPath(
      table,
      radial(o - Offset(r * 0.2, r * 0.25), r * 0.7, [
        Color.lerp(mid, hi, 0.6)!,
        mid,
      ]),
    );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = withA(const Color(0xFFFFFFFF), 0.22 + 0.2 * lit);
    for (var i = 0; i < n; i++) {
      c.drawLine(at(i, r * 0.52), at(i, r), edge);
    }
    c.drawPath(table, edge);
    if (lit > 0) {
      c.drawCircle(
        o,
        r * 0.6,
        radial(o, r * 0.6, [
          withA(const Color(0xFFFFFFFF), 0.45 * lit),
          withA(const Color(0xFFFFFFFF), 0),
        ]),
      );
    }
    if (dash > 0) {
      // A tell-tale: the lens is dark but for a dash, lit from behind.
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(center: o, width: r * 1.6, height: r * 0.42),
        Radius.circular(r * 0.21),
      );
      c
        ..drawRRect(
          bar.inflate(0.8),
          fill(Color.fromRGBO(0, 0, 0, 0.45 * dash)),
        )
        ..drawRRect(
          bar,
          vgrad(bar.outerRect, [
            withA(Color.lerp(col, const Color(0xFFFFF1D0), 0.75)!, dash),
            withA(Color.lerp(col, const Color(0xFFFFE0A0), 0.35)!, dash),
          ]),
        );
    }
    c.drawCircle(
      o - Offset(r * 0.32, r * 0.38),
      r * 0.16,
      fill(withA(const Color(0xFFFFFFFF), 0.75 + 0.25 * lit)),
    );
  }

  /// The push-latch at [t] (0 out, 1 latched in) in [s]: a chrome cap with a
  /// jewel, standing proud of its gap or held a step down in it. The jewel
  /// is lit by [lit] (by default [t]); [mixed] shows a lit dash on a dark
  /// jewel instead, for a group only partly chosen.
  void latch(
    Canvas c,
    Size s,
    PV v,
    double t, {
    Color? jewelColor,
    double? lit,
    double mixed = 0,
  }) {
    final base = rr(
      Rect.fromCenter(center: s.center(Offset.zero), width: 40, height: 40),
      10,
    );
    gap(c, base, v.focus);
    final inner = base.deflate(2.6);
    // Out: the cap stands proud, its chrome skirt showing. In: it sits a step
    // down in the gap; a press drives it to the stop.
    const skirt = 7.0;
    final d = math.max(5.4 * t, 6.6 * v.press);
    c.save();
    c.clipRRect(inner);
    final face = RRect.fromLTRBR(
      inner.left,
      inner.top + d,
      inner.right,
      inner.bottom - skirt + d,
      const Radius.circular(7),
    );
    final side = Rect.fromLTRB(
      inner.left + 1,
      face.bottom - 5,
      inner.right - 1,
      inner.bottom,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(side, const Radius.circular(6)),
      vgrad(side, [chrome[3], chrome[2], darken(chrome[3], 0.3)]),
    );
    c.drawRRect(
      face,
      platePaint(face.outerRect, shift: 0.05 * t + 0.06 * v.press),
    );
    c.drawRRect(
      face.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = vgrad(
          face.outerRect,
          [
            withA(spec, night ? 0.7 : 0.85),
            withA(spec, 0),
            const Color(0x4D000000),
          ],
          const [0, 0.45, 1],
        ).shader,
    );
    jewel(
      c,
      face.center,
      7.5,
      (lit ?? t).clamp(0.0, 1.0),
      color: jewelColor,
      dash: mixed,
    );
    // Sunk in the gap, the cap's top is shaded by the gap's mouth.
    final sunk = (d / 5.4).clamp(0.0, 1.0);
    if (sunk > 0) {
      innerShadowTop(
        c,
        inner,
        1 + 4 * sunk,
        Color.fromRGBO(0, 0, 0, 0.5 * sunk),
      );
    }
    // The lamp's reflection lies over the cap and its jewel.
    streak(c, face, v);
    c.restore();
  }

  /// A spun-metal cap: fine rings, and two bright wedges where the turning
  /// marks face the light.
  void spun(Canvas c, Offset o, double r) {
    final (hi, mid, lo) = switch (finish) {
      StreamlineFinish.mirror =>
        night
            ? (
                const Color(0xFFCDBB95),
                const Color(0xFF4C5574),
                const Color(0xFF1B2139),
              )
            : (
                const Color(0xFFFFFFFF),
                const Color(0xFFB9C1C8),
                const Color(0xFF737C85),
              ),
      StreamlineFinish.satin =>
        night
            ? (
                const Color(0xFFC4B48F),
                const Color(0xFF525B7A),
                const Color(0xFF2A314C),
              )
            : (
                const Color(0xFFF8FAFB),
                const Color(0xFFC8CED3),
                const Color(0xFF9BA3AA),
              ),
      StreamlineFinish.brushed =>
        night
            ? (
                const Color(0xFF7A7467),
                const Color(0xFF4A5372),
                const Color(0xFF3B4362),
              )
            : (
                const Color(0xFFEFF2F4),
                const Color(0xFFD0D5D9),
                const Color(0xFFB4BBC1),
              ),
    };
    c.drawCircle(
      o,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [mid, hi, mid, lo, mid, hi, mid, lo, mid],
          stops: const [0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1],
          transform: const GradientRotation(-math.pi * 0.62),
        ).createShader(Rect.fromCircle(center: o, radius: r)),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    for (var k = 0.18; k < 1; k += 0.11) {
      ring.color = k * 100 % 2 < 1
          ? const Color(0x14000000)
          : const Color(0x1FFFFFFF);
      c.drawCircle(o, r * k, ring);
    }
  }

  /// A knurled chrome knob from above: diamond knurl round the rim, a turned
  /// face in the middle. Focus: the lamp behind it glows from under its
  /// foot. A mouse over its control: the lamp's reflection on it, under the
  /// pointer where the pointer is over it, through its middle elsewhere.
  void knurled(Canvas c, Offset o, double r, PV v) {
    if (v.focus > 0) {
      if (night) {
        // Full strength up to the knob's edge, a little below its centre,
        // then fading out: it reads at 3:1 on the navy round the knob.
        final at = o.translate(0, 3);
        c.drawCircle(
          at,
          r + 10,
          radial(
            at,
            r + 10,
            [
              withA(focusLamp, 0.55 * v.focus),
              withA(focusLamp, 0.55 * v.focus),
              withA(focusLamp, 0),
            ],
            [0, r / (r + 10), 1],
          ),
        );
      } else {
        // Centred below the knob: the core shows past its lower edge only,
        // fading to nothing by its top.
        final at = o.translate(0, 6);
        c.drawCircle(
          at,
          r + 7,
          radial(
            at,
            r + 7,
            [
              withA(focusCore, 0.9 * v.focus),
              withA(focusCore, 0.9 * v.focus),
              withA(focusLamp, 0.5 * v.focus),
              withA(focusLamp, 0),
            ],
            [0, (r - 3) / (r + 7), (r + 2) / (r + 7), 1],
          ),
        );
      }
    }
    final lift = -0.9 * v.press;
    c.drawCircle(
      o + Offset(0.8, 2.4 + 1.6 * lift),
      r,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, night ? 0.6 : 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.6 + 1.4 * lift),
    );
    c.drawCircle(
      o,
      r,
      radial(o - Offset(r * 0.3, r * 0.4), r * 1.5, [
        chrome[0],
        chrome[2],
        chrome[3],
      ]),
    );
    final rim = Paint()..strokeWidth = 0.9;
    for (var i = 0; i < 40; i++) {
      final b = i * math.pi * 2 / 40;
      final p0 = o + Offset(math.cos(b), math.sin(b)) * (r * 0.72);
      final p1 = o + Offset(math.cos(b + 0.16), math.sin(b + 0.16)) * (r - 0.5);
      final p2 = o + Offset(math.cos(b - 0.16), math.sin(b - 0.16)) * (r - 0.5);
      rim.color = const Color(0x47000000);
      c.drawLine(p0, p1, rim);
      rim.color = const Color(0x4DFFFFFF);
      c.drawLine(p0, p2, rim);
    }
    final face = r * 0.68;
    spun(c, o, face);
    c
      ..drawCircle(
        o,
        face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x4D000000),
      )
      ..drawCircle(
        o,
        face * 0.45,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = const Color(0x26000000),
      );
    final t = v.touch;
    if (t != null) {
      streak(
        c,
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: o, radius: r),
          Radius.circular(r),
        ),
        v,
        at: (t.pos.dx - o.dx).abs() < r ? null : o.dx,
      );
    }
  }

  /// The dark slot a slider's knob runs in, cut in the enamel ([seated])
  /// or in its own bezel. A lamp under the slot shows through its glass
  /// from the start edge to the x [litTo] ([fromEnd]: from the end edge,
  /// right to left), or from the x [litFrom] to [litTo] for a range, [lit]
  /// bright, through [glass] (the accent's when null).
  RRect slot(
    Canvas c,
    RRect r,
    bool seated, {
    double lit = 0,
    double? litFrom,
    double? litTo,
    bool fromEnd = false,
    Color? glass,
  }) {
    final inner = seated ? seat(c, r) : bezel(c, r, 2.4, shadow: 0.5);
    c.drawRRect(inner, fill(colors.slot));
    if (lit > 0) {
      final to = (litTo ?? (fromEnd ? inner.left : inner.right)).clamp(
        inner.left,
        inner.right,
      );
      final from = litFrom?.clamp(inner.left, inner.right);
      final g = from != null
          ? Rect.fromLTRB(from, inner.top, to, inner.bottom)
          : fromEnd
          ? Rect.fromLTRB(to, inner.top, inner.right, inner.bottom)
          : Rect.fromLTRB(inner.left, inner.top, to, inner.bottom);
      c
        ..save()
        ..clipRRect(inner)
        ..drawRect(
          g,
          // The accent lit through glass: at least 3:1 on the empty slot.
          vgrad(g, [
            withA(lighten(glass ?? colors.litAccent, 0.12), lit),
            withA(glass ?? colors.litAccent, lit),
            withA(darken(glass ?? colors.litAccent, 0.05), lit),
          ]),
        )
        ..restore();
    }
    innerShadowAll(c, inner, 2.2, const Color(0x99000000), dy: 1.4);
    return inner;
  }

  /// A field's window: glass over a printed dial in a chrome bezel (or a
  /// seat). Keyboard focus, or the caret, lights the dial from below; an
  /// error lights a red jewel at its end, on the middle of the window or,
  /// in a window of several lines, [errorLine] below its top: the middle of
  /// the first line. The glass catches the room along its top; a mouse
  /// pointer brings the lamp's reflection, in the glass's gloss.
  RRect window(
    Canvas c,
    RRect outer,
    PV v,
    bool seated, {
    bool error = false,
    bool rtl = false,
    double? errorLine,
  }) {
    final face = frame(c, outer, 3.4, seated);
    c.drawRRect(face, fill(colors.dial));
    if (v.focus > 0) {
      const warm = Color(0xFFFFB347);
      final deep = night ? accent : const Color(0xFFFF8A3D);
      // By day the lower edge deepens to the lamp's core, which reads at
      // 3:1 on the dial in greyscale; by Space night the accent glows, as
      // strongly as reads at 3:1 on the navy dial.
      c
        ..save()
        ..clipRRect(face)
        ..drawRRect(
          face,
          vgrad(face.outerRect, [
            withA(warm, 0),
            withA(warm, 0.3 * v.focus),
            withA(deep, (night ? 0.8 : 0.42) * v.focus),
            if (!night) withA(focusCore, 0.95 * v.focus),
          ], night ? const [0.15, 0.7, 1] : const [0.15, 0.6, 0.82, 1]),
        )
        ..restore();
    }
    innerShadowAll(
      c,
      face,
      2.6,
      Color.fromRGBO(0, 0, 0, night ? 0.75 : 0.32),
      dy: 1.6,
    );
    final sky = RRect.fromLTRBR(
      face.left + 8,
      face.top + 2,
      face.right - 8,
      face.top + 7,
      const Radius.circular(4),
    );
    c.drawRRect(
      sky,
      vgrad(sky.outerRect, [
        night ? const Color(0x10FFFFFF) : const Color(0x40FFFFFF),
        const Color(0x00FFFFFF),
      ]),
    );
    streak(c, face, v, glass: true);
    if (error) {
      final x = rtl ? face.left + 15 : face.right - 15;
      final y = errorLine == null
          ? face.center.dy
          : math.min(outer.top + errorLine, face.center.dy);
      jewel(c, Offset(x, y), 4.6, 1, color: colors.error);
    }
    return face;
  }

  /// An instrument's window: dark glass over the dial in a chrome bezel (or
  /// a seat), for figures lit from behind. The glass catches the room along
  /// its top. Returns the glass.
  RRect instrument(Canvas c, RRect outer, bool seated) {
    final face = frame(c, outer, 3.4, seated);
    c.drawRRect(
      face,
      vgrad(face.outerRect, [
        lighten(colors.slot, night ? 0.04 : 0.07),
        colors.slot,
      ]),
    );
    innerShadowAll(
      c,
      face,
      3,
      Color.fromRGBO(0, 0, 0, night ? 0.8 : 0.6),
      dy: 1.6,
    );
    // The room's glare along the top of the glass: brightest at the middle
    // of its upper edge, fading out to its sides and its foot.
    final glare = night ? 0.09 : 0.2;
    final top = Offset(face.center.dx, face.top + 1);
    final across = face.width / 2 - 4;
    final down = math.min(13.0, face.height * 0.4);
    c
      ..save()
      ..clipRRect(face)
      ..drawRect(
        Rect.fromLTRB(face.left, face.top, face.right, top.dy + down),
        Paint()
          ..shader = ui.Gradient.radial(
            top,
            across,
            [
              withA(const Color(0xFFFFFFFF), glare),
              withA(const Color(0xFFFFFFFF), glare * 0.45),
              const Color(0x00FFFFFF),
            ],
            const [0, 0.5, 1],
            TileMode.clamp,
            (Matrix4.diagonal3Values(
              1,
              down / across,
              1,
            )..setTranslationRaw(0, top.dy * (1 - down / across), 0)).storage,
          ),
      )
      ..restore();
    return face;
  }

  /// Figures behind an [instrument]'s glass: lit from behind, or dim with
  /// the lamp off (still 4.5:1 on the dark glass).
  Color figures({required bool lit}) =>
      lit ? backlit : Color.lerp(backlit, colors.slot, 0.4)!;

  /// A round chrome rod along [r], seen from the side and lit from above:
  /// a dark seam where it meets the enamel, the sky and one bright line on
  /// its upper half, the ground and a warm bounce under it.
  void rod(Canvas c, Rect r) {
    c.drawRect(
      r,
      vgrad(
        r,
        [
          chrome[4],
          chrome[0],
          spec,
          chrome[2],
          chrome[4],
          chrome[6],
          chrome[5],
        ],
        const [0, 0.16, 0.32, 0.5, 0.72, 0.9, 1],
      ),
    );
    final seam = Paint()
      ..color = night ? const Color(0x99000000) : const Color(0x59000000);
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, 0.7), seam)
      ..drawRect(Rect.fromLTWH(r.left, r.bottom - 0.7, r.width, 0.7), seam);
  }

  /// The room a field's error jewel takes at its end.
  static const double windowJewelRoom = 22;

  /// An enamel panel in a chrome bezel [w] wide; returns its face.
  RRect panel(Canvas c, RRect r, double w) {
    final face = bezel(c, r, w);
    c.drawRRect(
      face,
      vgrad(face.outerRect, [
        lighten(enamel, night ? 0.03 : 0.25),
        enamel,
        darken(enamel, 0.04),
      ]),
    );
    innerShadowTop(c, face, 2, const Color(0x22000000));
    return face;
  }

  /// [n] chrome speed lines across [at], [gap] apart and [h] thick.
  void speedLines(
    Canvas c,
    Rect at, {
    int n = 3,
    double gap = 4.5,
    double h = 1.8,
  }) {
    for (var i = 0; i < n; i++) {
      final band = Rect.fromLTWH(at.left, at.top + i * gap, at.width, h);
      c.drawRect(
        band,
        vgrad(
          band,
          [chrome[0], chrome[3], chrome[chrome.length - 2]],
          const [0, 0.5, 1],
        ),
      );
    }
  }

  /// A dialog's crest: a symmetric chrome fin standing on the top bezel at
  /// [cx], two grooves cut across it.
  void crest(Canvas c, double cx) {
    final fin = Rect.fromLTRB(cx - 70, -18, cx + 70, 8);
    final path = Path()
      ..moveTo(cx - 70, 8)
      ..cubicTo(cx - 54, 8, cx - 48, -18, cx - 32, -18)
      ..lineTo(cx + 32, -18)
      ..cubicTo(cx + 48, -18, cx + 54, 8, cx + 70, 8)
      ..close();
    c
      ..drawPath(
        path.shift(const Offset(0, 2)),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, night ? 0.5 : 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawPath(path, chromePaint(fin))
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x55101418),
      );
    for (final y in const [-11.0, -5.0]) {
      c
        ..drawRect(
          Rect.fromLTWH(cx - 36, y, 72, 1.2),
          fill(const Color(0x66101418)),
        )
        ..drawRect(
          Rect.fromLTWH(cx - 36, y + 1.2, 72, 1),
          fill(const Color(0x88FFFFFF)),
        );
    }
  }

  /// A strip of square lamps behind glass, in a seat or its own bezel; each
  /// lamp's light (0..1) comes from [lit] by its index of n.
  void lampCells(
    Canvas c,
    Rect r,
    bool seated,
    double Function(int i, int n) lit, {
    bool rtl = false,
  }) {
    final face = seated
        ? seat(c, rr(r, 4))
        : bezel(c, rr(r, 4), 2.2, shadow: 0.5);
    c.drawRRect(face, fill(colors.slot));
    final n = math.max(1, ((face.width + 2) / 9).floor());
    final w = (face.width - 2 - (n - 1) * 2) / n;
    final dark = fill(
      night ? const Color(0xFF1A2138) : const Color(0xFF3A4452),
    );
    for (var i = 0; i < n; i++) {
      final at = rtl ? n - 1 - i : i;
      final cell = Rect.fromLTWH(
        face.left + 1 + at * (w + 2),
        face.top + 2,
        w,
        face.height - 4,
      );
      final k = lit(i, n);
      c.drawRect(cell, dark);
      if (k > 0) {
        c.drawRect(
          cell,
          vgrad(cell, [
            withA(const Color(0xFFFFE2A8), k),
            withA(const Color(0xFFFFB347), k),
            withA(const Color(0xFFE07A1A), k),
          ]),
        );
      }
    }
    innerShadowAll(c, face, 1.6, const Color(0x88000000), dy: 1);
  }

  /// A flush enamel plate's states. It sinks when pressed, or stays sunk
  /// when latched ([latch], 0..1); the lamp behind lights it from below for
  /// keyboard focus, or more faintly for [lamp] (a highlighted row); a
  /// mouse pointer brings the lamp's reflection in the enamel's gloss.
  void flush(
    Canvas c,
    RRect r,
    PV v, {
    Color? ground,
    double latch = 0,
    double lamp = 0,
  }) {
    final g = ground ?? enamel;
    final dark = g.computeLuminance() < 0.2;
    final sink = math.max(v.press, latch);
    c
      ..save()
      ..clipRRect(r);
    if (sink > 0) {
      c.drawRRect(r, fill(withA(darken(g, dark ? 0.24 : 0.07), sink)));
      innerShadowTop(
        c,
        r,
        3.5,
        Color.fromRGBO(0, 0, 0, (dark ? 0.55 : 0.2) * sink),
      );
    }
    pool(c, r, v.focus, lamp: lamp);
    spot(c, r, v);
    c.restore();
  }

  /// The lamp lighting [r] from its lower edge, for a part with no rim to
  /// catch it: [focus] deepens the foot to the lamp's core; a pointer's
  /// [lamp] stays the pale lamp.
  void pool(Canvas c, RRect r, double focus, {double lamp = 0}) {
    final glow = math.max(focus, 0.45 * lamp);
    if (glow <= 0) return;
    c.drawRRect(
      r,
      vgrad(
        r.outerRect,
        [
          withA(focusLamp, 0),
          withA(focusLamp, 0.22 * glow),
          withA(
            Color.lerp(focusLamp, focusCore, focus)!,
            0.5 * glow + (night ? 0 : 0.4 * focus),
          ),
        ],
        const [0.2, 0.75, 1],
      ),
    );
  }

  /// An engraved line across the enamel at [at], [width] long: a dark cut
  /// with a lit lower lip.
  void groove(Canvas c, Offset at, double width) {
    c
      ..drawRect(
        Rect.fromLTWH(at.dx, at.dy, width, 1),
        fill(night ? const Color(0x8C000000) : const Color(0x2E1C2630)),
      )
      ..drawRect(
        Rect.fromLTWH(at.dx, at.dy + 1, width, 1),
        fill(night ? const Color(0x14FFFFFF) : const Color(0xB3FFFFFF)),
      );
  }

  /// A round indicator lamp in a chrome ring, lit ([lit] 1) or dark.
  void pilot(Canvas c, Offset o, double r, Color col, {double lit = 1}) {
    if (lit > 0) {
      c.drawCircle(
        o,
        r * 2.6,
        radial(o, r * 2.6, [
          withA(col, (night ? 0.5 : 0.4) * lit * effects.lampGlow),
          withA(col, 0),
        ]),
      );
    }
    final ring = RRect.fromRectAndRadius(
      Rect.fromCircle(center: o, radius: r + 2),
      Radius.circular(r + 2),
    );
    c.drawRRect(ring, chromePaint(ring.outerRect));
    final dark = night ? const Color(0xFF3E4866) : const Color(0xFF6E6A62);
    final glass = Color.lerp(dark, col, lit)!;
    c
      ..drawCircle(
        o,
        r,
        radial(
          o - Offset(r * 0.3, r * 0.35),
          r * 1.3,
          [
            lighten(glass, 0.15 + 0.5 * lit),
            glass,
            darken(glass, 0.3 - 0.1 * lit),
          ],
          const [0, 0.55, 1],
        ),
      )
      ..drawCircle(
        o - Offset(r * 0.34, r * 0.4),
        r * 0.26,
        fill(const Color(0x99FFFFFF)),
      );
  }

  /// How deep the shade on a held piano key is by day.
  static const double heldShadeDay = 0.56;

  /// The colour of a legend lit from behind through the key: the lamp,
  /// near white.
  Color get backlit => Color.lerp(colors.lamp, const Color(0xFFFFFFFF), 0.75)!;

  /// A piano key's legend: engraved in the chrome, or, held down ([held]
  /// 1), dark in the key's shade and lit from behind.
  TextStyle pianoLegend(double held, {double? size}) {
    final cut = engraved(size: size);
    if (held <= 0) return cut;
    return cut.copyWith(
      color: Color.lerp(engraveInk, backlit, held),
      shadows: held < 0.5 ? cut.shadows : const [],
    );
  }

  /// A piano key's depth: held down by [t], pressed by [v].
  static double keyDepth(PV v, double t) => math.max(6.0 * t, 7.0 * v.press);

  /// A car-radio piano key in [k]: a chrome face over its front edge. Held
  /// down ([t] 1) it sits in the shade of the bank's mouth and of the keys
  /// either side. [first] and [last] round the bank's ends.
  void pianoKey(
    Canvas c,
    Rect k,
    PV v,
    double t, {
    bool first = false,
    bool last = false,
  }) {
    final d = keyDepth(v, t).clamp(0.0, 7.0);
    if (v.focus > 0) {
      // The lamp under the bank: light spilling from under the front edge.
      final g = Rect.fromLTRB(
        k.left + 2,
        k.bottom - 10,
        k.right - 2,
        k.bottom + 5,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(g, const Radius.circular(6)),
        Paint()
          ..color = withA(focusCore, v.focus)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    const lip = 8.0;
    final rl = Radius.circular(first ? 8 : 3);
    final rr2 = Radius.circular(last ? 8 : 3);
    c.save();
    c.clipRect(k.inflate(1));
    final front = RRect.fromLTRBAndCorners(
      k.left,
      k.top + 9 + d,
      k.right,
      k.bottom,
      topLeft: rl,
      topRight: rr2,
      bottomLeft: rl,
      bottomRight: rr2,
    );
    c.drawRRect(
      front,
      vgrad(front.outerRect, [
        chrome[3],
        darken(chrome[2], 0.15),
        darken(chrome[3], 0.35),
      ]),
    );
    final face = RRect.fromLTRBAndCorners(
      k.left,
      k.top + d,
      k.right,
      k.bottom - lip + d,
      topLeft: rl,
      topRight: rr2,
      bottomLeft: const Radius.circular(5),
      bottomRight: const Radius.circular(5),
    );
    c.drawRRect(
      face,
      platePaint(face.outerRect, shift: -0.07 * t + 0.08 * v.press * (1 - t)),
    );
    streak(c, face, v);
    c.drawRRect(
      face.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = vgrad(
          face.outerRect,
          [
            withA(spec, night ? 0.7 : 0.85),
            withA(spec, 0),
            const Color(0x40000000),
          ],
          const [0, 0.4, 1],
        ).shader,
    );
    final held = t.clamp(0.0, 1.0);
    glint(
      c,
      face,
      inset: 1.6,
      length: math.min(face.width * 0.3, 22.0),
      weight: 1.2,
      strength: 1 - held,
    );
    if (held > 0) {
      // Held down, the key is in the shade of the bank's mouth: by day deep
      // enough that its backlit legend reads (see [pianoLegend]).
      c.drawRRect(
        face,
        fill(Color.fromRGBO(0, 0, 0, (night ? 0.3 : heldShadeDay) * held)),
      );
      innerShadowTop(
        c,
        face,
        2 + 5 * held,
        Color.fromRGBO(0, 0, 0, 0.5 * held),
      );
      c.drawRRect(
        face,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.fromRGBO(0, 0, 0, 0.28 * held),
              const Color(0x00000000),
              const Color(0x00000000),
              Color.fromRGBO(0, 0, 0, 0.28 * held),
            ],
            stops: const [0, 0.12, 0.88, 1],
          ).createShader(face.outerRect),
      );
    }
    c.restore();
  }

  /// The bank a row of piano keys sits in: a bezel (or a seat) with a dark
  /// floor.
  RRect pianoBank(Canvas c, Rect r, bool seated) {
    final face = frame(c, rr(r, 12), 3.4, seated);
    c.drawRRect(face, fill(gapColor));
    innerShadowAll(c, face, 2, const Color(0xCC000000), dy: 1.2);
    return face;
  }

  /// The rocker at [lean] (-1 the O half pressed in, 1 the I half, a little
  /// beyond as it settles) in [s]: one chrome paddle in a dark well, seen
  /// from above. Right to left mirrors the paddle and its light; the legends
  /// are drawn after, unmirrored.
  void rocker(Canvas c, Size s, PV v, double lean, bool rtl) {
    final well = rr(
      Rect.fromCenter(center: s.center(Offset.zero), width: 68, height: 38),
      10,
    );
    final p = well.deflate(3);
    // Under the well's opaque floor: the halves leave its sides showing.
    gap(c, well, v.focus);
    // A press drives the raised half part of the way down.
    final tilt = lean * (1 - 0.3 * v.press);
    final mid = p.center.dx;
    c.save();
    c.clipRRect(p);
    if (rtl) {
      c
        ..translate(s.width, 0)
        ..scale(-1, 1);
    }
    for (final side in const [-1.0, 1.0]) {
      final down = (side * tilt).clamp(0.0, 1.0);
      final up = (-side * tilt).clamp(0.0, 1.0);
      final outer = side < 0 ? p.left : p.right;
      // Seen from above, the sunk half's outer end is further away: it draws
      // in and narrows, and the well's dark floor shows round it.
      final inX = outer - side * 3 * down;
      final inY = 3.5 * down;
      final half = Path()
        ..moveTo(mid, p.top)
        ..lineTo(inX, p.top + inY)
        ..lineTo(inX, p.bottom - inY)
        ..lineTo(mid, p.bottom)
        ..close();
      final box = Rect.fromLTRB(
        math.min(mid, outer),
        p.top,
        math.max(mid, outer),
        p.bottom,
      );
      final (cs, ss) = plateRamp(0.14 * up - 0.2 * down);
      c.drawPath(half, vgrad(box, cs, ss));
      // From the pivot out: the sunk half falls into the well's shade, the
      // raised half rises into the light.
      final from = side < 0 ? Alignment.centerRight : Alignment.centerLeft;
      final to = side < 0 ? Alignment.centerLeft : Alignment.centerRight;
      c
        ..drawPath(
          half,
          Paint()
            ..shader = LinearGradient(
              begin: from,
              end: to,
              colors: [
                Color.fromRGBO(0, 0, 0, 0.34 * down),
                Color.fromRGBO(0, 0, 0, 0.56 * down),
                Color.fromRGBO(0, 0, 0, 0.74 * down),
              ],
            ).createShader(box),
        )
        ..drawPath(
          half,
          Paint()
            ..shader = LinearGradient(
              begin: from,
              end: to,
              colors: [
                withA(spec, 0),
                withA(spec, 0.16 * up),
                withA(spec, 0.5 * up),
              ],
            ).createShader(box),
        )
        // The raised end's edge catches the light.
        ..drawLine(
          Offset(outer - side * 1.4, p.top + 4),
          Offset(outer - side * 1.4, p.bottom - 4),
          Paint()
            ..strokeWidth = 1.6
            ..color = withA(spec, 0.95 * up),
        );
    }
    // The pointer is in unmirrored coordinates: draw the reflection there.
    if (rtl) {
      c.restore();
      c
        ..save()
        ..clipRRect(p);
    }
    streak(c, p, v);
    if (rtl) {
      c
        ..translate(s.width, 0)
        ..scale(-1, 1);
    }
    // The pivot: the raised half's edge there is lit, the sunk side shaded.
    final k = tilt.abs().clamp(0.0, 1.0);
    final sgn = tilt.sign;
    c
      ..drawLine(
        Offset(mid + sgn * 1.4, p.top),
        Offset(mid + sgn * 1.4, p.bottom),
        Paint()
          ..strokeWidth = 2.4
          ..color = Color.fromRGBO(0, 0, 0, 0.3 * k),
      )
      ..drawLine(
        Offset(mid - sgn * 0.8, p.top),
        Offset(mid - sgn * 0.8, p.bottom),
        Paint()..color = withA(spec, 0.6 * k),
      );
    // The canvas is already mirrored in RTL: the glint as drawn lands at
    // the top right there.
    _glint(c, p, 1.4, 10, 1.1, ((tilt + 1) / 2).clamp(0.0, 1.0));
    c.restore();
    final dir = rtl ? -1.0 : 1.0;
    final lit = ((lean + 1) / 2).clamp(0.0, 1.0);
    final legend = engraved(size: 13).copyWith(letterSpacing: 0);
    label(c, 'O', Offset(mid - dir * p.width / 4, p.center.dy), legend);
    // On, the I is lit from behind: a clean lamp colour by day, glowing by
    // Space night. By day its engraved slot outlines it dark, so it reads at
    // 3:1 or better on the sunk half.
    final at = Offset(mid + dir * p.width / 4, p.center.dy);
    final lamp = legend.copyWith(fontWeight: FontWeight.w700);
    if (!night && lit > 0) {
      label(
        c,
        'I',
        at,
        lamp.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..color = Color.fromRGBO(20, 10, 10, 0.85 * lit),
        ),
      );
    }
    label(
      c,
      'I',
      at,
      lamp.copyWith(
        color: Color.lerp(engraveInk, colors.lit, lit),
        shadows: [
          if (night && lit > 0)
            Shadow(
              color: withA(accent, 0.85 * lit * effects.lampGlow),
              blurRadius: 8,
            ),
        ],
      ),
    );
    c.drawRRect(
      p.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x40000000),
    );
  }
}
