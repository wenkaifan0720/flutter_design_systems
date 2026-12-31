// The light follows the prompt field of React Spectrum.
// Copyright Adobe, Apache License 2.0; changed into Dart.
// See THIRD_PARTY_NOTICES.

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';

// The coloured light of a prompt field. Not exported.

/// The colours of the light around a [SpectrumPromptField].
@immutable
class SpectrumPromptLight {
  const SpectrumPromptLight._({
    required this.ring,
    required this.ringShadow,
    required this.ringGlow,
    required this.ground,
    required this.drop,
    required this.lift,
    required this.under,
    required this.spread,
    required this.clouds,
    required this.strength,
    required this.line,
    required this.shine,
    required this.inside,
    required this.veil,
  });

  /// The colours for a state of the field.
  factory SpectrumPromptLight.of({
    required bool isDark,
    required bool isBusy,
    required bool isFocused,
    required bool isHovered,
  }) {
    final set = isDark ? _dark : _light;
    return isBusy
        ? set.busy
        : isFocused
        ? set.focused
        : isHovered
        ? set.hovered
        : set.rest;
  }

  /// The colours of the ring, from left to right.
  final List<Color> ring;

  /// The shadow of the ring.
  final Color ringShadow;

  /// The glow of the ring.
  final Color ringGlow;

  /// The colours of the background, from its corner at the bottom right.
  final List<Color> ground;

  /// The shadow at the bottom.
  final Color drop;

  /// The shadow while the field has the focus.
  final Color lift;

  /// The light at the bottom edge.
  final Color under;

  /// The light far around the field.
  final Color spread;

  /// The colours of the three moving spots.
  final List<Color> clouds;

  /// The opacity of the spots.
  final double strength;

  /// The border.
  final Color line;

  /// The light inside, from the top.
  final Color shine;

  /// The light inside, from the bottom.
  final Color inside;

  /// The colours over the spots, at the top and at the bottom.
  final (Color, Color) veil;

  /// Between [a] and [b].
  static SpectrumPromptLight lerp(
    SpectrumPromptLight a,
    SpectrumPromptLight b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    List<Color> all(List<Color> x, List<Color> y) => [
      for (var i = 0; i < x.length; i++) mix(x[i], y[i]),
    ];
    return SpectrumPromptLight._(
      ring: all(a.ring, b.ring),
      ringShadow: mix(a.ringShadow, b.ringShadow),
      ringGlow: mix(a.ringGlow, b.ringGlow),
      ground: all(a.ground, b.ground),
      drop: mix(a.drop, b.drop),
      lift: mix(a.lift, b.lift),
      under: mix(a.under, b.under),
      spread: mix(a.spread, b.spread),
      clouds: all(a.clouds, b.clouds),
      strength: lerpDouble(a.strength, b.strength, t)!,
      line: mix(a.line, b.line),
      shine: mix(a.shine, b.shine),
      inside: mix(a.inside, b.inside),
      veil: (mix(a.veil.$1, b.veil.$1), mix(a.veil.$2, b.veil.$2)),
    );
  }

  SpectrumPromptLight _with({
    List<Color>? ring,
    Color? ringShadow,
    Color? ringGlow,
    List<Color>? ground,
    Color? drop,
    Color? lift,
    Color? under,
    Color? spread,
    List<Color>? clouds,
    double? strength,
    Color? line,
    Color? shine,
    Color? inside,
  }) => SpectrumPromptLight._(
    ring: ring ?? this.ring,
    ringShadow: ringShadow ?? this.ringShadow,
    ringGlow: ringGlow ?? this.ringGlow,
    ground: ground ?? this.ground,
    drop: drop ?? this.drop,
    lift: lift ?? this.lift,
    under: under ?? this.under,
    spread: spread ?? this.spread,
    clouds: clouds ?? this.clouds,
    strength: strength ?? this.strength,
    line: line ?? this.line,
    shine: shine ?? this.shine,
    inside: inside ?? this.inside,
    veil: veil,
  );
}

typedef _Set = ({
  SpectrumPromptLight rest,
  SpectrumPromptLight hovered,
  SpectrumPromptLight focused,
  SpectrumPromptLight busy,
});

const Color _none = Color(0x00000000);

