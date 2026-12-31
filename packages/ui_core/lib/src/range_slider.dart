/// A slider for a range, with two thumbs on one track.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'drag_escape.dart';
import 'internal/drags.dart' show controlDragDevices;
import 'internal/slider_track.dart';
import 'localizations.dart';
import 'value_handle.dart';

/// The two ends of a range.
///
/// {@category Forms & fields}
@immutable
class RawRangeValues {
  /// The range from [start] to [end].
  const RawRangeValues(this.start, this.end)
    : assert(start <= end, 'start $start is at most end $end');

  /// The smaller value.
  final double start;

  /// The larger value.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is RawRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'RawRangeValues($start, $end)';
}

/// What [RawRangeSlider.trackBuilder] gets to draw the track.
///
/// {@category Forms & fields}
@immutable
class RawRangeSliderTrackDetails {
  /// Made by the slider.
  const RawRangeSliderTrackDetails({
    required this.start,
    required this.end,
    required this.enabled,
  });

  /// Where the thumb of the smaller value is on the track, from 0 to 1.
  final double start;

  /// Where the thumb of the larger value is on the track, from 0 to 1.
  final double end;

  /// Whether it can be used.
  final bool enabled;
}

/// A slider for a range of [values] between [min] and [max], with two thumbs that can't pass each other.
///
/// A press or a drag on the track moves the nearer thumb. Give the slider a limited width.
///
/// ```dart
/// RawRangeSlider(
///   values: const RawRangeValues(20, 80),
///   max: 100,
///   onChanged: (values) {},
///   trackBuilder: (context, track) => const SizedBox(height: 4),
///   thumbBuilder: (context, index, states) =>
///       const SizedBox(width: 20, height: 20),
/// )
/// ```
///
/// {@category Forms & fields}
class RawRangeSlider extends StatefulWidget {
  /// A range slider at [values].
  const RawRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    required this.trackBuilder,
    required this.thumbBuilder,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.step,
    this.pageStep,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticFormatterCallback,
    this.startLabel,
    this.endLabel,
    this.thumbSize = const Size(40, 40),
    this.mouseCursor,
  }) : assert(min <= max, 'min is at most max'),
       assert(divisions == null || divisions > 0),
       assert(minGap >= 0),
       assert(step == null || step > 0),
       assert(pageStep == null || pageStep > 0);

  /// The range.
  final RawRangeValues values;

  /// Called with the new range.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawRangeValues>? onChanged;

  /// The mouse cursor over the track and the thumbs; a [WidgetStateMouseCursor] can differ by state. Null uses a
  /// grabbing hand over a thumb and the click cursor over the track.
  final MouseCursor? mouseCursor;

  /// Builds the track, behind the thumbs. It starts and ends half a thumb inside the ends of the slider.
  final Widget Function(BuildContext context, RawRangeSliderTrackDetails track)
  trackBuilder;

  /// Builds a thumb. `index` is 0 for the smaller value and 1 for the larger.
  final Widget Function(
    BuildContext context,
    int index,
    Set<WidgetState> states,
  )
  thumbBuilder;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps between [min] and [max]; null allows every value.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// How much an arrow key changes a value; null is one of the [divisions], or a hundredth of the range.
  final double? step;

  /// How much Page Up and Page Down change a value; null is a tenth of the range, but at least a [step].
  final double? pageStep;

  /// Called with the range when a drag starts, not for a press or a key.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called with the new range when a drag ends, not for a press or a key.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// How a screen reader says a value; null says the percentage of the range.
  final String Function(double value)? semanticFormatterCallback;

  /// The name of the thumb for the smaller value, for a screen reader; null uses
  /// [RawWidgetsLocalizations.rangeSliderStartLabel].
  final String? startLabel;

  /// The name of the thumb for the larger value, for a screen reader; null uses
  /// [RawWidgetsLocalizations.rangeSliderEndLabel].
  final String? endLabel;

  /// The size of a thumb's tap target. What [thumbBuilder] builds is centred in it.
  final Size thumbSize;

  @override
  State<RawRangeSlider> createState() => _RawRangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawRangeSliderTrackDetails track,
          )
        >.has('trackBuilder', trackBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            int index,
            Set<WidgetState> states,
          )
        >.has('thumbBuilder', thumbBuilder),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'semanticFormatterCallback',
          semanticFormatterCallback,
        ),
      )
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Size>(
          'thumbSize',
          thumbSize,
          defaultValue: const Size(40, 40),
        ),
      );
  }
}

