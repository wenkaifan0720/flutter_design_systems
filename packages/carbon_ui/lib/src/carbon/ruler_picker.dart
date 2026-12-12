/// Carbon's ruler picker: [CarbonRulerPicker], a scale slid in a field under
/// a fixed mark.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/field_box.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A number set by sliding a scale along a field under a fixed mark: a
/// weight, a length, a long range where each step counts. Carbon has no
/// ruler; this one is drawn from its slider and its fields: hairline ticks
/// in `border-strong`, a label under each long one, the mark in the
/// slider's `layer-selected-inverse`, the value over the field in
/// `heading-04` figures of one width.
///
/// Drag the scale, or fling it and let it settle on a step. With the picker
/// focused the arrow keys move a step, Page Up and Page Down [majorEvery]
/// steps, Home and End to the ends, and the field takes Carbon's 2 px focus
/// outline. A screen reader hears a slider named [semanticLabel] with the
/// value as [format] writes it ("68 kg"). Right to left the values grow to
/// the left. Inside a field in error the field takes the error outline and
/// the value and the mark `support-error`.
///
/// It spans the width it is given; its height follows the text size.
///
/// ```dart
/// CarbonRulerPicker(value: 68, min: 30, max: 200, onChanged: (kg) {}, semanticLabel: 'Weight', format: (v, l) => '${l.formatDecimal(v)} kg')
/// ```
///
/// {@category Forms}
class CarbonRulerPicker extends StatelessWidget {
  /// A ruler picker at [value], between [min] and [max].
  const CarbonRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value under the mark.
  final double value;

  /// Called with each new value: a step crossed while the scale moves, a
  /// key, a screen reader's increase or decrease. Null turns the picker off.
  final ValueChanged<double>? onChanged;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// How many steps from one labelled tick to the next.
  final int majorEvery;

  /// Writes a value for the labels, the figures over the field and a screen
  /// reader, with its unit ("68 kg"); null: the reader's numbers.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it ("Weight").
  final String? semanticLabel;

  /// A drag or a fling begun.
  final ValueChanged<double>? onChangeStart;

  /// A drag or a fling settled.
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
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The scale's numbers at both ends, so the line holds their script.
    final sample = '${written(min)} ${written(max)}';
    // The numbers the scale starts with and its last, the widest among them.
    final ends = {
      for (var i = 0; i < 4; i++)
        written(math.min(max, min + i * majorEvery * step)),
      written(max),
    };
    final figures = type.label01.tabular;
    final reading = type.heading04.tabular;
    // The field holds the ticks and, under the long ones, their labels: it
    // grows with the labels' line, as a field grows round its words.
    final scaleHeight =
        _tickZone + _lineOf(context, figures, scaler, sample).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((n) => _lineOf(context, figures, scaler, n).width)
        .reduce(math.max);
    final every = ((widest + _gap) / (_spacing * majorEvery)).ceil();
    bool numbered(RawRulerTickDetails tick) =>
        tick.isMajor &&
        ((tick.value - min) / (step * majorEvery)).round() % every == 0;
    return SizedBox(
      height:
          _lineOf(context, reading, scaler, sample).height +
          CarbonSpacing.spacing03 +
          scaleHeight +
          2 * _inset,
      child: RawRulerPicker(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        majorEvery: majorEvery,
        spacing: _spacing,
        format: format,
        semanticLabel: semanticLabel,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        tickBuilder: (context, tick) {
          final ink = onChanged == null ? c.textDisabled : c.borderStrong01;
          return SizedBox(
            height: scaleHeight,
            child: Column(
              children: [
                // Hairlines from the field's top: a short one each step, a
                // long one at each labelled value.
                Container(width: 1, height: tick.isMajor ? 16 : 8, color: ink),
                if (numbered(tick)) ...[
                  const SizedBox(height: _tickZone - 16),
                  Flexible(
                    child: OverflowBox(
                      maxWidth: double.infinity,
                      fit: OverflowBoxFit.deferToChild,
                      child: Text(
                        tick.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: figures.copyWith(
                          color: onChanged == null
                              ? c.textDisabled
                              : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        builder: (context, ruler, scale) {
          final states = ruler.states;
          final enabled = !states.contains(WidgetState.disabled);
          final error = states.contains(WidgetState.error);
          final mark = !enabled
              ? c.borderDisabled
              : error
              ? c.supportError
              : c.layerSelectedInverse;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: reading.copyWith(
                  color: !enabled
                      ? c.textDisabled
                      : error
                      ? c.textError
                      : c.textPrimary,
                ),
              ),
              const SizedBox(height: CarbonSpacing.spacing03),
              Expanded(
                child: CarbonFieldBox(
                  style: RawStyleOf([theme.textFieldStyle], states),
                  enabled: enabled,
                  focused: states.contains(WidgetState.focused),
                  focusShown: states.contains(WidgetState.focused),
                  hovered: states.contains(WidgetState.hovered),
                  isError: error,
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: _inset),
                    child: Stack(
                      children: [
                        // The scale fades out towards the field's ends.
                        Positioned.fill(
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                Color(0x00000000),
                                Color(0xFF000000),
                                Color(0xFF000000),
                                Color(0x00000000),
                              ],
                              stops: [0, 0.12, 0.88, 1],
                            ).createShader(bounds),
                            child: scale,
                          ),
                        ),
                        // The mark: a 2 px rule from the field's top, longer
                        // than the longest tick.
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 2,
                            height: _tickZone - 2,
                            color: mark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
      ..add(IntProperty('majorEvery', majorEvery, defaultValue: 10))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The room between two steps along the scale.
const double _spacing = 10;

// The least room between two numbers.
const double _gap = 8;

// The long tick's length and the room under it before its label, where the
// mark ends, so it never stands on the label it picks.
const double _tickZone = 24;

// The room under the labels, inside the field.
const double _inset = 8;

// [sample] on one line at the reader's text size, under the page's line
// height rules: the scale's own words, whose script may stand taller than
// Latin figures.
Size _lineOf(
  BuildContext context,
  TextStyle style,
  TextScaler scaler,
  String sample,
) {
  final ambient = DefaultTextStyle.of(context);
  final painter = TextPainter(
    text: TextSpan(text: sample, style: ambient.style.merge(style)),
    textDirection: Directionality.of(context),
    textScaler: scaler,
    maxLines: 1,
    textHeightBehavior:
        DefaultTextHeightBehavior.maybeOf(context) ??
        ambient.textHeightBehavior,
  )..layout();
  final line = painter.size;
  painter.dispose();
  return line;
}
