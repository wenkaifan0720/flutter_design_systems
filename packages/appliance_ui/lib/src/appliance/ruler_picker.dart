/// [ApplianceRulerPicker], to set a value on a scale that slides.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'shared/control_light.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A scale that slides below a fixed line, as for a weight, with the value
/// above it, written by [format].
///
/// A drag moves it, and it stops at a [step]. The arrow keys move it by [step],
/// Page Up and Page Down by [majorEvery] steps, Home and End to the ends. A
/// screen reader reads it as a slider. It fills the available width.
///
/// ```dart
/// ApplianceRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
///
/// {@category Inputs}
class ApplianceRulerPicker extends StatelessWidget {
  /// A scale with [value].
  const ApplianceRulerPicker({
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

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The distance between two lines of the scale, at which a drag stops.
  final double step;

  /// The number of steps from one line with a number to the next.
  final int majorEvery;

  /// Writes the value above the scale, the numbers on it and the value for a
  /// screen reader; null writes only the number.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when the user begins to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user has changed the value.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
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
    const figures = [FontFeature.tabularFigures()];
    final small = type.legend.copyWith(fontFeatures: figures);
    final reading = type.title.copyWith(fontFeatures: figures);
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
          ApplianceSpacing.small +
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
        tickBuilder: (context, tick) => SizedBox(
          height: scaleHeight,
          child: Column(
            children: [
              // Hairlines from the well's top: a short one each step, a
              // long one at each numbered value.
              Container(
                width: 1,
                height: tick.isMajor ? 16 : 8,
                color: !live
                    ? c.textDisabled
                    : tick.isMajor
                    ? c.text
                    : c.textMuted,
              ),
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
                      style: small.copyWith(
                        color: live ? c.textMuted : c.textDisabled,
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
          final layered = RawStyleOf([theme.textFieldStyle], states);
          final face = layered.on(
            ApplianceSurfaceDecoration.well(
              c,
              radius: theme.radiusWell,
            ).copyWith(
              lift: enabled ? -1 : -0.5,
              focus: c.signal.withValues(alpha: applianceControlLight(states)),
            ),
            colors: c,
          );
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
                      ? c.danger
                      : c.text,
                ),
              ),
              const SizedBox(height: ApplianceSpacing.small),
              Expanded(
                child: AnimatedApplianceSurface(
                  decoration: face,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: _inset),
                    child: Stack(
                      children: [
                        // The scale fades out towards the well's ends.
                        Positioned.fill(
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => const RawLinearGradient(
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
                        // The needle: a 2 px line in the signal colour, longer
                        // than the longest tick, as a tuner's pointer.
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 2,
                            height: _tickZone - 2,
                            color: !enabled
                                ? c.textDisabled
                                : error
                                ? c.danger
                                : c.signal,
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

// The long tick's length and the room under it before its number, where the
// needle ends, so it never stands on the number it picks.
const double _tickZone = 24;

// The room over the ticks and under the numbers, inside the well.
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
