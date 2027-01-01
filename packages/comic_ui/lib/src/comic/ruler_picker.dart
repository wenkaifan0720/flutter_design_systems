/// The ruler for choosing a number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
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

/// A ruler to drag, for choosing a number such as a weight. It is as wide as it
/// is allowed to be.
///
/// The arrow keys move it by [step], Page Up and Page Down by [majorEvery]
/// steps.
///
/// ```dart
/// ComicRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatFigure(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
class ComicRulerPicker extends StatelessWidget {
  /// A ruler at [value].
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

  /// Writes a value, such as "62.5 kg", also for a screen reader; the number
  /// when null.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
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
    final small = t.type.body.tabular;
    // The value in the display lettering, as the stat's and the gauge's.
    final reading = comicDisplayFor(
      written(value),
      t.type.section,
      locale: Localizations.maybeLocaleOf(context),
    ).tabular;
    final live = onChanged != null;
    final look = comicStyleOf([t.components.textFieldStyle], const {});
    final shape = comicPartShape(t, look, RawCorner.small);
    final frame = shape
        .copyWith(side: comicBorderSide(t, look, c.darkModeLine))
        .dimensions
        .resolve(Directionality.of(context));
    // The ticks hang in an inked strip; their numbers are lettered under
    // it on the page, as a printed ruler's are, so no word meets the
    // strip's rim as the scale slides.
    final labelTop = _strip + frame.bottom + ComicSpace.tight;
    final scaleHeight =
        labelTop + _lineOf(context, small, scaler, sample).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((n) => _lineOf(context, small, scaler, n).width)
        .reduce(math.max);
    final every = ((widest + _gap) / (_spacing * majorEvery)).ceil();
    bool numbered(RawRulerTickDetails tick) =>
        tick.isMajor &&
        ((tick.value - min) / (step * majorEvery)).round() % every == 0;
    // Half the scale's length, as laid out: a number its ends would cut is
    // left out.
    var room = double.infinity;
    bool whole(RawRulerTickDetails tick) =>
        tick.distance.abs() +
            (_lineOf(context, small, scaler, tick.label).width + _gap) / 2 <=
        room;
    return SizedBox(
      height:
          _lineOf(context, reading, scaler, sample).height +
          ComicSpace.close +
          frame.top +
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
              // Ticks from the strip's rim: a short one each step, a long
              // one at each numbered value.
              SizedBox(
                height: labelTop,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: tick.isMajor ? 2.5 : 1.5,
                    height: tick.isMajor ? 18 : 9,
                    decoration: BoxDecoration(
                      color: live ? c.darkModeLine : c.textSecondary,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(1),
                      ),
                    ),
                  ),
                ),
              ),
              if (numbered(tick) && whole(tick))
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
                        color: live ? c.text : c.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        builder: (context, ruler, scale) {
          final states = ruler.states;
          final enabled = !states.contains(WidgetState.disabled);
          final error = states.contains(WidgetState.error);
          final focused = states.contains(WidgetState.focused);
          final framed = comicStyleOf([t.components.textFieldStyle], states);
          final edge = comicBorderSide(
            t,
            framed,
            error ? c.tones.danger : c.darkModeLine,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style:
                    comicDisplayFor(
                      ruler.label,
                      reading,
                      locale: Localizations.maybeLocaleOf(context),
                    ).copyWith(
                      color: !enabled
                          ? c.textSecondary
                          : error
                          ? c.tones.danger
                          : c.text,
                    ),
              ),
              const SizedBox(height: ComicSpace.close),
              Expanded(
                child: Stack(
                  children: [
                    // The strip, inked as a field's slot; it pops under the
                    // keyboard as every part does.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: frame.vertical + _strip,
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
                          ),
                        ),
                      ),
                    ),
                    // The scale slides inside the strip's rim; ink doesn't
                    // fade.
                    Positioned.fill(
                      left: frame.left,
                      right: frame.right,
                      top: frame.top,
                      child: ClipRect(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: LayoutBuilder(
                                builder: (context, box) {
                                  room = box.maxWidth / 2;
                                  return scale;
                                },
                              ),
                            ),
                            // The pointer: the slider's fill in its ink,
                            // the strip's depth.
                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 9,
                                height: _strip,
                                decoration: BoxDecoration(
                                  color: !enabled
                                      ? c.textSecondary
                                      : error
                                      ? c.tones.danger
                                      : c.primaryText,
                                  border: Border.all(
                                    color: c.darkModeLine,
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
                  ],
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

// The least room between two numbers.
const double _gap = 8;

// The strip's depth inside its rim: the long tick and a little room.
const double _strip = 24;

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
