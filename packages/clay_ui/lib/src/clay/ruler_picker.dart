/// A ruler to choose a number on.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/entry_parts.dart';
import 'shared/pointed_well.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A ruler to choose a number on, such as a weight. Drag it or use the arrow
/// keys; it stops at a step. The value is above it in large digits.
///
/// ```dart
/// ClayRulerPicker(value: 68, min: 30, max: 200, onChanged: (kg) {}, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg')
/// ```
class ClayRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] in steps of [step], at [value].
  const ClayRulerPicker({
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

  /// The value.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The distance from one step to the next.
  final double step;

  /// How many steps there are from one number on the ruler to the next.
  final int majorEvery;

  /// Writes the value above the ruler, the numbers on it and the value for a
  /// screen reader, with their unit; null writes the number in the user's
  /// language.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when a drag begins to move it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the ruler has stopped.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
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
    final figures = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final reading = type.headline.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The well holds the ticks and, under the long ones, their labels: it
    // grows with the labels' line, as a field's well grows round its words.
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
          ClaySpacing.small +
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
              // Nibs of clay: a short one each step, a long one at each
              // labelled value.
              Container(
                width: tick.isMajor ? 3 : 2,
                height: tick.isMajor ? 18 : 10,
                decoration: BoxDecoration(
                  color: onChanged == null ? c.textDisabled : c.textSecondary,
                  borderRadius: BorderRadius.circular(1.5),
                ),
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
        ),
        builder: (context, ruler, scale) {
          final states = ruler.states;
          final enabled = !states.contains(WidgetState.disabled);
          final error = states.contains(WidgetState.error);
          final peg = !enabled
              ? c.textDisabled
              : error
              ? c.danger
              : c.accent;
          final well = clayEntryDecoration(theme, states);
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
                      ? c.dangerText
                      : c.text,
                ),
              ),
              const SizedBox(height: ClaySpacing.small),
              Expanded(
                child: AnimatedClaySurface(
                  // Under a pointer the well gives a little, as a field's
                  // does.
                  decoration: enabled && states.contains(WidgetState.hovered)
                      ? clayPointedWell(c, well)
                      : well,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: _inset),
                    child: Stack(
                      children: [
                        // The scale sinks into the clay at the well's ends.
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
                              stops: [0, 0.16, 0.84, 1],
                            ).createShader(bounds),
                            child: scale,
                          ),
                        ),
                        // The peg over the middle: a raised coil of clay
                        // longer than the longest tick.
                        Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 6,
                            height: _tickZone - 2,
                            child: AnimatedClaySurface(
                              decoration: enabled
                                  ? ClaySurfaceDecoration.raised(
                                      c,
                                      color: peg,
                                      radius: 3,
                                    ).copyWith(elevation: 0.6)
                                  : ClaySurfaceDecoration.flat(
                                      c,
                                      color: peg,
                                      radius: 3,
                                    ),
                            ),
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

// The long tick's length and the room under it before its label, where the
// peg ends, so it never stands on the label it picks.
const double _tickZone = 24;

// The room over the ticks and under the labels, inside the well.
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
