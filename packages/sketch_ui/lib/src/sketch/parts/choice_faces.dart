/// The drawn controls of Sketch's checkboxes, radio buttons and switches, for
/// components of your own.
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

/// The background colour of a small control while it is pressed or hovered;
/// null for none, and when it is disabled.
Color? sketchChoiceOverlay(SketchColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? null
    : states.contains(WidgetState.pressed)
    ? c.pressOverlay
    : states.contains(WidgetState.hovered)
    ? c.hoverOverlay
    : null;

/// The check mark of a checkbox, or a dash when it is partly checked.
class SketchChoiceTick extends StatelessWidget {
  /// A check mark in [color] for [value].
  const SketchChoiceTick({
    super.key,
    required this.value,
    required this.color,
    required this.seed,
    this.halo,
    this.spring,
  });

  /// Whether it is checked; null for partly checked.
  final bool? value;

  /// Its colour.
  final Color color;

  /// The number that decides how the outline wobbles; the same number draws the
  /// same line.
  final int seed;

  /// A colour drawn round the check mark, so that it stays clear on lines
  /// behind it; null for none.
  final Color? halo;

  /// The spring it is drawn with; null uses [SketchMotion.scribble].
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

/// Makes a small control only as wide as its drawn box, so that it lines up
/// with the fields above and below it. Its hover background reaches past that.
class SketchOnKeyline extends StatelessWidget {
  /// Lines [child] up with the fields.
  const SketchOnKeyline({super.key, required this.child});

  /// The control.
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

/// The circle of a radio button, with its dot when [states] contains
/// [WidgetState.selected]. It can't be pressed by itself.
class SketchRadioIndicator extends StatelessWidget {
  /// A circle for [states].
  const SketchRadioIndicator({
    super.key,
    required this.states,
    this.seed = 0x4ad1,
    this.showsFocus = true,
    this.style,
  });

  /// The radio's states.
  final Set<WidgetState> states;

  /// The number that decides how the outline wobbles; the same number draws the
  /// same line.
  final int seed;

  /// Whether it shows the keyboard focus; false if the text beside it does.
  final bool showsFocus;

  /// The style, already resolved for [states]. `iconColor`, `iconSize` and
  /// `motion` are for the dot.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final off = states.contains(WidgetState.disabled);
    final on = states.contains(WidgetState.selected);
    // In error the circle is drawn in the danger colour, twice, and so is
    // its dot, as a checkbox's box and tick are.
    final wrong = !off && states.contains(WidgetState.error);
    final fill = layered.backgroundColor ?? (off ? c.disabledFill : c.sunk);
    final hatched = showsFocus && states.contains(WidgetState.focused);
    final face = sketchControlSize(
      layered,
      Size.square(SketchMetrics.of(context).checkSide),
      least: false,
    );
    final ink = off
        ? c.disabledText
        : layered.iconColor ?? (wrong ? c.danger : c.accent);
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
                      : wrong
                      ? c.danger
                      : on
                      ? c.accent
                      : c.pencil,
                  emphasis: wrong ? 1 : 0,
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

/// The drawn switch. It can't be pressed by itself; for that, use a
/// [SketchSwitch].
class SketchSwitchIndicator extends StatelessWidget {
  /// A switch that is on when [value] is true.
  const SketchSwitchIndicator({
    super.key,
    required this.states,
    required this.value,
    this.seed = 0x5317,
    this.style,
    this.showsFocus = true,
    this.onChanged,
  });

  /// The switch's states.
  final Set<WidgetState> states;

  /// Whether it is on.
  final bool value;

  /// The number that decides how the outline wobbles; the same number draws the
  /// same line.
  final int seed;

  /// The style; it overrides [SketchThemeData.switchStyle] and
  /// [SketchThemeData.toggleStyle]. `iconColor` and `iconSize` are for the
  /// thumb.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `mouseCursor`.
  final SketchStyle? style;

  /// Whether it shows the keyboard focus; false if the text beside it does.
  final bool showsFocus;

  /// Called with the new value when a finger or a mouse pushes the thumb to the
  /// other side. Null when it can't be pushed.
  final ValueChanged<bool>? onChanged;

  RawStyleOf _styleOf(SketchThemeData theme, Set<WidgetState> states) =>
      RawStyleOf([style, theme.switchStyle, theme.toggleStyle], states);

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final size = sketchControlSize(
      _styleOf(theme, {...states, if (value) WidgetState.selected}),
      theme.metrics.switchSize,
    );
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      travel: size.width - size.height,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, RawSwitchThumb at) {
    final value = at.isOn;
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final given = {...states, if (value) WidgetState.selected};
    final layered = _styleOf(theme, given);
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
          value: at.position,
          follows: at.isHeld,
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
