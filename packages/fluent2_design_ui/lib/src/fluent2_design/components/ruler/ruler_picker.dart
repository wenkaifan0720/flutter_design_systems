/// Fluent's ruler picker: [Fluent2RulerPicker], a scale slid along an
/// input's frame under a fixed mark.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/key_focus.dart';
import '../../theme.dart';
import '../input/field_core.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A number set by sliding a scale along a field under a fixed mark: a
/// weight, a length, a long range where each step counts. Fluent has no
/// ruler; this one is drawn from its slider and its input: the scale stands
/// in an outline input's frame (its accessible bottom stroke), the ticks in
/// the neutral strokes, a figure under each long one in Caption 1, the mark
/// the brand's selection pill, and the value over the frame in Title 3
/// figures of one width.
///
/// Drag the scale, or fling it and let it settle on a step. Focused by the
/// keyboard, the frame takes Fluent's focus ring; the arrow keys move a step,
/// Page Up and Page Down [majorEvery] steps, Home and End to the ends. A
/// screen reader hears a slider named [semanticLabel] with the value as
/// [format] writes it ("68 kg"). Right to left the values grow to the left.
/// Inside a field in error the frame takes the danger stroke, and the mark
/// and the value the danger red.
///
/// It fills its width; its height follows the text size.
class Fluent2RulerPicker extends StatelessWidget {
  /// A ruler picker at [value].
  const Fluent2RulerPicker({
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
    final t = context.fluent2Theme;
    final c = t.colors;
    final danger = t.sharedColors.paletteRedForeground1;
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
    final small = t.caption1.figuresIn(t);
    final reading = t.title3.figuresIn(t);
    final live = onChanged != null;
    final strokes = Fluent2FieldFrame.strokesOf(Fluent2InputAppearance.outline);
    // The frame holds the ticks and, under the long ones, their figures: it
    // grows with the figures' line, as an input grows round its words.
    final scaleHeight =
        _tickZone + _lineOf(context, small, scaler, sample).height + _inset;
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
          t.spacing.s +
          strokes.vertical +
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
              // A hairline each step from the frame's top, a longer one in
              // the accessible stroke at each figure.
              SizedBox(
                height: _tickZone,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 1,
                    height: tick.isMajor ? 16 : 8,
                    child: ColoredBox(
                      color: !live
                          ? c.neutralForegroundDisabled
                          : tick.isMajor
                          ? c.neutralStrokeAccessible
                          : c.neutralStroke1,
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
                      style: small.c(
                        live ? t.textSecondary : c.neutralForegroundDisabled,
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
          final ink = !enabled
              ? c.neutralForegroundDisabled
              : error
              ? danger
              : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: reading.c(ink ?? t.textPrimary),
              ),
              SizedBox(height: t.spacing.s),
              Expanded(
                child: Fluent2KeyRing(
                  focused: states.contains(WidgetState.focused),
                  radius: t.radiusMedium,
                  child: Fluent2FieldFrame(
                    appearance: Fluent2InputAppearance.outline,
                    focused: false,
                    enabled: enabled,
                    invalid: error,
                    pressed: states.contains(WidgetState.pressed),
                    minHeight: 0,
                    touchTarget: false,
                    cursor: MouseCursor.defer,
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
                          // The mark: the brand's selection pill, as long as
                          // the long ticks.
                          Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 3,
                              height: _tickZone - 2,
                              decoration: BoxDecoration(
                                color: ink ?? c.compoundBrandBackground,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(1.5),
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
const double _spacing = 8;

// The least room between two numbers.
const double _gap = 8;

// The long tick's length and the room under it before its figure.
const double _tickZone = 20;

// The room under the figures, inside the frame.
const double _inset = 4;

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
