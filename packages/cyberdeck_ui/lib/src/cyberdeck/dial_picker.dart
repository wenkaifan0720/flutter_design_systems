/// [CyberdeckDialPicker], a value set on a dial.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'arc_words.dart';
import 'cut.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value that is set by turning, such as a temperature. The value is in the
/// middle, with [label] below it.
///
/// It can be dragged, or pressed where it should go. With a keyboard, the arrow
/// keys, Page Up, Page Down, Home and End change it.
///
/// ```dart
/// CyberdeckDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatFigure(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
class CyberdeckDialPicker extends StatelessWidget {
  /// A dial with the value [value].
  const CyberdeckDialPicker({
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

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The step of the arrow keys and of dragging.
  final double step;

  /// The step of Page Up and Page Down; null is a tenth of the scale.
  final double? pageStep;

  /// Writes the value, for the middle, the ends and a screen reader; null
  /// writes only the number.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The label below the value.
  final String? label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Its width.
  final double size;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the change is finished.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatFigure(v);
    const figures = [FontFeature.tabularFigures()];
    final night = c.brightness == Brightness.dark;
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
        final held = states.contains(WidgetState.pressed);
        final bar = !enabled
            ? c.edge
            : error
            ? c.danger
            : night
            ? c.fill
            : c.fillEdge;
        // The thumb and its pips stand inside the dial; the ticks run
        // outside the rail.
        final radius = size / 2 - _thumb / 2 - CyberdeckMetrics.pipReach - 2;
        final centre = Offset(size / 2, size / 2);
        final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final quiet = type.mono.copyWith(
          fontSize: 12,
          fontFeatures: figures,
          color: enabled ? c.textMuted : c.textFaint,
        );
        // An end of the scale shown under where the arc ends.
        Widget end(double v) {
          final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 64.0;
          return Positioned(
            left: x.dx - width / 2,
            top: x.dy + _thumb / 2 + CyberdeckSpacing.tight,
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(written(v), maxLines: 1, style: quiet),
            ),
          );
        }

        final reach = _thumb + 2 * CyberdeckMetrics.pipReach;
        return SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    details: d,
                    line: enabled ? (error ? c.danger : c.edge) : c.rule,
                    bar: bar,
                    radius: radius,
                  ),
                ),
              ),
              // The readout in the middle, shrinking to stay inside the arc.
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size / 2 - radius * 0.62),
                  child: CyberdeckArcWords(
                    reading: d.label,
                    readingStyle: type.figure.copyWith(
                      fontFeatures: figures,
                      color: !enabled
                          ? c.textFaint
                          : error
                          ? c.danger
                          : c.text,
                    ),
                    label: label,
                    labelStyle: type.label.copyWith(
                      color: enabled ? c.textMuted : c.textFaint,
                    ),
                  ),
                ),
              ),
              end(d.min),
              end(d.max),
              Positioned(
                left: at.dx - reach / 2,
                top: at.dy - reach / 2,
                width: reach,
                height: reach,
                child: Center(
                  child: CyberdeckPips(
                    shown: states.contains(WidgetState.focused),
                    color: c.focus,
                    border: _diamond,
                    spec: const CyberdeckPipSpec(gap: Offset.zero, legs: 7.5),
                    child: SizedBox.square(
                      dimension: _thumb,
                      child: CustomPaint(
                        painter: _ThumbPainter(
                          outer: bar,
                          core: c.background,
                          solid: held,
                        ),
                      ),
                    ),
                  ),
                ),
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

// The slider's diamond thumb's side.
const double _thumb = 22;

// The diamond's outline, for its pips.
const _diamond = RawCornerBorder(
  style: RawCornerStyle.bevel,
  borderRadius: BorderRadius.all(Radius.circular(_thumb / 2)),
);

// The slider's diamond: hollow at rest, solid while held.
class _ThumbPainter extends CustomPainter {
  const _ThumbPainter({
    required this.outer,
    required this.core,
    required this.solid,
  });

  final Color outer;
  final Color core;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    paintCyberdeckDiamond(
      canvas,
      centre,
      size.width / 2,
      Paint()..color = outer,
    );
    if (!solid) {
      paintCyberdeckDiamond(canvas, centre, 6.5, Paint()..color = core);
    }
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.outer != outer || old.core != core || old.solid != solid;
}

// The slider's rail bent round: a thin line, the fill ink to the value,
// vernier ticks outside it lit where the fill has passed, and a small
// diamond at each end.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.details,
    required this.line,
    required this.bar,
    required this.radius,
  });

  final RawDialDetails details;
  final Color line;
  final Color bar;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    final linePaint = Paint()..color = line;
    final barPaint = Paint()..color = bar;
    canvas.drawArc(
      rect,
      d.startAngle,
      d.sweepAngle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = line,
    );
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 0) {
      canvas.drawArc(
        rect,
        d.startAngle,
        to,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = bar,
      );
    }
    for (var i = 0; i <= 20; i++) {
      final angle = d.startAngle + d.sweepAngle * i / 20;
      final major = i % 5 == 0;
      final from = radius + _thumb / 2 - 4;
      final length = major ? 6.0 : 3.5;
      final lit = (angle - d.startAngle).abs() <= to.abs() + 1e-6 && to != 0;
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(angle, from),
        centre + RawGaugeDetails.offsetOf(angle, from + length),
        Paint()
          ..strokeWidth = major ? 1.5 : 1
          ..color = lit ? bar : line,
      );
    }
    // The start's diamond lights once the fill leaves it, the end's when
    // the fill reaches it.
    paintCyberdeckDiamond(
      canvas,
      centre + RawGaugeDetails.offsetOf(d.startAngle, radius),
      3.2,
      to != 0 ? barPaint : linePaint,
    );
    paintCyberdeckDiamond(
      canvas,
      centre + RawGaugeDetails.offsetOf(d.startAngle + d.sweepAngle, radius),
      3.2,
      (d.sweepAngle - to).abs() < 1e-6 ? barPaint : linePaint,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.line != line ||
      old.bar != bar ||
      old.radius != radius;
}
