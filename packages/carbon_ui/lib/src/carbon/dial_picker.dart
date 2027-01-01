/// A dial to turn for a number.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'layer.dart';
import 'parts/arc_words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A dial to turn, for choosing a number such as a temperature.
///
/// The arrow keys move it by [step], Page Up and Page Down by [pageStep].
///
/// ```dart
/// CarbonDialPicker(value: 21, min: 10, max: 30, step: 0.5, label: 'Living room', onChanged: (degrees) {}, format: (v, l) => '${l.formatFigure(v)} °C')
/// ```
///
/// {@category Forms}
class CarbonDialPicker extends StatelessWidget {
  /// A dial from [min] to [max], at [value].
  const CarbonDialPicker({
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
    this.size = 200,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value, from [min] to [max].
  final double value;

  /// Called with each new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The distance between two values.
  final double step;

  /// How far Page Up and Page Down move it; null is a tenth of the range.
  final double? pageStep;

  /// The text of a value, such as with a unit; null writes only the number.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The label below the value, also the name for a screen reader.
  final String? label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its width and height.
  final double size;

  /// Called with the value when a change starts.
  final ValueChanged<double>? onChangeStart;

  /// Called with the new value when a change is finished.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatFigure(v);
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
        final ink = !enabled
            ? c.borderDisabled
            : error
            ? c.supportError
            : c.layerSelectedInverse;
        // The grown thumb stays inside the dial.
        final radius = size / 2 - 12;
        final centre = Offset(size / 2, size / 2);
        final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final quiet = type.label01.tabular.copyWith(
          color: enabled ? c.textSecondary : c.textDisabled,
        );
        // An end of the scale written under where the arc ends.
        Widget end(double v) {
          final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 56.0;
          return Positioned(
            left: x.dx - width / 2,
            top: x.dy + 12,
            bottom: 0,
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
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
                    track: enabled ? c.borderSubtle01 : c.borderDisabled,
                    ink: ink,
                    radius: radius,
                  ),
                ),
              ),
              // The figures in the middle, shrinking to stay inside the arc.
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size / 2 - radius * 0.66),
                  child: CarbonArcWords(
                    reading: d.label,
                    readingStyle: type.heading05.tabular.copyWith(
                      color: !enabled
                          ? c.textDisabled
                          : error
                          ? c.textError
                          : c.textPrimary,
                    ),
                    label: label,
                    labelStyle: type.label01.copyWith(
                      color: enabled ? c.textSecondary : c.textDisabled,
                    ),
                  ),
                ),
              ),
              end(d.min),
              end(d.max),
              Positioned(
                left: at.dx - 10,
                top: at.dy - 10,
                width: 20,
                height: 20,
                child: _Thumb(states: states, ink: ink),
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
      ..add(DoubleProperty('size', size, defaultValue: 200.0));
  }
}

// The slider's thumb: 14 round in its ink, 20 under a pointer, a press or
// the keyboard's focus (over `fast-02`); focused it turns `interactive`
// with a 1 px `layer` ring 2 in, held it keeps its ink in a 2 px
// `interactive` ring.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.states, required this.ink});

  final Set<WidgetState> states;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final c = CarbonTheme.of(context).colors;
    final enabled = !states.contains(WidgetState.disabled);
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    final focused = states.contains(WidgetState.focused);
    final grown =
        enabled && (held || focused || states.contains(WidgetState.hovered));
    final level = CarbonLayer.levelOf(context);
    final reduce = rawReduceMotionOf(context);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: grown ? 20 : 14),
        duration: reduce ? Duration.zero : CarbonMotion.fast02,
        curve: CarbonMotion.standardCurve,
        builder: (context, side, _) => SizedBox.square(
          dimension: side,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: focused && !held ? c.interactive : ink,
              shape: const CircleBorder(),
            ),
            child: !enabled || !(focused || held)
                ? null
                : Padding(
                    padding: EdgeInsets.all(held ? 0 : 2),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: CircleBorder(
                          side: held
                              ? BorderSide(color: c.interactive, width: 2)
                              : BorderSide(color: c.layerAt(level)),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// The track round the arc and the stretch over it to the value, square at
// its ends as Carbon's lines are.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.track,
    required this.ink,
    required this.radius,
  });

  final RawDialDetails details;
  final Color track;
  final Color ink;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final arc = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(arc, d.startAngle, d.sweepAngle, false, line..color = track);
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() < 1e-6) return;
    canvas.drawArc(arc, d.startAngle, sweep, false, line..color = ink);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.track != track ||
      old.ink != ink ||
      old.radius != radius;
}