const _restLight = SpectrumPromptLight._(
  ring: [Color(0x08DF60FF), Color(0x08FF6040), Color(0x08FF9F20)],
  ringShadow: Color(0x1AEB6CFF),
  ringGlow: Color(0x4DFF4F3C),
  ground: [
    Color(0xFFFCFDFF),
    Color(0xFFFFFAFF),
    Color(0xFFFFFDFC),
    Color(0xFFFFFDF9),
  ],
  drop: Color(0x0DB13BC4),
  lift: _none,
  under: Color(0x00F7B5FF),
  spread: Color(0x00FFB9CF),
  clouds: [Color(0xFFFFE7EF), Color(0xFFFFF7FF), Color(0xFFFFE7FF)],
  strength: 0.125,
  line: Color(0x1AEB6CFF),
  shine: Color(0x0AFFFFFF),
  inside: Color(0x00FEF6FF),
  veil: (Color(0xBFFFFFFF), Color(0x26FFFFFF)),
);

const _restDark = SpectrumPromptLight._(
  ring: [Color(0x05FFFFFF), Color(0x05FFFFFF), Color(0x05FFFFFF)],
  ringShadow: _none,
  ringGlow: _none,
  ground: [
    Color(0xFF161616),
    Color(0xFF20202F),
    Color(0xFF261E28),
    Color(0xFF271E1C),
  ],
  drop: Color(0x0DD84EEB),
  lift: _none,
  under: Color(0x00660978),
  spread: Color(0x004A001C),
  clouds: [Color(0xFFB71050), Color(0xFF80188F), Color(0xFF400078)],
  strength: 0.125,
  line: Color(0x0DFFFFFF),
  shine: Color(0x0AFFFFFF),
  inside: Color(0x007F1792),
  veil: (Color(0x66000000), Color(0x1F000000)),
);

final _Set _light = (
  rest: _restLight,
  hovered: _restLight._with(
    ground: const [
      Color(0xFFF9FAFF),
      Color(0xFFFEF2FF),
      Color(0xFFFFF9F8),
      Color(0xFFFFF9F1),
    ],
    clouds: const [Color(0xFFFFE6F0), Color(0xFFFFF5FF), Color(0xFFFFEBFF)],
    strength: 0.2,
  ),
  focused: _restLight._with(
    ring: const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    ringShadow: const Color(0x0D000000),
    ringGlow: const Color(0x00FF4F3C),
    ground: const [
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
    ],
    drop: const Color(0x00B13BC4),
    lift: const Color(0x0D000000),
    strength: 0,
    line: const Color(0x0F000000),
  ),
  busy: _restLight._with(
    ground: const [
      Color(0xFFEBEFFF),
      Color(0xFFFEF4FF),
      Color(0xFFFFF6E7),
      Color(0xFFFCDBFF),
    ],
    under: const Color(0xFFF7B5FF),
    spread: const Color(0x80FFB9CF),
    clouds: const [Color(0xFFFFE7EF), Color(0xFFFDF5FF), Color(0xFFFBE9FF)],
    strength: 0.5,
    inside: const Color(0xFFFEF6FF),
  ),
);

final _Set _dark = (
  rest: _restDark,
  hovered: _restDark._with(
    ground: const [
      Color(0xFF0B0B0B),
      Color(0xFF1E1C3B),
      Color(0xFF29192E),
      Color(0xFF2C1A16),
    ],
    clouds: const [Color(0xFFB4144B), Color(0xFF7D1991), Color(0xFF410078)],
    strength: 0.2,
  ),
  focused: _restDark._with(
    ringShadow: const Color(0x08000000),
    ground: const [
      Color(0xFF222222),
      Color(0xFF222222),
      Color(0xFF222222),
      Color(0xFF222222),
    ],
    drop: const Color(0x00D84EEB),
    lift: const Color(0x0D000000),
    strength: 0,
    line: const Color(0x0FFFFFFF),
  ),
  busy: _restDark._with(
    ground: const [
      Color(0xFF070707),
      Color(0xFF1F1C48),
      Color(0xFF351B16),
      Color(0xFF44204C),
    ],
    under: const Color(0xFF660978),
    spread: const Color(0x804A001C),
    clouds: const [Color(0xFFB5144C), Color(0xFF801891), Color(0xFF40007A)],
    strength: 0.5,
    inside: const Color(0xFF7F1792),
  ),
);

