/// Carbon's dial picker: [CarbonDialPicker], the slider's thumb turned round
/// an arc.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'layer.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A number set by turning a thumb round an arc, as on a thermostat. Carbon
/// has no dial; this one is its slider bent round: a 4 px `border-subtle`
/// track from the lower left round the top to the lower right, the stretch
/// up to the value in `layer-selected-inverse`, the slider's round thumb at
/// its end. The value stands in the middle in `heading-05` figures of one
/// width, [label] under it, the scale's ends under the arc.
///
/// Press anywhere on the dial, or drag round it, to point it at a value; it
/// snaps to [step]. The thumb grows from 14 to 20 under a pointer, a press
/// or the keyboard's focus, and focused it turns `interactive` with a
/// `layer` ring inside, as the slider's does. With the dial focused the
/// arrow keys move a step, Page Up and Page Down [pageStep], Home and End to
/// the ends. A screen reader hears a slider named [semanticLabel] (else
/// [label]) with the value as [format] writes it ("21.5 °C"). Right to left
/// the arc rises from the right. Inside a field in error the stretch takes
/// `support-error` and the value `text-error`.
///
/// ```dart
/// CarbonDialPicker(value: 21, min: 10, max: 30, step: 0.5, label: 'Living room', onChanged: (degrees) {}, format: (v, l) => '${l.formatDecimal(v)} °C')
/// ```
///
/// {@category Forms}
class CarbonDialPicker extends StatelessWidget {
  /// A dial at [value], between [min] and [max].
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

  /// The value the thumb points at.
  final double value;

  /// Called with each new value. Null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The scale's least value, at the arc's start.
  final double min;

  /// The scale's greatest value, at the arc's end.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// A page key's change; null: a tenth of the range, at least a [step].
  final double? pageStep;

  /// Writes a value for the figures, the ends and a screen reader, with its
  /// unit ("21.5 °C"); null: the reader's numbers.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What it sets, under the figures ("Living room").
  final String? label;

  /// What a screen reader calls it; null: [label].
  final String? semanticLabel;

  /// The dial's width and height.
  final double size;

  /// A press or a drag begun.
  final ValueChanged<double>? onChangeStart;

  /// A press or a drag let go.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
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
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            d.label,
                            maxLines: 1,
                            style: type.heading05.tabular.copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : error
                                  ? c.textError
                                  : c.textPrimary,
                            ),
                          ),
                          if (label case final words?)
                            Text(
                              words,
                              maxLines: 1,
                              style: type.label01.copyWith(
                                color: enabled
                                    ? c.textSecondary
                                    : c.textDisabled,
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
