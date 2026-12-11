/// Cyberdeck's dial picker: [CyberdeckDialPicker], a value set round an
/// arc, its readout in the middle.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value set round an arc, such as a heating's temperature or a gain: the
/// slider's rail bent round three quarters of a circle, its vernier ticks
/// outside it, the fill ink to the slider's diamond thumb, the readout in
/// the middle ([format]: "21 °C") with [label] under it, and the scale's
/// ends under the arc's.
///
/// A press on the dial moves the thumb there and a drag carries it round.
/// The arrow keys step it, Page Up and Page Down by [pageStep], Home and
/// End to the ends; a screen reader hears a slider with [semanticLabel] (or
/// [label]) and the value in [format]'s words. The keyboard's focus sets
/// the pips round the thumb, as the slider's; held, the hollow diamond
/// fills; inside a field in error the rail and the readout take the danger
/// ink. Right to left the scale runs the other way round.
///
/// ```dart
/// CyberdeckDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatDecimal(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
class CyberdeckDialPicker extends StatelessWidget {
  /// A dial picker at [value].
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

  /// The value in words, shown in the middle and at the arc's ends and read
  /// to a screen reader; null writes the figure alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What the value is, shown under it.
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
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
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            d.label,
                            maxLines: 1,
                            style: type.figure.copyWith(
                              fontFeatures: figures,
                              color: !enabled
                                  ? c.textFaint
                                  : error
                                  ? c.danger
                                  : c.text,
                            ),
                          ),
                          if (label case final words?)
                            Text(
                              words,
                              maxLines: 1,
                              style: type.label.copyWith(
                                color: enabled ? c.textMuted : c.textFaint,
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
