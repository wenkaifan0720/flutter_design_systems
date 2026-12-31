/// The drawn controls of a checkbox, a radio and a switch, without their
/// behaviour.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';
import '../theme.dart';
import 'spring.dart';
import 'styled.dart';

/// Always null: Carbon's checkbox, radio and switch have no highlight.
@Deprecated(
  'It is always null. '
  'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
)
Color? carbonChoiceOverlay(
  CarbonColors c,
  Set<WidgetState> states, {
  bool showsFocus = true,
}) => null;

/// The tick of a checkbox, or the dash when it is partly checked.
class CarbonChoiceTick extends StatelessWidget {
  /// A tick in [color] for [value].
  const CarbonChoiceTick({
    super.key,
    required this.value,
    required this.color,
    this.spring,
  });

  /// Whether it is checked; null for partly.
  final bool? value;

  /// Its colour.
  final Color color;

  /// The spring it is drawn with; null uses [CarbonMotion.stateSpring].
  final ({double dampingRatio, double stiffness})? spring;

  @override
  Widget build(BuildContext context) => CarbonSpringValue(
    value: value == false ? 0 : 1,
    spring: spring ?? CarbonMotion.of(context).stateSpring,
    builder: (context, t, _) => CustomPaint(
      painter: _TickPainter(
        t: t.clamp(0.0, 1.0),
        mixed: value == null,
        color: color,
      ),
    ),
  );
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.t,
    required this.mixed,
    required this.color,
  });

  final double t;
  final bool mixed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.001) return;
    final s = size.shortestSide / 16;
    final p = Path();
    // Carbon's mark, measured off its checkbox at 16: the tick's arms
    // 1.5 thick, the mixed dash 2.
    if (mixed) {
      p
        ..moveTo(4 * s, 9 * s)
        ..lineTo(12 * s, 9 * s);
    } else {
      p
        ..moveTo(3.53 * s, 8.22 * s)
        ..lineTo(6.75 * s, 11.44 * s)
        ..lineTo(12.5 * s, 6.03 * s);
    }
    final drawn = t >= 1 ? p : _part(p, t);
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = (mixed ? 2 : 1.5) * s
        ..strokeCap = StrokeCap.butt
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  // The first [t] of [path]'s length.
  static Path _part(Path path, double t) {
    final out = Path();
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (a, m) => a + m.length);
    var left = total * t;
    for (final m in metrics) {
      if (left <= 0) break;
      out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
      left -= m.length;
    }
    return out;
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.t != t || old.mixed != mixed || old.color != color;
}

/// Lays [child] out as wide as a checkbox, so that it lines up with the fields
/// above it. What is wider may reach out at both sides.
class CarbonOnKeyline extends StatelessWidget {
  /// Lines [child] up with the fields.
  const CarbonOnKeyline({super.key, required this.child});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: CarbonMetrics.of(context).checkSide,
    child: OverflowBox(
      minWidth: 0,
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}

/// The circle of a radio, with its dot when [states] has
/// [WidgetState.selected]. It can't be pressed by itself.
class CarbonRadioIndicator extends StatelessWidget {
  /// A circle for [states].
  const CarbonRadioIndicator({
    super.key,
    required this.states,
    this.showsFocus = true,
    this.style,
  });

  /// The radio's states.
  final Set<WidgetState> states;

  /// Whether it shows the focus; false when the row around it does.
  final bool showsFocus;