class _RawRangeSliderState extends State<RawRangeSlider> {
  // Each thumb's node: a press on the track focuses the thumb it moves, so
  // the arrows after it move that thumb.
  final _thumbNodes = [
    FocusNode(debugLabel: 'RawRangeSlider start'),
    FocusNode(debugLabel: 'RawRangeSlider end'),
  ];

  @override
  void dispose() {
    for (final node in _thumbNodes) {
      node.dispose();
    }
    super.dispose();
  }

  int? _dragging;

  // The thumb painted on top where the two meet: the one moved last.
  int _onTop = 1;

  @override
  void didUpdateWidget(RawRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Turned off mid-drag, the slider drops its drag recognizer, which then
    // tells it nothing more: the drag ends here.
    if (widget.onChanged == null) _dragging = null;
  }

  // The drag ends, lifted or cancelled. Turned off, there is none to end:
  // the drag recognizer, dropped as the tree builds, cancels even a press
  // that never moved.
  void _endDrag() {
    final last = _last ?? widget.values;
    _last = null;
    if (widget.onChanged == null) return;
    setState(() => _dragging = null);
    widget.onChangeEnd?.call(last);
  }

  // The last values of the drag, which can end before the app has shown them.
  RawRangeValues? _last;

  // Escape: back to the values before the press.
  void _undo(RawRangeValues before) {
    if (_dragging != null) widget.onChanged?.call(_last = before);
  }

  void _moving(int index) {
    if (_onTop != index) setState(() => _onTop = index);
  }

  double get _range => widget.max - widget.min;

  double _fraction(double v) => rawSliderFraction(v, widget.min, widget.max);

  double _snap(double v) =>
      rawSliderSnap(v, widget.min, widget.max, widget.divisions);

  double _clampThumb(int index, double snapped) {
    final r = widget.values;
    if (index == 0) {
      final hi = (r.end - widget.minGap).clamp(widget.min, widget.max);
      return snapped.clamp(widget.min, hi);
    }
    final lo = (r.start + widget.minGap).clamp(widget.min, widget.max);
    return snapped.clamp(lo, widget.max);
  }

  void _set(int index, double value) {
    final r = widget.values;
    final next = index == 0
        ? RawRangeValues(value, r.end)
        : RawRangeValues(r.start, value);
    if (_dragging != null) _last = next;
    if (next != r) widget.onChanged?.call(next);
  }

  void _setFromTrack(int index, double value) =>
      _set(index, _clampThumb(index, _snap(value)));

  // The value under a pointer at [dx] on a track [width] wide.
  double _valueAt(double dx, double width) {
    final f = rawSliderFractionAt(
      dx,
      width,
      widget.thumbSize.width,
      reversed: Directionality.of(context) == TextDirection.rtl,
    );
    return widget.min + f * _range;
  }

  int _nearer(double v) {
    final r = widget.values;
    final ds = (v - r.start).abs();
    final de = (v - r.end).abs();
    if (ds != de) return ds < de ? 0 : 1;
    return v < r.start ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.values.start >= widget.min && widget.values.end <= widget.max,
      'values ${widget.values} are between min ${widget.min} and max '
      '${widget.max}',
    );
    final enabled = widget.onChanged != null;
    final r = widget.values;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final thumb = widget.thumbSize;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final usable = width - thumb.width;
        // A row made taller than a thumb: the thumbs on the track's middle.
        final height = box.constrainHeight(thumb.height);
        double left(double v) {
          final f = _fraction(v);
          return (rtl ? 1 - f : f) * usable;
        }

