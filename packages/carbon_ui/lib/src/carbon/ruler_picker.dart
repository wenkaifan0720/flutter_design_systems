/// A ruler to drag for a number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/field_box.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A ruler to drag, for choosing a number such as a weight. It is as wide as it
/// is allowed to be.
///
/// The arrow keys move it by [step], Page Up and Page Down by [majorEvery]
/// steps.
///
/// ```dart
/// CarbonRulerPicker(value: 68, min: 30, max: 200, onChanged: (kg) {}, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg')
/// ```
///
/// {@category Forms}
class CarbonRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max], at [value].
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

  /// How many steps there are from one long mark to the next.
  final int majorEvery;

  /// The text of a value, such as with a unit; null writes only the number.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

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
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, words) ?? words.formatFigure(v);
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
