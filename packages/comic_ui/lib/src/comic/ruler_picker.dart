/// Comic's ruler picker: [ComicRulerPicker], a value set by sliding a scale
/// under a fixed pointer, its figure lettered over it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/style_guard.dart';
import 'press.dart';
import 'styled.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A value set by sliding a scale under a fixed pointer, such as a weight or
/// a height: an inked panel holds the scale, its ticks and numbers in ink,
/// under the slider's inked pointer, and the value is lettered over it.
///
/// A drag slides the scale and a fling carries it on, settling on a step.
/// The arrow keys move it a [step] (mirrored right to left), Page Up and
/// Page Down by [majorEvery] steps, Home and End to the ends; a screen
/// reader hears a slider with [semanticLabel] and the value in [format]'s
/// words. Under the keyboard the panel pops off a print of itself, as every
/// part does; inside a field in error its rim, the pointer and the value
/// take the danger tone.
///
/// It fills the width it is given and is as tall as its value, the scale
/// and the scale's numbers at the reader's text size.
///
/// ```dart
/// ComicRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatDecimal(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
class ComicRulerPicker extends StatelessWidget {
  /// A ruler picker at [value].
  const ComicRulerPicker({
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

  /// The value in words, lettered over the scale, under its numbered ticks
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
    final t = ComicTheme.of(context), c = t.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The scale's numbers at both ends, so the line holds their script.
    final sample = '${written(min)} ${written(max)}';
    final small = t.type.body.tabular;
    // The value in the display lettering, as the stat's and the gauge's.
    final reading = comicDisplayFor(written(value), t.type.section).tabular;
    final live = onChanged != null;
    final look = comicStyleOf([t.components.textFieldStyle], const {});
    final shape = comicPartShape(t, look, RawCorner.small);
    final rim = comicBorderSide(t, look, c.nightLine);
    final inset = shape.copyWith(side: rim).dimensions.vertical;
    // The panel holds the ticks and, under the long ones, their numbers: it
    // grows with the numbers' line, as a field grows round its words.
    final scaleHeight = _tickZone + _lineOf(context, small, scaler, sample);
    return SizedBox(
      height:
          _lineOf(context, reading, scaler) +
          ComicSpace.close +
          scaleHeight +
          inset +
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
          final ink = live ? c.nightLine : c.textSecondary;
          return SizedBox(
            height: scaleHeight,
            child: Column(
              children: [
                // Ticks from the panel's rim: a short one each step, a long
                // one at each numbered value.
                Container(
                  width: tick.isMajor ? 2.5 : 1.5,
                  height: tick.isMajor ? 18 : 9,
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(1),
                    ),
                  ),
                ),
                if (tick.isMajor) ...[
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      tick.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: small.copyWith(
                        color: live ? c.text : c.textSecondary,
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
          final focused = states.contains(WidgetState.focused);
          final framed = comicStyleOf([t.components.textFieldStyle], states);
          final edge = comicBorderSide(
            t,
            framed,
            error ? c.tones.danger : c.nightLine,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: comicDisplayFor(ruler.label, reading).copyWith(
                  color: !enabled
                      ? c.textSecondary
                      : error
                      ? c.tones.danger
                      : c.text,
                ),
              ),
              const SizedBox(height: ComicSpace.close),
              Expanded(
                child: ComicScreened(
                  on: !enabled,
                  child: ComicHighlight(
                    states: {
                      if (focused)
                        WidgetState.focused
                      else if (states.contains(WidgetState.hovered))
                        WidgetState.hovered,
                    },
                    shape: shape,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color:
                            framed.backgroundColor ??
                            (c.dark ? c.card : c.control),
                        shape: shape.copyWith(side: edge),
                      ),
                      child: Padding(
                        padding: shape
                            .copyWith(side: edge)
                            .dimensions
                            .add(const EdgeInsets.only(bottom: _inset)),
                        child: ClipRect(
                          child: Stack(
                            children: [
                              // The scale runs to the panel's rim: ink doesn't fade.
                              Positioned.fill(child: scale),
                              // The pointer: the slider's fill in its ink,
                              // from the rim past the longest tick.
                              Align(
                                alignment: Alignment.topCenter,
                                child: Container(
                                  width: 9,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: !enabled
                                        ? c.textSecondary
                                        : error
                                        ? c.tones.danger
                                        : c.primaryText,
                                    border: Border.all(
                                      color: c.nightLine,
                                      width: 2,
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(4.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
const double _spacing = 12;

// The long tick's length and the room under it before its number.
const double _tickZone = 20;

// The room under the numbers, inside the panel.
const double _inset = 6;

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
