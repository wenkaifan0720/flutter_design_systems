/// Fluent's dial picker: [Fluent2DialPicker], the slider's rail bent round
/// its value.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/key_focus.dart';
import '../../parts/well.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A number set round a dial, as a thermostat's or a volume's: Fluent's
/// slider bent into the gauge's open arc. Its rail in the accessible
/// stroke, filled in the brand to the value, carries the slider's thumb (a
/// brand core in a ring of the ground); the value stands in the middle in
/// Title 2 figures of one width, [label] under it, and the scale's ends
/// under the arc's.
///
/// A press on the arc or a drag round it sets the value, in [step]s.
/// Focused by the keyboard, the thumb takes Fluent's focus ring; the arrow
/// keys move a step, Page Up and Page Down [pageStep], Home and End to the
/// ends. A screen reader hears a slider named [semanticLabel] (or [label])
/// with the value as [format] writes it. Right to left the arc rises from
/// the right. Inside a field in error the fill, the thumb's core and the
/// value take the danger red.
class Fluent2DialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const Fluent2DialPicker({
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

  /// The value in words, written in the middle and under the arc's ends and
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
    final t = context.fluent2Theme;
    final c = t.colors;
    final danger = t.sharedColors.paletteRedForeground1;
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The dial stands where its column starts, as a slider does, never
    // centred in it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawDialPicker(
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
          final pressed = states.contains(WidgetState.pressed);
          final hovered = states.contains(WidgetState.hovered);
          // The thumb and its focus ring stay inside the dial.
          const reach = _thumb / 2 + _ring + 2;
          final radius = size / 2 - reach;
          final centre = Offset(size / 2, size / 2);
          final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
          final fill = !enabled
              ? c.neutralForegroundDisabled
              : error
              ? danger
              : pressed
              ? c.compoundBrandBackgroundPressed
              : hovered
              ? c.compoundBrandBackgroundHover
              : c.compoundBrandBackground;
          final quiet = t.caption1
              .figuresIn(t)
              .c(enabled ? t.textSecondary : c.neutralForegroundDisabled);
          // An end of the scale written under where the arc ends.
          Widget end(double v) {
            final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
            final width = reach * 2 + _ring * 4;
            return Positioned(
              left: (x.dx - width / 2).clamp(0, size - width),
              top: x.dy + _thumb / 2 + t.spacing.xxs,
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
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialPainter(
                      details: d,
                      radius: radius,
                      rail: enabled
                          ? c.neutralStrokeAccessible
                          : fluent2Step(t, c.neutralStrokeDisabled),
                      fill: fill,
                      ground: c.neutralBackground1,
                      edge: enabled
                          ? c.neutralStroke1
                          : c.neutralForegroundDisabled,
                    ),
                  ),
                ),
                // The value and its label in the middle, shrinking to stay
                // inside the arc.
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(reach + _rail + t.spacing.l),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.label,
                              maxLines: 1,
                              style: t.title2
                                  .figuresIn(t)
                                  .c(
                                    !enabled
                                        ? c.neutralForegroundDisabled
                                        : error
                                        ? danger
                                        : t.textPrimary,
                                  ),
                            ),
                            if (label case final words?)
                              Text(
                                words,
                                maxLines: 1,
                                style: t.body1.c(
                                  enabled
                                      ? t.textSecondary
                                      : c.neutralForegroundDisabled,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                end(min),
                end(max),
                // Fluent's focus ring round the thumb, the keyboard's only.
                Positioned(
                  left: at.dx - _thumb / 2 - _ring,
                  top: at.dy - _thumb / 2 - _ring,
                  width: _thumb + 2 * _ring,
                  height: _thumb + 2 * _ring,
                  child: IgnorePointer(
                    child: Fluent2KeyRing(
                      focused: states.contains(WidgetState.focused),
                      radius: _thumb / 2 + _ring,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
      ..add(DoubleProperty('size', size, defaultValue: 220.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          String Function(double, RawWidgetsLocalizations)?
        >.has('format', format),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The slider's thumb, its rail and the room its focus ring stands off it.
const double _thumb = 20;
const double _rail = 4;
const double _ring = 4;

// The slider's rail along the arc, the brand fill to the value over it, and
// the slider's thumb at the value.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.details,
    required this.radius,
    required this.rail,
    required this.fill,
    required this.ground,
    required this.edge,
  });

  final RawDialDetails details;
  final double radius;
  final Color rail;
  final Color fill;
  final Color ground;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = size.center(Offset.zero);
    final ring = Rect.fromCircle(center: centre, radius: radius);
    Paint band(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _rail
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(ring, d.startAngle, d.sweepAngle, false, band(rail));
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() > 1e-6) {
      canvas.drawArc(ring, d.startAngle, sweep, false, band(fill));
    }
    // The slider's thumb: a core of the fill in a ring of the ground, its
    // rim a hairline.
    final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
    canvas.drawCircle(at, _thumb / 2, Paint()..color = ground);
    canvas.drawCircle(at, _thumb / 2 - _thumb * 0.2, Paint()..color = fill);
    canvas.drawCircle(
      at,
      _thumb / 2 - _thumb * 0.025,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, _thumb * 0.05)
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.radius != radius ||
      old.rail != rail ||
      old.fill != fill ||
      old.ground != ground ||
      old.edge != edge;
}
