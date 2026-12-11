/// Frosted's ruler picker: [FrostedRulerPicker], a scale slid along a field's
/// recessed glass under an accent mark.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/well.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A number set by sliding a scale under a fixed mark: a weight, a length,
/// a long range where each step counts. The scale runs in a field's
/// recessed glass, hairline ticks hanging from its top edge and a figure
/// under each long one, under a mark in the slider's accent; the value
/// stands over the glass in the stat figures.
///
/// Drag the scale, or fling it and let it settle on a step. With the
/// picker focused the arrow keys move a step, Page Up and Page Down
/// [majorEvery] steps, Home and End to the ends; held by the keys, the
/// glass's frost clears, as a field's does, and a little under a resting
/// pointer. A screen reader hears a slider named [semanticLabel] with the
/// value as [format] writes it ("68 kg"). Right to left the values grow to
/// the left. Inside a field in error the glass takes the danger's tint and
/// the mark and the value the over text colour.
///
/// It fills its width; its height follows the text size.
///
/// ```dart
/// FrostedRulerPicker(value: weight, min: 30, max: 200, step: 0.5, semanticLabel: 'Weight', onChanged: setWeight)
/// ```
class FrostedRulerPicker extends StatelessWidget {
  /// A ruler picker at [value].
  const FrostedRulerPicker({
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

  /// Called with each new value; null turns the ruler off.
  final ValueChanged<double>? onChanged;

  /// The scale's lowest value.
  final double min;

  /// The scale's highest value.
  final double max;

  /// The scale's step: a tick each, and what a drag settles on.
  final double step;

  /// How many steps between two numbered ticks.
  final int majorEvery;

  /// The value in words, written over the scale, under its numbered ticks
  /// and read to a screen reader; null writes the figure alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What the value is, for a screen reader.
  final String? semanticLabel;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the value settles.
  final ValueChanged<double>? onChangeEnd;

  /// The ruler's focus node; null: its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    // The ruler stands straight on the page: the page's ink.
    final t = FrostedTheme.pageOf(context);
    final type = t.textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The scale's numbers at both ends, so the line holds their script.
    final sample = '${written(min)} ${written(max)}';
    final small = type.labelMedium.copyWith(
      color: t.colorScheme.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final reading = type.stat.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final live = onChanged != null;
    // The glass holds the ticks and, under the long ones, their figures: it
    // grows with the figures' line, as a field grows round its words.
    final scaleHeight =
        _tickZone + _lineOf(context, small, scaler, sample) + _inset;
    // Off, the ruler is drawn off once, as one thing.
    return FrostedDim(
      off: !live,
      child: SizedBox(
        height:
            _lineOf(context, reading, scaler) +
            FrostedSpacing.s8 +
            2 * _rim +
            scaleHeight,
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
                // A hairline each step from the glass's top edge, a longer
                // one at each figure.
                SizedBox(
                  height: _tickZone,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: tick.isMajor ? 1.5 : 1,
                      height: tick.isMajor ? 14 : 7,
                      child: ColoredBox(
                        color: tick.isMajor
                            ? t.colorScheme.textSecondary
                            : t.colorScheme.textTertiary,
                      ),
                    ),
                  ),
                ),
                if (tick.isMajor)
                  Flexible(
                    child: Text(
                      tick.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: small,
                    ),
                  ),
              ],
            ),
          ),
          builder: (context, ruler, scale) {
            final states = ruler.states;
            final error = states.contains(WidgetState.error);
            final radius = t.corner(RawCorner.medium, FrostedCorners.r12);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ruler.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: reading.copyWith(
                    color: error
                        ? t.colorScheme.over
                        : t.colorScheme.textPrimary,
                  ),
                ),
                const SizedBox(height: FrostedSpacing.s8),
                Expanded(
                  // A field's recessed glass: its frost clears while the
                  // keys hold it; wrong, it takes the danger's tint.
                  child: FrostedWell(
                    radius: radius,
                    focused: states.contains(WidgetState.focused),
                    error: error,
                    padding: const EdgeInsets.all(_rim),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        math.max(0, radius - _rim),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(child: scale),
                          // The mark: a bar of the slider's accent, as long
                          // as the long ticks.
                          Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: 3,
                              height: _tickZone - 2,
                              child: FrostedGlass(
                                material: FrostedMaterial.paint,
                                radius: const BorderRadius.vertical(
                                  bottom: Radius.circular(1.5),
                                ),
                                color: error
                                    ? t.colorScheme.over
                                    : t.colorScheme.accentText,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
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

// The room between two steps along the scale.
const double _spacing = 10;

// The long tick's length and the room under it before its figure.
const double _tickZone = 20;

// The room under the figures, inside the glass.
const double _inset = 4;

// The glass's rim, inside which the scale runs.
const double _rim = 1;

// A style's line at the reader's text size, under the page's line height
// rules, for [sample] (the scale's own words, whose script may stand taller
// than Latin figures).
double _lineOf(
  BuildContext context,
  TextStyle style,
  TextScaler scaler, [
  String sample = '0',
]) {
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
  final line = painter.height;
  painter.dispose();
  return line;
}
