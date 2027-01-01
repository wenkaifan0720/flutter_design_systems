/// [BrutalRulerPicker], a value set on a ruler.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A value that the user sets by moving a ruler below a fixed mark, such as a
/// weight. The value is shown above it.
///
/// A fling goes on and stops at a step. The arrow keys change the value by
/// [step], Page Up and Page Down by [majorEvery] steps, and Home and End go to
/// the ends. A screen reader reads the value as [format] writes it.
///
/// The ruler fills its width and grows with the user's text size.
///
/// ```dart
/// BrutalRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
///
/// {@category Inputs}
class BrutalRulerPicker extends StatelessWidget {
  /// A ruler that shows [value].
  const BrutalRulerPicker({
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

  /// Called with each new value; null disables the ruler.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The value of a tick, and the step of dragging and the arrow keys.
  final double step;

  /// How many steps there are from one number to the next.
  final int majorEvery;

  /// Writes the value above the ruler, the numbers on it, and the value for a
  /// screen reader; null writes the number alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when the user starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user has finished changing the value.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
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
    final small = type.caption.copyWith(fontFeatures: figures);
    final reading = type.headline.copyWith(fontFeatures: figures);
    final live = onChanged != null;
    final rule = theme.borderWidth;
    // The field holds the ticks and, under the long ones, their numbers: it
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
          BrutalSpacing.small +
          scaleHeight +
          2 * rule +
          _inset,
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
          final ink = live ? c.foreground : c.disabled;
          return SizedBox(
            height: scaleHeight,
            child: Column(
              children: [
                // Ticks from the field's top rule: a short one each step, a
                // long one at each numbered value.
                Container(
                  width: tick.isMajor ? 3 : 2,
                  height: tick.isMajor ? 18 : 9,
                  color: ink,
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
                        style: small.copyWith(color: ink),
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
          final layered = RawStyleOf([theme.textFieldStyle], states);
          final border =
              layered.ruleColor(c) ??
              (!enabled
                  ? c.disabled
                  : error
                  ? c.danger
                  : c.foreground);
          final fill = layered.backgroundColor ?? c.surface;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: reading.copyWith(
                  color: !enabled
                      ? c.disabled
                      : error
                      ? c.danger
                      : c.foreground,
                ),
              ),
              const SizedBox(height: BrutalSpacing.small),
              Expanded(
                child: BrutalRuledSurface(
                  states: states,
                  motion: theme.motion.color,
                  decoration: layered.form(
                    BrutalSurfaceDecoration(
                      fill: fill,
                      border: border,
                      foreground: c.foreground,
                      focus: states.contains(WidgetState.focused)
                          ? (error ? c.danger : theme.focusColorOn(fill))
                          : border.withValues(alpha: 0),
                    ),
                  ),
                  child: Padding(
                    // The surface stands inside its own rule.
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
                              stops: [0, 0.14, 0.86, 1],
                            ).createShader(bounds),
                            child: scale,
                          ),
                        ),
                        // The mark: a block in the signal colour on the
                        // text colour's rule, from the field's top rule
                        // past the longest tick.
                        Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 10,
                            height: _tickZone - 2,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: !enabled
                                    ? c.disabled
                                    : error
                                    ? c.danger
                                    : c.signal,
                                border: Border.all(
                                  color: enabled ? c.foreground : c.disabled,
                                  width: rule,
                                ),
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

// The long tick's length and the room under it before its number, where the
// mark ends, so it never stands on the number it picks.
const double _tickZone = 24;

// The room under the numbers, inside the field.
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