        Widget handle(int index) => Positioned(
          // Keyed, so a thumb keeps its focus as the order changes.
          key: ValueKey(index),
          left: left(index == 0 ? r.start : r.end),
          top: (height - thumb.height) / 2,
          width: thumb.width,
          height: thumb.height,
          child: RawValueHandle(
            focusNode: _thumbNodes[index],
            value: index == 0 ? r.start : r.end,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            clampValue: (value) => _clampThumb(index, value),
            step: widget.step,
            pageStep: widget.pageStep,
            dragging: _dragging == index,
            // While either thumb is dragged, the pointer holds it over both.
            mouseCursor: rawSliderCursor(
              given: widget.mouseCursor,
              enabled: enabled,
              dragging: _dragging != null,
              thumb: true,
            ),
            minimumSize: thumb,
            semanticLabel: index == 0
                ? widget.startLabel ??
                      RawWidgetsLocalizations.of(context).rangeSliderStartLabel
                : widget.endLabel ??
                      RawWidgetsLocalizations.of(context).rangeSliderEndLabel,
            semanticFormatterCallback: widget.semanticFormatterCallback,
            onChanged: enabled
                ? (v) {
                    _moving(index);
                    _set(index, v);
                  }
                : null,
            builder: (context, states) =>
                widget.thumbBuilder(context, index, states),
          ),
        );

        // The track's press and drag are the pointer's: a screen reader
        // reaches the two thumbs, each a labelled slider, so the track
        // adds no unlabelled node of its own. A press on it moves a thumb
        // (the click cursor), the thumbs grab, and a drag holds (grabbing)
        // wherever the pointer goes over the slider.
        final track = rawSliderCursor(
          given: widget.mouseCursor,
          enabled: enabled,
          dragging: _dragging != null,
          thumb: false,
        );
        return MouseRegion(
          cursor: track,
          child: RawDragEscape<RawRangeValues>(
            value: r,
            onEscape: enabled ? _undo : null,
            child: GestureDetector(
              supportedDevices: controlDragDevices,
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onHorizontalDragStart: !enabled
                  ? null
                  : (d) {
                      final v = _valueAt(d.localPosition.dx, width);
                      final i = _nearer(v);
                      setState(() {
                        _dragging = i;
                        _onTop = i;
                      });
                      widget.onChangeStart?.call(widget.values);
                      _setFromTrack(i, v);
                    },
              onHorizontalDragUpdate: !enabled
                  ? null
                  : (d) {
                      final i = _dragging;
                      if (i != null) {
                        _setFromTrack(i, _valueAt(d.localPosition.dx, width));
                      }
                    },
              onHorizontalDragEnd: !enabled ? null : (_) => _endDrag(),
              onHorizontalDragCancel: !enabled ? null : _endDrag,
              onTapUp: !enabled
                  ? null
                  : (d) {
                      final v = _valueAt(d.localPosition.dx, width);
                      final i = _nearer(v);
                      _moving(i);
                      _thumbNodes[i].requestFocus();
                      _setFromTrack(i, v);
                    },
              child: SizedBox(
                height: thumb.height,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: thumb.width / 2,
                      right: thumb.width / 2,
                      top: 0,
                      bottom: 0,
                      // The track spans the row; its own height, centred.
                      child: Center(
                        child: SizedBox(
                          width: double.infinity,
                          child: ExcludeSemantics(
                            child: widget.trackBuilder(
                              context,
                              RawRangeSliderTrackDetails(
                                start: _fraction(r.start),
                                end: _fraction(r.end),
                                enabled: enabled,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // The one moved last on top, so a thumb dragged over the
                    // other stays in front of it.
                    handle(1 - _onTop),
                    handle(_onTop),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
