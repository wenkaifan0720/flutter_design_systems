/// What [RawSlider] and [RawRangeSlider] share (and [RawProgress] and
/// [RawMeter] the fraction): the value a point on the track stands for, a
/// value snapped to its divisions, and the cursor over the track and a
/// thumb.
library;

import 'package:flutter/widgets.dart';

import '../progress.dart' show RawMeter, RawProgress;
import '../range_slider.dart' show RawRangeSlider;
import '../slider.dart' show RawSlider;

/// [value] held between [min] and [max] and, with [divisions], snapped to
/// the nearest of them.
double rawSliderSnap(double value, double min, double max, int? divisions) {
  final c = value.clamp(min, max);
  final range = max - min;
  if (divisions == null || divisions <= 0 || range == 0) return c;
  final unit = range / divisions;
  return min + ((c - min) / unit).round() * unit;
}

/// Where [value] stands between [min] and [max], 0 to 1 (0 when the range
/// is empty).
double rawSliderFraction(double value, double min, double max) {
  final range = max - min;
  return range == 0 ? 0 : ((value - min) / range).clamp(0.0, 1.0);
}

/// The share of the track, 0 to 1 from its start, that a point [at] along a
/// track [length] long stands for, where a thumb [extent] long travels
/// from half its length in from one end to half in from the other.
/// [reversed]: the track starts at its far end (the right in right to left,
/// the bottom of a vertical track that grows up).
double rawSliderFractionAt(
  double at,
  double length,
  double extent, {
  bool reversed = false,
}) {
  final run = length - extent;
  var f = run <= 0 ? 0.0 : (at - extent / 2) / run;
  f = f.clamp(0.0, 1.0);
  return reversed ? 1 - f : f;
}

/// The cursor over a slider's track (or its [thumb]): [given] resolved at
/// the slider's state (disabled, dragged); else the basic arrow while it is
/// off, grabbing while it is dragged (a quick hand is past the thumb before
/// a frame brings it), a grab over a thumb and a click over the track.
MouseCursor rawSliderCursor({
  required MouseCursor? given,
  required bool enabled,
  required bool dragging,
  required bool thumb,
}) {
  if (given != null) {
    return WidgetStateProperty.resolveAs<MouseCursor>(given, {
      if (!enabled) WidgetState.disabled,
      if (enabled && dragging) WidgetState.dragged,
    });
  }
  if (!enabled) return SystemMouseCursors.basic;
  if (dragging) return SystemMouseCursors.grabbing;
  return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
}