class _LightTween extends Tween<SpectrumPromptLight> {
  _LightTween({super.end});

  @override
  SpectrumPromptLight lerp(double t) =>
      SpectrumPromptLight.lerp(begin!, end!, t);
}

/// The background of a prompt field, with [light]. Its spots move while
/// [isBusy].
class SpectrumPromptGlow extends StatelessWidget {
  /// A background for [child].
  const SpectrumPromptGlow({
    super.key,
    required this.light,
    required this.isBusy,
    required this.hasRing,
    required this.radius,
    this.outline,
    required this.child,
  });

  /// The light, which fades to a new one.
  final SpectrumPromptLight light;

  /// Whether the spots move.
  final bool isBusy;

  /// Whether it has a ring and a wide glow.
  final bool hasRing;

  /// The radius of the corners.
  final double radius;

  /// The colour of a line around it; null for none.
  final Color? outline;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    return TweenAnimationBuilder<SpectrumPromptLight>(
      tween: _LightTween(end: light),
      duration: still ? Duration.zero : const Duration(milliseconds: 700),
      curve: const Cubic(0.32, 0.72, 0, 1),
      child: child,
      builder: (context, light, child) => CustomPaint(
        painter: _GroundPainter(light, hasRing: hasRing, radius: radius),
        child: Padding(
          padding: EdgeInsets.all(hasRing ? 6 : 0),
          child: Stack(
            children: [
              if (light.strength > 0)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: ClipRRect(
                      clipper: _FieldClipper(radius),
                      // Up and down in two seconds, rocking in three, stretching
                      // in four.
                      child: RawLoopBuilder(
                        time: const Duration(seconds: 12),
                        running: isBusy && !still && SpectrumSight.of(context),
                        builder: (context, turn, _) => CustomPaint(
                          painter: _CloudPainter(
                            light,
                            isBusy && !still ? turn : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EdgePainter(
                      light,
                      radius: radius,
                      outline: outline,
                    ),
                  ),
                ),
              ),
              child!,
            ],
          ),
        ),
      ),
    );
  }
}

// Round ends at most, however large [radius] is.
RRect _rounded(Rect rect, double radius) => RRect.fromRectAndRadius(
  rect,
  Radius.circular(math.min(radius, rect.shortestSide / 2)),
);

class _FieldClipper extends CustomClipper<RRect> {
  const _FieldClipper(this.radius);

  final double radius;

  @override
  RRect getClip(Size size) => _rounded(Offset.zero & size, radius);

  @override
  bool shouldReclip(_FieldClipper old) => old.radius != radius;
}

// A shadow of [box] outside it, as a style sheet draws one: moved down by
// [down], as soft as [blur], larger by [grow]. Under a box drawn in [over] it
// is cut out only where those let it through.
void _shadow(
  Canvas canvas,
  RRect box,
  Color color, {
  required List<Color> over,
  required double down,
  required double blur,
  double grow = 0,
}) {
  if (color.a <= 0) return;
  canvas.save();
  if (over.any((color) => color.a < 1)) {
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.outerRect.inflate(blur * 2 + down + 1))
        ..addRRect(box),
    );
  }
  paintSoftShadow(
    canvas,
    box,
    color: color,
    sigma: blur / 2,
    offset: Offset(0, down),
    spread: grow,
  );
  canvas.restore();
}

// The same inside it, from its edges.
void _inset(
  Canvas canvas,
  RRect box,
  Color color, {
  required double down,
  required double blur,
  double grow = 0,
}) {
  paintInnerShadow(
    canvas,
    box,
    color: color,
    sigma: blur / 2,
    offset: Offset(0, down),
    spread: grow,
  );
}

// The shadows, the ring and the ground.
class _GroundPainter extends CustomPainter {
  const _GroundPainter(
    this.light, {
    required this.hasRing,
    required this.radius,
  });

