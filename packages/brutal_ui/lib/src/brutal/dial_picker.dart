/// Brutal's dial picker: [BrutalDialPicker], a value set round an arc, its
/// figure written in the middle.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/chart_marks.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value set round an arc, such as a heating's temperature: the slider's
/// ruled track bent round three quarters of a circle on its hard shadow,
/// inked in the text colour to the slider's square thumb, the value written
/// in the headline's figures in the middle ([format]: "21 °C") with [label]
/// under it, and the scale's ends under the arc's. Neo-brutalism has no dial
/// of its own; this one is its slider bent round.
///
/// A press on the dial moves the thumb there and a drag carries it round;
/// the thumb sinks onto its shadow while held. The arrow keys step it, Page
/// Up and Page Down by [pageStep], Home and End to the ends; a screen reader
/// hears a slider with [semanticLabel] (or [label]) and the value in
/// [format]'s words. The keyboard's focus rings the thumb as it rings the
/// slider's; inside a field in error the track's rule and the value take the
/// danger colour. Right to left the scale runs the other way round.
///
/// ```dart
/// BrutalDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatDecimal(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
///
/// {@category Inputs}
class BrutalDialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const BrutalDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.pageStep,
    this.format,
    this.label,
    this.semanticLabel,
    this.size = 220,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with each new value; null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The scale's lowest value.
  final double min;

  /// The scale's highest value.
  final double max;

  /// What the arrow keys and a drag move by.
  final double step;

  /// What Page Up and Page Down move by; null: a tenth of the scale.
  final double? pageStep;

  /// The value in words, written in the middle and at the arc's ends and
  /// read to a screen reader; null writes the figure alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What the value is, written under it.
  final String? label;

  /// What the value is, for a screen reader; null: [label].
  final String? semanticLabel;

  /// The dial's side.
  final double size;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the value settles.
  final ValueChanged<double>? onChangeEnd;

  /// The dial's focus node; null: its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
    const figures = [FontFeature.tabularFigures()];
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      pageStep: pageStep,
      format: format,
      semanticLabel: semanticLabel ?? label,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, d) {
        final states = d.states;
        final enabled = !states.contains(WidgetState.disabled);
        final error = states.contains(WidgetState.error);
        // The thumb and its shadow stay inside the dial.
        final radius = size / 2 - _thumb / 2 - theme.shadowReach - 2;
        final centre = Offset(size / 2, size / 2);
        final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final quiet = type.caption.copyWith(
          fontFeatures: figures,
          color: enabled ? c.foreground : c.disabled,
        );
        // An end of the scale written under where the arc ends.
        Widget end(double v) {
          final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 64.0;
          return Positioned(
            left: x.dx - width / 2,
            top: x.dy + _thumb / 2 + BrutalSpacing.tight,
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(written(v), maxLines: 1, style: quiet),
            ),
          );
        }

        return SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    details: d,
                    theme: theme,
                    direction: direction,
                    rule: !enabled
                        ? c.disabled
                        : error
                        ? c.danger
                        : theme.ruleColor,
                    ink: enabled ? c.foreground : c.disabled,
                    enabled: enabled,
                    radius: radius,
                  ),
                ),
              ),
              // The figures in the middle, shrinking to stay inside the arc.
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size / 2 - radius * 0.62),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            d.label,
                            maxLines: 1,
                            style: type.headline.copyWith(
                              fontFeatures: figures,
                              color: !enabled
                                  ? c.disabled
                                  : error
                                  ? c.danger
                                  : c.foreground,
                            ),
                          ),
                          if (label case final words?)
                            Text(
                              words,
                              maxLines: 1,
                              style: type.label.copyWith(
                                color: enabled ? c.foreground : c.disabled,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              end(d.min),
              end(d.max),
              Positioned(
                left: at.dx - _thumb / 2,
                top: at.dy - _thumb / 2,
                width: _thumb,
                height: _thumb,
                child: _Thumb(states: states),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 220.0));
  }
}

// The slider's thumb: a square surface on the rule with its hard shadow,
// sinking onto it while held, ringed under the keyboard's focus.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.states});

  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    final layered = RawStyleOf(
      [theme.sliderStyle],
      {...states, if (held) WidgetState.pressed},
    );
    return AnimatedBrutalSurface(
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: layered.backgroundColor ?? c.surface,
          border:
              layered.ruleColor(c) ?? (disabled ? c.disabled : c.foreground),
          foreground: c.foreground,
          shadow: disabled
              ? theme.shadowColor.withValues(alpha: 0)
              : theme.shadowColor,
          travel: brutalTravel({...states, if (held) WidgetState.pressed}),
          focus: states.contains(WidgetState.focused)
              ? theme.focusColorOn(c.foreground)
              : c.foreground.withValues(alpha: 0),
        ),
      ),
    );
  }
}

// The slider's ruled track bent round on its hard shadow, inked in the text
// colour from the start to the value, square at its ends.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.theme,
    required this.direction,
    required this.rule,
    required this.ink,
    required this.enabled,
    required this.radius,
  });

  final RawDialDetails details;
  final BrutalThemeData theme;
  final TextDirection direction;
  final Color rule;
  final Color ink;
  final bool enabled;
  final double radius;

  // The arc from [from] through [sweep] as a band, square at its ends.
  Path _arc(Offset centre, double from, double sweep) {
    final outer = Rect.fromCircle(center: centre, radius: radius + _track / 2);
    final inner = Rect.fromCircle(center: centre, radius: radius - _track / 2);
    return Path()
      ..arcTo(outer, from, sweep, true)
      ..arcTo(inner, from + sweep, -sweep, false)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = theme.colors;
    final centre = Offset(size.width / 2, size.height / 2);
    final band = _arc(centre, d.startAngle, d.sweepAngle);
    if (enabled) paintBrutalShadow(canvas, band, theme, direction);
    canvas.drawPath(band, Paint()..color = c.surface);
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 0) {
      canvas.drawPath(_arc(centre, d.startAngle, to), Paint()..color = ink);
    }
    final width = theme.borderWidth;
    if (width <= 0) return;
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = rule,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.theme != theme ||
      old.direction != direction ||
      old.rule != rule ||
      old.ink != ink ||
      old.enabled != enabled ||
      old.radius != radius;
}

// The thumb's side, as the slider's.
const double _thumb = 28;

// The track's thickness, as the slider's.
const double _track = 12;
