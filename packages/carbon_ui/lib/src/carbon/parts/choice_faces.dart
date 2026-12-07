/// The surfaces of Carbon's small choices, for a part built from them: a
/// radio's and a switch's surface, the tick, the plate under a pointer and
/// the keyline a small control's box stands on.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';
import '../theme.dart';
import 'spring.dart';
import 'styled.dart';

/// The plate under a small choice: none. Carbon's checkbox, radio button
/// and toggle take no hover or press plate; their focus is Carbon's focus
/// outline round the box. Kept for a style's [RawStyle.overlayColor].
Color? carbonChoiceOverlay(
  CarbonColors c,
  Set<WidgetState> states, {
  bool showsFocus = true,
}) => null;

/// The same as [carbonChoiceOverlay].
@Deprecated('Use carbonChoiceOverlay. This was deprecated in carbon_ui 0.2.1.')
Color? carbonChoiceWash(
  CarbonColors c,
  Set<WidgetState> states, {
  bool showsFocus = true,
}) => carbonChoiceOverlay(c, states, showsFocus: showsFocus);

/// A straight tick (or a dash for mixed), drawn on as it appears.
class CarbonChoiceTick extends StatelessWidget {
  /// A tick for [value] (null: mixed) in [color].
  const CarbonChoiceTick({
    super.key,
    required this.value,
    required this.color,
    this.spring,
  });

  /// Ticked, mixed (null) or not.
  final bool? value;

  /// Its text colour.
  final Color color;

  /// The spring it is drawn on with; null: the theme's state motion.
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

/// A small control's surface beside its text, laid out as wide as its box,
/// so the box stands on the row's start edge (a column's keyline, where a
/// field's plane and label start); the plate round it reaches past the
/// edge outward and the row is the target.
class CarbonOnKeyline extends StatelessWidget {
  /// [child] on the keyline.
  const CarbonOnKeyline({super.key, required this.child});

  /// The control's surface.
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

/// Carbon's radio button (`.cds--radio-button__appearance`): an 18 circle
/// ruled 1 px in `icon-primary`, an 8 dot in `icon-primary` when chosen;
/// `icon-disabled` when off, the rule in `support-error` when wrong. Focus
/// draws Carbon's 2 px `focus` ring 1 px out from the circle. No plate.
typedef CarbonRadioIndicator = CarbonRadioFace;

/// The same as [CarbonRadioIndicator], under its old name.
@Deprecated('Use CarbonRadioIndicator. This was deprecated in carbon_ui 0.2.1.')
class CarbonRadioFace extends StatelessWidget {
  /// The surface.
  const CarbonRadioFace({
    super.key,
    required this.states,
    this.showsFocus = true,
    this.style,
  });

  /// The radio's states.
  final Set<WidgetState> states;

  /// Whether the surface shows the keyboard's focus; false where the row
  /// round it shows it.
  final bool showsFocus;

  /// The part's style, for [states]: the circle's fill ([RawStyle.backgroundColor]),
  /// line ([RawStyle.side], else [RawStyle.sideColor]), outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows] and
  /// size ([RawStyle.fixedSize], at most [RawStyle.maximumSize]); an overlay
  /// ([RawStyle.overlayColor]); the dot's text colour and side ([RawStyle.iconColor],
  /// [RawStyle.iconSize]) and the motion it grows on ([RawStyle.motion]).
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
    return SizedBox.fromSize(
      size: face,
      child: CustomPaint(
        foregroundPainter: focused ? _RingPainter(c.focus, round: true) : null,
        child: CarbonFrame(
          decoration: carbonStyledDecoration(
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
          ),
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
  const _RingPainter(this.color, {this.round = false, this.radius = 2});

  final Color color;
  final bool round;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (round) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius + 2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.round != round || old.radius != radius;
}

/// Carbon's focus ring round a small control's box: 2 px in `focus`, 1 px
/// out from it, following its corners ([radius]; [round] for a circle).
class CarbonChoiceFocus extends StatelessWidget {
  /// A ring round [child] while [shown].
  const CarbonChoiceFocus({
    super.key,
    required this.shown,
    required this.child,
    this.round = false,
    this.radius = 2,
  });

  /// Whether the ring shows.
  final bool shown;

  /// The box.
  final Widget child;

  /// Whether the box is a circle.
  final bool round;

  /// The box's corner radius.
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: shown
        ? _RingPainter(
            CarbonTheme.of(context).colors.focus,
            round: round,
            radius: radius,
          )
        : null,
    child: child,
  );
}

/// Carbon's toggle (`.cds--toggle__switch`): a 48 × 24 pill in
/// `toggle-off`, `support-success` when on, an 18 knob in `icon-on-color`
/// 3 in from its ends that slides over Carbon's `fast-01`; disabled, the
/// pill in `button-disabled` and the knob in `icon-on-color-disabled`.
/// [small] is Carbon's small toggle: 32 × 16, a 10 knob with Carbon's check
/// in it when on. Focus draws Carbon's 2 px `focus` ring 1 px out from the
/// pill. No plate.
typedef CarbonSwitchIndicator = CarbonSwitchFace;

/// The same as [CarbonSwitchIndicator], under its old name.
@Deprecated(
  'Use CarbonSwitchIndicator. This was deprecated in carbon_ui 0.2.1.',
)
class CarbonSwitchFace extends StatelessWidget {
  /// The surface.
  const CarbonSwitchFace({
    super.key,
    required this.states,
    required this.value,
    this.style,
    this.showsFocus = true,
    this.small = false,
  });

  /// The switch's states.
  final Set<WidgetState> states;

  /// On or off.
  final bool value;

  /// Overrides, over [CarbonThemeData.switchStyle] (then
  /// [CarbonThemeData.toggleStyle]), for its state (selected while on):
  /// the pill's fill ([RawStyle.backgroundColor]), a frame ([RawStyle.side], else
  /// [RawStyle.sideColor]), outline (a pill unless [RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners] give another),
  /// [RawStyle.shadows] and size ([RawStyle.fixedSize],
  /// [RawStyle.minimumSize], [RawStyle.maximumSize]); the knob's text colour
  /// ([RawStyle.iconColor]) and side ([RawStyle.iconSize]); an overlay
  /// ([RawStyle.overlayColor]); the motion it slides on ([RawStyle.motion]); and
  /// what stands under and over the surface ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// Whether the surface shows the keyboard's focus; false where the row round
  /// it shows it.
  final bool showsFocus;

  /// Carbon's small toggle: 32 × 16.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final given = {...states, if (value) WidgetState.selected};
    final layered = RawStyleOf([
      style,
      theme.switchStyle,
      theme.toggleStyle,
    ], given);
    final off = states.contains(WidgetState.disabled);
    final focused = showsFocus && states.contains(WidgetState.focused) && !off;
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
              ? _RingPainter(c.focus, radius: size.height / 2)
              : null,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value ? 1 : 0),
            duration: rawReduceMotionOf(context)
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
