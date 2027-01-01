/// [BrutalDialPicker], a value set on an arc.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'arc_words.dart';
import 'shared/chart_marks.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value that the user sets on an arc, such as the temperature of a room. The
/// value is shown in the middle with [label] below it, and the ends of the
/// scale below those of the arc.
///
/// A tap moves the knob there, and it can be dragged. The arrow keys change the
/// value by [step], Page Up and Page Down by [pageStep], and Home and End go to
/// the ends. A screen reader reads [semanticLabel], or [label], and the value
/// as [format] writes it.
///
/// ```dart
/// BrutalDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatFigure(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
///
/// {@category Inputs}
class BrutalDialPicker extends StatelessWidget {
  /// A dial that shows [value].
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

  /// The value, from [min] to [max].
  final double value;

  /// Called with each new value; null disables the dial.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The step of the arrow keys and of dragging.
  final double step;

  /// The step of Page Up and Page Down; null uses a tenth of the scale.
  final double? pageStep;

  /// Writes the value for the screen and a screen reader; null writes the
  /// number alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The label below the value.
  final String? label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The width and height.
  final double size;

  /// Called when the user starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user has finished changing the value.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatFigure(v);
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
                  child: BrutalArcWords(
                    reading: d.label,
                    readingStyle: type.headline.copyWith(
                      fontFeatures: figures,
                      color: !enabled
                          ? c.disabled
                          : error
                          ? c.danger
                          : c.foreground,
                    ),
                    label: label,
                    labelStyle: type.label.copyWith(
                      color: enabled ? c.foreground : c.disabled,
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
