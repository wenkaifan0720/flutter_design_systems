import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import 'common.dart';

/// A slider: a knurled chrome knob in a dark slot cut in the enamel, over a
/// printed scale. The knob sinks a little under a press and rides with the
/// drag; keyboard focus lights the lamp round it.
///
/// ```dart
/// StreamlineSlider(
///   value: fare,
///   max: 400,
///   onChanged: (v) => setState(() => fare = v),
///   semanticLabel: 'Highest fare',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineSlider extends StatelessWidget {
  /// A slider of [value] between [min] and [max].
  const StreamlineSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value.
  final double value;

  /// Called as it changes; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Steps it snaps to, or null for none. The scale prints a tick at each
  /// step, up to 20 steps; ten otherwise.
  final int? divisions;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader hears of the value.
  final String Function(double value)? semanticFormatterCallback;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  static const double _knob = 13.5;
  static const double _height = 36;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: RawSlider(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbSize: const Size(2 * _knob + 3, _height),
      trackBuilder: (context, details) => _Track(details),
    ),
  );
}

class _Track extends StatelessWidget {
  const _Track(this.details);

  final RawSliderDetails details;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineSlider);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final at = rtl ? 1 - details.fraction : details.fraction;
    final steps = details.divisions;
    final ticks = steps != null && steps <= 20 ? steps : 10;
    final inset = details.inset;
    return MetalPart(
      states: details.states,
      paint: (c, s, v) {
        final track = stadium(
          Rect.fromLTWH(4, s.height / 2 - 6, s.width - 8, 12),
        );
        final knob = lerpDouble(inset, s.width - inset, at)!;
        // Lit from the start up to the knob: the value reads in the slot.
        m.slot(
          c,
          track,
          seated,
          lit: v.enabled ? 1 : 0.4,
          litTo: knob,
          fromEnd: rtl,
        );
        final tick = Paint()
          ..color = withA(m.colors.inkSoft, 0.7)
          ..strokeWidth = 1;
        for (var i = 0; i <= ticks; i++) {
          final x = lerpDouble(inset, s.width - inset, i / ticks)!;
          final major = ticks % 2 == 0 && i % (ticks ~/ 2) == 0;
          c.drawLine(
            Offset(x, s.height - 3),
            Offset(x, s.height - (major ? 0 : 1.5)),
            tick,
          );
        }
        m.knurled(c, Offset(knob, s.height / 2 - 1), StreamlineSlider._knob, v);
      },
    );
  }
}