  final SpectrumPromptLight light;
  final bool hasRing;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    if (hasRing) {
      final ring = _rounded(whole, radius + 6);
      void cast(Color color, double down, double blur, [double grow = 0]) =>
          _shadow(
            canvas,
            ring,
            color,
            over: light.ring,
            down: down,
            blur: blur,
            grow: grow,
          );
      cast(light.ringGlow, 6, 16, -10);
      cast(light.ringShadow, 2, 4);
      canvas.drawRRect(
        ring,
        Paint()
          ..shader = LinearGradient(
            colors: light.ring,
            stops: const [0, 0.37, 0.77],
          ).createShader(whole),
      );
    }
    final rect = whole.deflate(hasRing ? 6 : 0);
    final field = _rounded(rect, radius);
    void cast(Color color, double down, double blur, [double grow = 0]) =>
        _shadow(
          canvas,
          field,
          color,
          over: light.ground,
          down: down,
          blur: blur,
          grow: grow,
        );
    if (hasRing) cast(light.spread, 6, 83);
    cast(light.drop, 3, 10, 1);
    cast(light.under, 20, 20, -24);
    cast(light.lift, 8, 32);
    final reach = Offset(rect.width, rect.height).distance;
    canvas.drawRRect(
      field,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.bottomRight,
          radius: reach / rect.shortestSide,
          colors: light.ground,
          stops: const [0, 0.35, 0.82, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.light != light || old.hasRing != hasRing || old.radius != radius;
}

// Three soft clouds at the foot, which drift while an answer is written.
class _CloudPainter extends CustomPainter {
  _CloudPainter(this.light, this.clock);

  final SpectrumPromptLight light;
  final double? clock;

  // Where each cloud's middle is and how far it reaches, as shares of the
  // layer.
  static const _places = [
    (Offset(-0.2, 1), Size(0.5, 0.5)),
    (Offset(0.05, 0.8), Size(0.7, 0.6)),
    (Offset(0.4, 0.8), Size(0.7, 0.5)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final layer = (Offset.zero & size).inflate(44);
    if (clock case final running?) {
      final seconds = running * 12;
      final up = seconds % 2 / 2,
          rock = seconds % 3 / 3,
          wide = seconds % 4 / 4;
      final lift = (44 * 800 / size.width).clamp(44.0, 72.0);
      final turn = math.atan(60 / size.width);
      final down = up < 0.5 ? Curves.easeInOut.transform(up * 2) : 2 - up * 2;
      final lean = rock < 0.25
          ? rock * 4
          : rock < 0.75
          ? 2 - rock * 4
          : rock * 4 - 4;
      final middle = size.center(Offset.zero);
      canvas
        ..translate(middle.dx, middle.dy + down * lift)
        ..rotate(lean * turn)
        ..scale(1 + 2 * (wide < 0.5 ? wide * 2 : 2 - wide * 2), 1)
        ..translate(-middle.dx, -middle.dy);
    }
    for (var i = _places.length - 1; i >= 0; i--) {
      final (place, reach) = _places[i];
      final color = light.clouds[i];
      canvas
        ..save()
        ..translate(
          layer.left + place.dx * layer.width,
          layer.top + place.dy * layer.height,
        )
        ..scale(reach.width * layer.width, reach.height * layer.height)
        ..drawCircle(
          Offset.zero,
          1,
          Paint()
            ..shader = RadialGradient(
              colors: [
                color.withValues(alpha: light.strength),
                color.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CloudPainter old) =>
      old.light != light || old.clock != clock;
}

// The veil over the clouds, what shines in from the edge, and the line on it.
class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.light, {required this.radius, this.outline});

  final SpectrumPromptLight light;
  final double radius;
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final field = _rounded(rect, radius);
    canvas
      ..save()
      ..clipRRect(field)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              light.veil.$1,
              light.veil.$1,
              light.veil.$2,
              light.veil.$2,
            ],
            stops: const [0, 0.37, 0.83, 1],
          ).createShader(rect),
      );
    const white = Color(0x0AFFFFFF);
    _inset(canvas, field, white, down: 24, blur: 32);
    _inset(canvas, field, white, down: -5, blur: 21.6);
    _inset(canvas, field, light.inside, down: -32, blur: 100, grow: -50);
    _inset(canvas, field, light.shine, down: 6, blur: 15);
    _inset(canvas, field, light.under, down: -20, blur: 20, grow: -24);
    canvas
      ..restore()
      ..drawRRect(
        field.deflate(outline == null ? 0.5 : 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = outline == null ? 1 : 2
          ..color = outline ?? light.line,
      );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.light != light || old.radius != radius || old.outline != outline;
}
