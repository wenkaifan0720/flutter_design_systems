/// The surfaces of Sketch's small choices, for a part built from them: a
/// radio's and a switch's surface, the pencil tick, the overlay under a pointer
/// and the keyline a small control's box stands on.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pencil.dart';
import '../theme.dart';
import 'spring.dart';
import 'state_wash.dart';
import 'styled.dart';

/// The same as [sketchChoiceOverlay].
@Deprecated('Use sketchChoiceOverlay. This was deprecated in sketch_ui 4.1.0.')
Color? sketchChoiceWash(SketchColors c, Set<WidgetState> states) =>
    sketchChoiceOverlay(c, states);

/// The overlay a choice's surface takes under a pointer: the press's, then the
/// hover's; none when disabled.
Color? sketchChoiceOverlay(SketchColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? null
    : states.contains(WidgetState.pressed)
    ? c.pressOverlay
    : states.contains(WidgetState.hovered)
    ? c.hoverOverlay
    : null;

/// A pencil tick (or a dash for mixed), drawn on as it appears.
class SketchChoiceTick extends StatelessWidget {
  /// A tick for [value] (null: mixed) in [color].
  const SketchChoiceTick({
    super.key,
    required this.value,
    required this.color,
    required this.seed,
    this.halo,
    this.spring,
  });

  /// Ticked, mixed (null) or not.
  final bool? value;

  /// Its colour.
  final Color color;

  /// The seed its stroke is drawn from.
  final int seed;

  /// The box's fill, two pixels either side of the tick, under it.
  final Color? halo;

  /// The spring it is drawn on with; null: the theme's scribble spring.
  final ({double dampingRatio, double stiffness})? spring;

  @override
  Widget build(BuildContext context) {
    final effects = SketchTheme.of(context).effects;
    // Without draw-on (SketchEffects.drawOn) the tick appears whole.
    if (!effects.drawOn) {
      return CustomPaint(
        painter: _TickPainter(
          t: value == false ? 0 : 1,
          mixed: value == null,
          color: color,
          halo: halo,
          seed: seed,
          roughness: effects.line,
        ),
      );
    }
    return SketchSpringValue(
      value: value == false ? 0 : 1,
      spring: spring ?? SketchMotion.of(context).scribbleSpring,
      builder: (context, t, _) => CustomPaint(
        painter: _TickPainter(
          t: t.clamp(0.0, 1.0),
          mixed: value == null,
          color: color,
          halo: halo,
          seed: seed,
          roughness: effects.line,
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.t,
    required this.mixed,
    required this.color,
    required this.seed,
    this.halo,
    this.roughness = 1,
  });

  final double t;
  final double roughness;
  final bool mixed;
  final Color color;
  final int seed;

  // The box's fill, two pixels either side of the tick, under it.
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.001) return;
    final s = size.shortestSide / 20;
    final r = SketchRandom(seed);
    final p = Path();
    if (mixed) {
      SketchPencil.stroke(
        p,
        r,
        Offset(5 * s, 10 * s),
        Offset(15 * s, 10 * s),
        1.2 * s * roughness,
        0.6 * s * roughness,
      );
    } else {
      // A hand's tick: its three points each a little off the ruled ones,
      // the short stroke bowed one way and the long one the other, its end
      // flicked on past where it aimed.
      double j(double reach) => (r.next() - 0.5) * 2 * reach * s * roughness;
      final a = Offset(4.5 * s + j(0.6), 10.5 * s + j(0.6));
      final b = Offset(8.5 * s + j(0.4), 14.5 * s + j(0.5));
      final aim = Offset(15.5 * s + j(0.7), 5.5 * s + j(0.7));
      final flick = (aim - b) / (aim - b).distance;
      final e = aim + flick * (0.4 + 0.6 * r.next()) * s * roughness;
      Offset bow(Offset from, Offset to, double by) {
        final d = to - from;
        final n = Offset(-d.dy, d.dx) / d.distance;
        return Offset.lerp(from, to, 0.5)! + n * by * s * roughness;
      }

      final c1 = bow(a, b, 0.5 + 0.5 * r.next());
      final c2 = bow(b, e, -(0.7 + 0.8 * r.next()));
      p
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(c1.dx, c1.dy, b.dx, b.dy)
        ..quadraticBezierTo(c2.dx, c2.dy, e.dx, e.dy);
    }
    final drawn = SketchPencil.drawn(p, t);
    final under = halo;
    if (under != null) {
      canvas.drawPath(
        drawn,
        Paint()
          ..color = under
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 * s + 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.t != t ||
      old.roughness != roughness ||
      old.mixed != mixed ||
      old.color != color ||
      old.halo != halo ||
      old.seed != seed;
}

/// A small control's 40 px surface beside its text, laid out as wide as its
/// drawn box, so the box stands on the row's start edge (a column's keyline,
/// where a field's box and label start); the overlay round it reaches past the
/// edge outward and the row is the target.
class SketchOnKeyline extends StatelessWidget {
  /// [child] on the keyline.
  const SketchOnKeyline({super.key, required this.child});

  /// The control's surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SketchMetrics.of(context).checkSide,
    child: OverflowBox(
      minWidth: 0,
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}

/// A radio's surface for [states]: a circle drawn round, an inked dot drawn
/// in when chosen; after a key, with [showsFocus], a light hatch inside the
/// circle under the dot. What [SketchRadioGroup] draws beside each
/// option's text, whose zigzag shows the focus there instead.
class SketchRadioIndicator extends StatelessWidget {
  /// The surface.
  const SketchRadioIndicator({
    super.key,
    required this.states,
    this.seed = 0x4ad1,
    this.showsFocus = true,
    this.style,
  });

  /// The radio's states.
  final Set<WidgetState> states;

  /// The seed its lines are drawn from.
  final int seed;

  /// Whether the surface shows the keyboard's focus; false where text beside
  /// it show it.
  final bool showsFocus;

  /// The part's style, for [states]: the circle's paper ([RawStyle.backgroundColor]),
  /// line ([RawStyle.side], else [RawStyle.sideColor]), outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows] and
  /// size ([RawStyle.fixedSize], at most [RawStyle.maximumSize]; a row
  /// beside it takes [RawStyle.minimumSize]); the overlay ([RawStyle.overlayColor]); the dot's
  /// colour and side ([RawStyle.iconColor], [RawStyle.iconSize]) and the spring
  /// it is drawn in on ([RawStyle.motion]).
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final off = states.contains(WidgetState.disabled);
    final on = states.contains(WidgetState.selected);
    final fill = layered.backgroundColor ?? (off ? c.disabledFill : c.sunk);
    final hatched = showsFocus && states.contains(WidgetState.focused);
    final face = sketchControlSize(
      layered,
      Size.square(SketchMetrics.of(context).checkSide),
      least: false,
    );
    final ink = off ? c.disabledText : layered.iconColor ?? c.accent;
    final side = layered.iconSize ?? 10;
    return SizedBox.square(
      dimension: 40,
      child: SketchStateLayer(
        color:
            layered.overlayColor?.resolve(states) ??
            sketchChoiceOverlay(c, states),
        child: Center(
          child: SizedBox.fromSize(
            size: face,
            child: SketchFrame(
              seed: seed,
              decoration: sketchDecoration(
                theme,
                layered,
                SketchDecoration(
                  round: true,
                  fill: fill,
                  edge: off
                      ? c.disabledLine
                      : on
                      ? c.accent
                      : c.pencil,
                  focus: hatched ? c.accent : null,
                  stroke: theme.stroke,
                ),
                corners: const RawCorners.all(RawCorner.full),
                size: face,
              ),
              child: Center(
                child: SketchSpringValue(
                  value: on ? 1 : 0,
                  spring:
                      sketchSpring(layered) ??
                      SketchMotion.of(context).stateSpring,
                  builder: (context, t, _) {
                    final dot = SizedBox.square(
                      dimension: side * t.clamp(0.0, 1.0),
                      child: t <= 0.01
                          ? null
                          : SketchFrame(
                              seed: seed ^ 0x3c,
                              decoration: SketchDecoration(
                                round: true,
                                fill: ink,
                                edge: ink,
                                stroke: 1.2,
                              ),
                            ),
                    );
                    if (!hatched || t <= 0.01) return dot;
                    // Over the hatch the dot stands on a halo of the
                    // face's fill, so no stroke of the hatch runs into it.
                    return SketchFrame(
                      seed: seed ^ 0x68,
                      decoration: SketchDecoration(round: true, fill: fill),
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: dot,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The same as [SketchRadioIndicator].
@Deprecated('Use SketchRadioIndicator. This was deprecated in sketch_ui 4.1.0.')
class SketchRadioFace extends SketchRadioIndicator {
  /// The same as [SketchRadioIndicator.new].
  const SketchRadioFace({
    super.key,
    required super.states,
    super.seed = 0x4ad1,
    super.showsFocus = true,
    super.style,
  });
}

/// A switch's surface for [states], on when [value]: what [SketchSwitch] and
/// a settings row draw. With [showsFocus], a light hatch inside the thumb
/// after a key; a settings row underlines its text instead.
class SketchSwitchIndicator extends StatelessWidget {
  /// The surface.
  const SketchSwitchIndicator({
    super.key,
    required this.states,
    required this.value,
    this.seed = 0x5317,
    this.style,
    this.showsFocus = true,
  });

  /// The switch's states.
  final Set<WidgetState> states;

  /// On or off.
  final bool value;

  /// The seed its lines are drawn from.
  final int seed;

  /// Overrides, over [SketchThemeData.switchStyle] (then
  /// [SketchThemeData.toggleStyle]), for its state (selected while on):
  /// the pill's paper ([RawStyle.backgroundColor]), line ([RawStyle.side], else
  /// [RawStyle.sideColor]), outline (round unless [RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners] give another),
  /// [RawStyle.shadows] and size ([RawStyle.fixedSize],
  /// [RawStyle.minimumSize], [RawStyle.maximumSize]); the thumb's colour
  /// ([RawStyle.iconColor]) and side ([RawStyle.iconSize]); the overlay on it
  /// ([RawStyle.overlayColor]); the spring it slides on ([RawStyle.motion]); and
  /// what stands under and over the surface ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// Whether the surface shows the keyboard's focus; false where text beside
  /// it show it.
  final bool showsFocus;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final given = {...states, if (value) WidgetState.selected};
    final layered = RawStyleOf([
      style,
      theme.switchStyle,
      theme.toggleStyle,
    ], given);
    final off = states.contains(WidgetState.disabled);
    final size = sketchControlSize(layered, theme.metrics.switchSize);
    final thumb = layered.iconSize ?? theme.metrics.switchThumb;
    final inset = (size.height - thumb) / 2;
    final knob = off ? null : layered.iconColor;
    final track = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        round: true,
        fill: off
            ? c.disabledFill
            : value
            ? c.surface
            : c.sunk,
        edge: off
            ? c.disabledLine
            : value
            ? c.accent
            : c.pencil,
        hatch: value && !off
            ? c.accent.withValues(alpha: c.accent.a * 0.75)
            : null,
        stroke: theme.stroke,
      ),
      corners: const RawCorners.all(RawCorner.full),
      size: size,
    );
    return sketchLayers(
      layered,
      given,
      SizedBox(
        width: size.width,
        height: math.max(size.height, 40),
        child: SketchSpringValue(
          value: value ? 1 : 0,
          spring: sketchSpring(layered) ?? SketchMotion.of(context).stateSpring,
          builder: (context, t, _) => Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size.width,
                height: size.height,
                child: SketchFrame(seed: seed, decoration: track),
              ),
              PositionedDirectional(
                // From the pill's start end (off) to its far end (on).
                start:
                    inset +
                    (size.width - thumb - 2 * inset) * t.clamp(0.0, 1.0),
                width: thumb,
                height: thumb,
                child: SketchStateLayer(
                  color:
                      layered.overlayColor?.resolve(given) ??
                      sketchChoiceOverlay(c, states),
                  child: SketchFrame(
                    seed: seed ^ 0x77,
                    decoration: SketchDecoration(
                      round: true,
                      fill: off
                          ? c.disabledFill
                          : knob ?? (value ? c.accent : c.raised),
                      edge: off
                          ? c.disabledLine
                          : value
                          ? knob ?? c.accent
                          : c.pencil,
                      focus: showsFocus && states.contains(WidgetState.focused)
                          ? (value ? c.onAccent : c.accent)
                          : null,
                      stroke: track.stroke,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The same as [SketchSwitchIndicator].
@Deprecated(
  'Use SketchSwitchIndicator. This was deprecated in sketch_ui 4.1.0.',
)
class SketchSwitchFace extends SketchSwitchIndicator {
  /// The same as [SketchSwitchIndicator.new].
  const SketchSwitchFace({
    super.key,
    required super.states,
    required super.value,
    super.seed = 0x5317,
    super.style,
    super.showsFocus = true,
  });
}
