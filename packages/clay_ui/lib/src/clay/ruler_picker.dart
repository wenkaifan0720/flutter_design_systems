/// Clay's ruler picker: [ClayRulerPicker], a scale slid along a well under
/// a coral peg.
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

/// A number set by sliding a scale along a well pressed into the clay, under
/// a peg of coral clay standing in its middle: a weight, a length, a long
/// range where each step counts. The value stands over the well in large
/// figures of one width.
///
/// Drag the scale, or fling it and let it settle on a step. With the picker
/// focused the arrow keys move a step, Page Up and Page Down [majorEvery]
/// steps, Home and End to the ends, and the well takes a field's focus glow.
/// A screen reader hears a slider named [semanticLabel] with the value as
/// [format] writes it ("68 kg"). Right to left the values grow to the left.
/// Inside a field in error the well takes the danger tint and the value the
/// danger colour.
///
/// It spans the width it is given; its height follows the text size.
///
/// ```dart
/// ClayRulerPicker(value: 68, min: 30, max: 200, onChanged: (kg) {}, semanticLabel: 'Weight', format: (v, l) => '${l.formatDecimal(v)} kg')
/// ```
class ClayRulerPicker extends StatelessWidget {
  /// A ruler picker at [value], between [min] and [max].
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

  /// The value under the peg.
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

  /// Writes a value for the labels, the figures over the well and a screen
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
    final theme = ClayTheme.of(context);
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
                            shaderCallback: (bounds) => const LinearGradient(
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