  /// Its style, resolved for [states]. `iconColor`, `iconSize` and `motion` are
  /// the dot's.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final off = states.contains(WidgetState.disabled);
    final on = states.contains(WidgetState.selected);
    final wrong = states.contains(WidgetState.error) && !off;
    final focused = showsFocus && states.contains(WidgetState.focused) && !off;
    final face = carbonIndicatorSize(
      layered,
      Size.square(CarbonMetrics.of(context).radioSide),
      least: false,
    );
    final ink = off ? c.iconDisabled : layered.iconColor ?? c.iconPrimary;
    final side = layered.iconSize ?? face.shortestSide * 4 / 9;
    final circle = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        round: true,
        fill: layered.backgroundColor,
        overlayColor: layered.overlayColor?.resolve(states),
        edge: off
            ? c.iconDisabled
            : wrong
            ? c.supportError
            : c.iconPrimary,
      ),
      corners: const RawCorners.all(RawCorner.full),
      size: face,
    );
    return SizedBox.fromSize(
      size: face,
      child: CustomPaint(
        foregroundPainter: focused
            ? _RingPainter(c.focus, circle, Directionality.of(context))
            : null,
        child: CarbonFrame(
          decoration: circle,
          child: Center(
            child: CarbonSpringValue(
              value: on ? 1 : 0,
              spring:
                  carbonSpring(layered) ?? CarbonMotion.of(context).stateSpring,
              builder: (context, t, _) => SizedBox.square(
                dimension: side * t.clamp(0.0, 1.0),
                child: t <= 0.01
                    ? null
                    : CarbonFrame(
                        decoration: CarbonDecoration(round: true, fill: ink),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Carbon's focus on a small control: `outline: 2px solid $focus;
// outline-offset: 1px`, round on a radio, a pill on a toggle, the box's
// own corners on a checkbox.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, this.plane, this.direction);

  final Color color;

  // What it goes round.
  final CarbonDecoration plane;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    carbonOutlineOutside(plane, Offset.zero & size, 2, direction),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.plane != plane || old.direction != direction;
}

/// A focus ring around [child].
///
/// It follows the corners of [decoration], or of a [CarbonFrame] as [child], or
/// has the given [radius].
class CarbonChoiceFocus extends StatelessWidget {
  /// A ring around [child] while [shown].
  const CarbonChoiceFocus({
    super.key,
    required this.shown,
    required this.child,
    this.round = false,
    this.radius = 2,
    this.decoration,
  });

  /// Whether the ring shows.
  final bool shown;

  /// What it stands around.
  final Widget child;

  /// Whether [child] is a circle.
  final bool round;

  /// The corner radius of [child].
  final double radius;

  /// The decoration whose corners the ring follows; null uses the one of
  /// [child], or [round] and [radius].
  final CarbonDecoration? decoration;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: shown
        ? _RingPainter(
            CarbonTheme.of(context).colors.focus,
            decoration ??
                switch (child) {
                  CarbonFrame(:final decoration) => decoration,
                  _ => CarbonDecoration(
                    round: round,
                    radii: BorderRadius.circular(radius),
                  ),
                },
            Directionality.of(context),
          )
        : null,
    child: child,
  );
}

/// The drawn switch, without its behaviour. For one that can be pressed use a
/// [CarbonSwitch].
class CarbonSwitchIndicator extends StatelessWidget {
  /// A switch that is on when [value] is true.
  const CarbonSwitchIndicator({
    super.key,
    required this.states,
    required this.value,
    this.style,
    this.showsFocus = true,
    this.small = false,
    this.onChanged,
  });

  /// The switch's states.
  final Set<WidgetState> states;

  /// Whether it is on.
  final bool value;

  /// Its style, over [CarbonThemeData.switchStyle] and
  /// [CarbonThemeData.toggleStyle]. `iconColor` and `iconSize` are the thumb's.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`. Also uses
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Whether it shows the focus; false when the row around it does.
  final bool showsFocus;

  /// Whether it is 32 by 16 in place of 48 by 24.
  final bool small;

  /// Called with the new value when a finger or a mouse pushes the thumb to the
  /// other side. Null when it can't be pushed.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) =>
      RawSwitchDrag(value: value, onChanged: onChanged, builder: _build);

  Widget _build(BuildContext context, RawSwitchThumb at) {
    final value = at.isOn;
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final given = {...states, if (value) WidgetState.selected};
    final layered = RawStyleOf([
      style,
      theme.switchStyle,
      theme.toggleStyle,
    ], given);
    final off = states.contains(WidgetState.disabled);
    // Carbon rings a toggle that holds the focus and one that is held down
    // (`.cds--toggle:active .cds--toggle__switch`).
    final focused =
        !off &&
        (showsFocus && states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed) ||
            at.isHeld);
    final size = carbonIndicatorSize(
      layered,
      small ? const Size(32, 16) : theme.metrics.switchSize,
    );
    final thumb = layered.iconSize ?? (small ? 10 : theme.metrics.switchThumb);
    final inset = (size.height - thumb) / 2;
    final radii = BorderRadius.circular(size.height / 2);
    final track = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        fill: off
            ? c.buttonDisabled
            : value
            ? c.supportSuccess
            : c.toggleOff,
        overlayColor: layered.overlayColor?.resolve(given),
        radii: radii,
      ),
      corners: const RawCorners.all(RawCorner.full),
      size: size,
    );
    final knob = off
        ? c.iconOnColorDisabled
        : layered.iconColor ?? c.iconOnColor;
    return carbonLayers(
      layered,
      given,
      SizedBox.fromSize(
        size: size,
        child: CustomPaint(
          foregroundPainter: focused
              ? _RingPainter(c.focus, track, Directionality.of(context))
              : null,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: at.position),
            duration: at.isHeld || rawReduceMotionOf(context)
                ? Duration.zero
                : CarbonMotion.fast01,
            curve: CarbonMotion.exitCurve,
            builder: (context, t, _) {
              final travel = size.width - thumb - 2 * inset;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: CarbonFrame(decoration: track)),
                  PositionedDirectional(
                    start: inset + travel * t,
                    top: inset,
                    width: thumb,
                    height: thumb,
                    child: CarbonFrame(
                      decoration: CarbonDecoration(round: true, fill: knob),
                      child: small && value && t > 0.99
                          ? CustomPaint(
                              painter: _SmallCheckPainter(
                                off ? c.buttonDisabled : c.supportSuccess,
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// The check in a small toggle's knob: Carbon's 6 × 5 mark, set in a 10 knob.
class _SmallCheckPainter extends CustomPainter {
  const _SmallCheckPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 10;
    final p = Path()
      ..moveTo(2.6 * k, 5.2 * k)
      ..lineTo(4.3 * k, 6.9 * k)
      ..lineTo(7.4 * k, 3.6 * k);
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * k,
    );
  }

  @override
  bool shouldRepaint(_SmallCheckPainter old) => old.color != color;
}
