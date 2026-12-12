/// Cyberdeck's ruler picker: [CyberdeckRulerPicker], a value set by sliding
/// a scale under a fixed needle, its readout over it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawRulerDetails, RawRulerTickDetails;

/// A value set by sliding a scale under a fixed needle, such as a weight or
/// a frequency: a cut well holds the scale, its vernier ticks and mono
/// figures, under a needle in the fill ink capped with the slider's
/// diamond, and the readout over it.
///
/// A drag slides the scale and a fling carries it on, settling on a step.
/// The arrow keys move it a [step] (mirrored right to left), Page Up and
/// Page Down by [majorEvery] steps, Home and End to the ends; a screen
/// reader hears a slider with [semanticLabel] and the value in [format]'s
/// words. The keyboard's focus sets the pips at the well's corners and
/// brightens its edge; inside a field in error the edge, the needle and
/// the readout take the danger ink.
///
/// It fills the width it is given and is as tall as its readout, the scale
/// and the scale's figures at the reader's text size.
///
/// ```dart
/// CyberdeckRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', format: (v, l) => '${l.formatDecimal(v)} kg', onChanged: (v) => setState(() => kg = v))
/// ```
class CyberdeckRulerPicker extends StatelessWidget {
  /// A ruler picker at [value].
  const CyberdeckRulerPicker({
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

  /// How many steps between two figured ticks.
  final int majorEvery;

  /// The value in words, shown over the scale, under its figured ticks and
  /// read to a screen reader; null writes the figure alone.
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The scale's figures at both ends, so the line holds their script.
    final sample = '${written(min)} ${written(max)}';
    // The numbers the scale starts with and its last, the widest among them.
    final ends = {
      for (var i = 0; i < 4; i++)
        written(math.min(max, min + i * majorEvery * step)),
      written(max),
    };
    const figures = [FontFeature.tabularFigures()];
    final small = type.mono.copyWith(fontSize: 12, fontFeatures: figures);
    final reading = type.headline.copyWith(fontFeatures: figures);
    final live = onChanged != null;
    final (:border, :defaultCut) = cyberdeckCut(theme, RawCorner.medium);
    final inset = border.dimensions.vertical;
    // The well holds the ticks and, under the long ones, their figures: it
    // grows with the figures' line, as a field grows round its words.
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
          CyberdeckSpacing.small +
          scaleHeight +
          inset +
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
              // Vernier ticks from the well's top edge: a short one each
              // step, a long one at each figured value.
              Container(
                width: tick.isMajor ? 1.5 : 1,
                height: tick.isMajor ? 14 : 7,
                color: !live
                    ? c.rule
                    : tick.isMajor
                    ? c.textMuted
                    : c.edge,
              ),
              if (numbered(tick) && whole(tick)) ...[
                const SizedBox(height: _tickZone - 14),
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
                        color: live ? c.textMuted : c.textFaint,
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
          final focused = states.contains(WidgetState.focused);
          final ink = !enabled
              ? c.textFaint
              : error
              ? c.danger
              : c.fill;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ruler.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: reading.copyWith(
                  color: !enabled
                      ? c.textFaint
                      : error
                      ? c.danger
                      : c.text,
                ),
              ),
              const SizedBox(height: CyberdeckSpacing.small),
              Expanded(
                child: CyberdeckPips(
                  shown: focused,
                  // The pips keep the focus colour in error, so focus reads
                  // against the danger edge.
                  color: c.focus,
                  border: border,
                  spec: CyberdeckPipSpec.cut(defaultCut),
                  child: CyberdeckSurface(
                    border: border,
                    fill: enabled ? c.well : c.disabled,
                    edge: !enabled
                        ? c.rule
                        : error
                        ? c.danger
                        : focused
                        ? c.line
                        : c.edge,
                    width: theme.stroke * (focused || error ? 1.5 : 1),
                    foreground: enabled ? c.text : c.textFaint,
                    builder: (context, _) => Padding(
                      padding: border.dimensions.add(
                        const EdgeInsets.symmetric(vertical: _inset),
                      ),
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
                            // The needle: a line of the fill ink past the
                            // longest tick, capped with the slider's
                            // diamond.
                            Positioned.fill(
                              child: CustomPaint(painter: _NeedlePainter(ink)),
                            ),
                          ],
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The needle over the middle of the scale, down to the figures, a diamond at
// its head.
class _NeedlePainter extends CustomPainter {
  const _NeedlePainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final paint = Paint()..color = ink;
    canvas.drawRect(Rect.fromLTWH(x - 1, 0, 2, _tickZone - 2), paint);
    paintCyberdeckDiamond(canvas, Offset(x, 0), 5, paint);
  }

  @override
  bool shouldRepaint(_NeedlePainter old) => old.ink != ink;
}

// The room between two steps along the scale.
const double _spacing = 10;

// The least room between two numbers.
const double _gap = 8;

// The long tick's length and the room under it before its figure, where the
// needle ends, so it never stands on the figure it picks.
const double _tickZone = 22;

// The room over the ticks and under the figures, inside the well.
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
