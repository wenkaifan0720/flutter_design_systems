/// A ruler to set a value.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../material.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// Sets a value by moving a ruler under a mark, such as a weight.
///
/// When people need an exact number, use a [CivicNumberField]. It fills the
/// width it gets.
///
/// ```dart
/// CivicRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
///
/// {@category Forms}
class CivicRulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const CivicRulerPicker({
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

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many steps are between two numbers on the ruler.
  final int majorEvery;

  /// Writes a value, such as "68 kg", also for a screen reader; the number when
  /// null.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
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
    const figures = [FontFeature.tabularFigures()];
    final small = text.bodySmall.copyWith(fontFeatures: figures);
    final reading = text.headingM.copyWith(fontFeatures: figures);
    final live = onChanged != null;
    // The well holds the ticks and, under the long ones, their numbers: it
    // grows with the numbers' line, as a field grows round its words.
    final scaleHeight =
        _tickZone + _lineOf(context, small, scaler, sample).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((n) => _lineOf(context, small, scaler, n).width)
        .reduce(math.max);
    final every = ((widest + _gap) / (_spacing * majorEvery)).ceil();
    bool numbered(RawRulerTickDetails tick) =>
        tick.isMajor &&
        ((tick.value - min) / (step * majorEvery)).round() % every == 0;
    return SizedBox(
      height:
          _lineOf(context, reading, scaler, sample).height +
          CivicSpacing.s8 +
          scaleHeight +
          2 * (CivicMetrics.edge + _inset),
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
        tickBuilder: (context, tick) => SizedBox(
          height: scaleHeight,
          child: Column(
            children: [
              // Ticks from the well's top: a short one each step, a long
              // one at each numbered value.
              Container(
                width: tick.isMajor ? 2 : 1,
                height: tick.isMajor ? 18 : 10,
                color: !live
                    ? t.textDisabled
                    : tick.isMajor
                    ? t.textPrimary
                    : t.textSecondary,
              ),
              if (numbered(tick)) ...[
                const SizedBox(height: _tickZone - 18),
                Flexible(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    fit: OverflowBoxFit.deferToChild,
                    child: Text(
                      tick.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: small.copyWith(
                        color: live ? t.textSecondary : t.textDisabled,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        builder: (context, ruler, scale) {
          final states = ruler.states;
          final enabled = !states.contains(WidgetState.disabled);
          final error = states.contains(WidgetState.error);
          final mark = !enabled
              ? t.textDisabled
              : error
              ? t.danger
              : t.action;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: reading.copyWith(
                  color: !enabled
                      ? t.textDisabled
                      : error
                      ? t.danger
                      : t.textPrimary,
                ),
              ),
              const SizedBox(height: CivicSpacing.s8),
              Expanded(
                child: CivicWell(
                  fill: enabled ? t.background : t.disabledFill,
                  edgeColor: error
                      ? t.danger
                      : enabled
                      ? t.border
                      : t.textDisabled,
                  focused: states.contains(WidgetState.focused),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CivicMetrics.edge,
                      CivicMetrics.edge,
                      CivicMetrics.edge,
                      CivicMetrics.edge + _inset,
                    ),
                    child: Stack(
                      children: [
                        // The scale fades out towards the well's ends.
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
                              stops: [0, 0.14, 0.86, 1],
                            ).createShader(bounds),
                            child: scale,
                          ),
                        ),
                        // The mark: a 4 px bar from the well's top in the
                        // slider's fill, longer than the longest tick.
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 4,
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
const double _spacing = 12;

// The least room between two numbers.
const double _gap = 8;

// The long tick's length and the room under it before its number, where the
// mark ends, so it never stands on the number it picks.
const double _tickZone = 24;

// The room under the numbers, inside the well.
const double _inset = 6;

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
