/// A slider for one value, which the user drags, presses or changes with the
/// keyboard.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'drag_escape.dart';
import 'internal/drags.dart' show controlDragDevices;
import 'internal/flutter_portal.dart';
import 'internal/overlay_order.dart';
import 'internal/slider_track.dart';
import 'range_slider.dart' show RawRangeSlider;
import 'value_handle.dart';

/// Which presses and drags move a [RawSlider].
///
/// {@category Forms & fields}
enum RawSliderInteraction {
  /// A press on the track moves the thumb there, and so does a drag from
  /// anywhere on it.
  tapAndSlide,

  /// A press moves the thumb there; a drag does nothing.
  tapOnly,

  /// A drag from anywhere on the track moves the thumb as far as the pointer
  /// moves; a press does nothing.
  slideOnly,

  /// Only a drag on the thumb moves it.
  slideThumb,
}

/// When a [RawSlider] shows its value ([RawSlider.valueIndicatorBuilder]).
///
/// {@category Forms & fields}
enum RawSliderValueIndicator {
  /// While it is pressed or dragged, or has the keyboard focus.
  whileActive,

  /// Always.
  always,
}

/// What a [RawSlider]'s builders get to draw the track, the thumb and the
/// value.
///
/// {@category Forms & fields}
@immutable
class RawSliderDetails {
  /// Made by the slider.
  const RawSliderDetails({
    required this.value,
    required this.min,
    required this.max,
    required this.fraction,
    required this.states,
    required this.axis,
    required this.inset,
    this.divisions,
    this.thumbHovered = false,
  });

  /// The value, between [min] and [max].
  final double value;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Where the value is on the track, from 0 at [min] to 1 at [max]. The track
  /// starts at the left (at the right in right-to-left text), or at the bottom
  /// when it is vertical ([RawSlider.growsToward]).
  final double fraction;

  /// The number of steps; null when every value is allowed.
  final int? divisions;

  /// The slider's states: hovered, focused (by the keyboard), pressed and
  /// dragged, disabled, and error while a `RawInputDecorator` round it has an
  /// error.
  final Set<WidgetState> states;

  /// Whether the pointer is over the thumb.
  final bool thumbHovered;

  /// The direction of the track.
  final Axis axis;

  /// Half the length of the thumb ([RawSlider.thumbSize]): how far its centre
  /// stays from the ends of the slider. Leave this much space at both ends of a
  /// track that should end under the thumb.
  final double inset;

  /// Whether it can be used.
  bool get enabled => !states.contains(WidgetState.disabled);

  /// The thumb's states: [states], but with [WidgetState.hovered] only while
  /// the pointer is over the thumb.
  Set<WidgetState> get thumbStates => {
    for (final s in states)
      if (s != WidgetState.hovered) s,
    if (thumbHovered && enabled) WidgetState.hovered,
  };
}

/// A mark on the track of a [RawSlider]: one of its steps, or one of
/// [RawSlider.marks].
///
/// {@category Forms & fields}
@immutable
class RawSliderMark {
  /// Made by the slider.
  const RawSliderMark({
    required this.index,
    required this.value,
    required this.fraction,
    required this.active,
  });

  /// The place of the mark, from 0 at the smallest value.
  final int index;

  /// The value it marks.
  final double value;

  /// Where it is on the track, from 0 to 1.
  final double fraction;

  /// Whether it is on the filled part of the track, between the start and the
  /// value.
  final bool active;
}

/// Builds the track, the thumb or the value of a [RawSlider].
///
/// {@category Forms & fields}
typedef RawSliderPartBuilder = Widget Function(
  BuildContext context,
  RawSliderDetails details,
);

/// Builds a mark on the track of a [RawSlider].
///
/// {@category Forms & fields}
typedef RawSliderMarkBuilder = Widget Function(
  BuildContext context,
  RawSliderMark mark,
  RawSliderDetails details,
);

/// A slider for one [value] between [min] and [max].
///
/// [trackBuilder] draws the track and [thumbBuilder] the thumb. The slider is
/// as long as the space it gets and as thick as its [thumbSize]. The user can
/// drag the thumb, press the track ([interaction]), or use the arrow keys, Page
/// Up, Page Down, Home and End.
///
/// For two values on one track, use a [RawRangeSlider]. For a thumb in a layout
/// of your own, use a [RawValueHandle].
///
/// ```dart
/// RawSlider(
///   value: 0.5,
///   onChanged: (value) {},
///   semanticLabel: 'Volume',
///   trackBuilder: (context, details) => const Center(
///     child: SizedBox(
///       height: 4,
///       width: double.infinity,
///       child: ColoredBox(color: Color(0xFFCBD5E1)),
///     ),
///   ),
///   thumbBuilder: (context, details) => const SizedBox(
///     width: 20,
///     height: 20,
///     child: ColoredBox(color: Color(0xFF2563EB)),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawSlider extends StatefulWidget {
  /// A slider at [value].
  const RawSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.trackBuilder,
    this.thumbBuilder,
    this.markBuilder,
    this.marks,
    this.valueIndicatorBuilder,
    this.showValueIndicator = RawSliderValueIndicator.whileActive,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.step,
    this.pageStep,
    this.axis = Axis.horizontal,
    this.growsToward = VerticalDirection.up,
    this.thumbSize = const Size(40, 40),
    this.interaction = RawSliderInteraction.tapAndSlide,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.statesController,
  }) : assert(min <= max, 'min is at most max'),
       assert(
         value >= min && value <= max,
         'value $value is between min $min and max $max',
       ),
       assert(divisions == null || divisions > 0),
       assert(step == null || step > 0),
       assert(pageStep == null || pageStep > 0);

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double>? onChanged;

  /// Builds the track, which fills the slider behind the marks and the thumb.
  final RawSliderPartBuilder trackBuilder;

  /// Builds the thumb, centred in a box of [thumbSize]. Null when
  /// [trackBuilder] draws the thumb.
  final RawSliderPartBuilder? thumbBuilder;

  /// Builds a mark on the track; null for none.
  final RawSliderMarkBuilder? markBuilder;

  /// The values to mark; null marks the steps of [divisions] and both ends.
  final List<double>? marks;

  /// Builds the value beside the thumb, such as a bubble; null for none. It
  /// stands above the thumb, or before it on a vertical slider, and a scroll
  /// view doesn't cut it off.
  final RawSliderPartBuilder? valueIndicatorBuilder;

  /// When the value of [valueIndicatorBuilder] shows.
  final RawSliderValueIndicator showValueIndicator;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps between [min] and [max]; null allows every value.
  final int? divisions;

  /// How much an arrow key changes the value; null is one of the [divisions],
  /// or a hundredth of the range.
  final double? step;

  /// How much Page Up and Page Down change the value; null is a tenth of the
  /// range, but at least a [step].
  final double? pageStep;

  /// The direction of the track.
  final Axis axis;

  /// Where a vertical slider has its largest value: at the top by default.
  final VerticalDirection growsToward;

  /// The size of the thumb. It also decides how thick the slider is, and how
  /// near the thumb gets to its ends.
  final Size thumbSize;

  /// Which presses and drags move it.
  final RawSliderInteraction interaction;

  /// Called with the value before a change, when a press, a drag or a key
  /// starts one.
  final ValueChanged<double>? onChangeStart;

  /// Called with the new value when the change ends.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says a value; null says the percentage of the range.
  final String Function(double value)? semanticFormatterCallback;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The mouse cursor over the track and the thumb; a [WidgetStateMouseCursor]
  /// can differ by state. Null uses a grabbing hand over the thumb and the
  /// click cursor over the track.
  final MouseCursor? mouseCursor;

  /// Holds the slider's states, for you to listen to. You dispose the one you
  /// give; null creates one.
  final WidgetStatesController? statesController;

  @override
  State<RawSlider> createState() => _RawSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<RawSliderPartBuilder>.has(
          'trackBuilder',
          trackBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawSliderPartBuilder>.has(
          'thumbBuilder',
          thumbBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawSliderMarkBuilder>.has(
          'markBuilder',
          markBuilder,
        ),
      )
      ..add(IterableProperty<double>('marks', marks, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawSliderPartBuilder>.has(
          'valueIndicatorBuilder',
          valueIndicatorBuilder,
        ),
      )
      ..add(
        EnumProperty<RawSliderValueIndicator>(
          'showValueIndicator',
          showValueIndicator,
          defaultValue: RawSliderValueIndicator.whileActive,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        EnumProperty<VerticalDirection>(
          'growsToward',
          growsToward,
          defaultValue: VerticalDirection.up,
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'thumbSize',
          thumbSize,
          defaultValue: const Size(40, 40),
        ),
      )
      ..add(
        EnumProperty<RawSliderInteraction>(
          'interaction',
          interaction,
          defaultValue: RawSliderInteraction.tapAndSlide,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'semanticFormatterCallback',
          semanticFormatterCallback,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      );
  }
}

class _RawSliderState extends State<RawSlider> {
  // The focus node, when the caller gives none.
  FocusNode? _ownNode;
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'RawSlider'));

  WidgetStatesController? _ownStates;
  WidgetStatesController get _states =>
      widget.statesController ?? (_ownStates ??= WidgetStatesController());

  final _link = LayerLink();
  final _bubble = OverlayPortalController(debugLabel: 'RawSlider value');

  // Whether a pointer holds the slider: from a press or a drag's start to
  // its end.
  bool _held = false;
  bool _thumbHovered = false;
  // A cancelled tap ends the hold once the gesture arena has settled,
  // unless a drag took it over.
  bool _tapCancelPending = false;
  // Where a drag has taken the value, 0 to 1, unclamped (a pointer past an
  // end and back resumes where it is).
  double _dragFraction = 0;
  // Whether this drag moves by its distance (slideOnly, slideThumb) rather
  // than to the pointer.
  bool _relative = false;
  // The last value this hold set.
  double? _latest;

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _states.addListener(_statesChanged);
  }

  @override
  void didUpdateWidget(RawSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statesController != widget.statesController) {
      (oldWidget.statesController ?? _ownStates)?.removeListener(
        _statesChanged,
      );
      if (widget.statesController != null) {
        _ownStates?.dispose();
        _ownStates = null;
      }
      _states.addListener(_statesChanged);
    }
    // Turned off mid-drag, the slider drops its recognizers, which then tell
    // it nothing more: the hold ends here, unannounced.
    if (!_enabled) {
      _held = false;
      _tapCancelPending = false;
      _latest = null;
    }
  }

  @override
  void dispose() {
    _states.removeListener(_statesChanged);
    _ownStates?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  void _statesChanged() {
    if (mounted) setState(() {});
  }

  double get _range => widget.max - widget.min;

  bool get _along => widget.axis == Axis.horizontal;

  double get _extent =>
      _along ? widget.thumbSize.width : widget.thumbSize.height;

  // Whether the track starts at its far end.
  bool _reversed(BuildContext context) => _along
      ? Directionality.of(context) == TextDirection.rtl
      : widget.growsToward == VerticalDirection.up;

  double _fractionAt(BuildContext context, Offset local, Size size) =>
      rawSliderFractionAt(
        _along ? local.dx : local.dy,
        _along ? size.width : size.height,
        _extent,
        reversed: _reversed(context),
      );

  double _valueOf(double fraction) => rawSliderSnap(
    widget.min + fraction.clamp(0.0, 1.0) * _range,
    widget.min,
    widget.max,
    widget.divisions,
  );

  // Sends [value] unless it is the last one sent (the parent may not have
  // rebuilt between two pointer events, so widget.value can be stale).
  void _set(double value) {
    final before = _latest ?? widget.value;
    _latest = value;
    if (value != before) widget.onChanged?.call(value);
  }

  // The thumb's box in the slider's [size].
  Rect _thumbRect(BuildContext context, Size size, double fraction) {
    final f = _reversed(context) ? 1 - fraction : fraction;
    final t = widget.thumbSize;
    if (_along) {
      return Rect.fromLTWH(
        f * (size.width - t.width),
        (size.height - t.height) / 2,
        t.width,
        t.height,
      );
    }
    return Rect.fromLTWH(
      (size.width - t.width) / 2,
      f * (size.height - t.height),
      t.width,
      t.height,
    );
  }

  void _start(double? fraction, {required bool relative}) {
    _tapCancelPending = false;
    if (_held) return;
    setState(() => _held = true);
    _relative = relative;
    _latest = null;
    final before = widget.value;
    _dragFraction = rawSliderFraction(before, widget.min, widget.max);
    widget.onChangeStart?.call(before);
    if (fraction != null) {
      _dragFraction = fraction;
      _set(_valueOf(fraction));
    }
  }

  void _end() {
    _tapCancelPending = false;
    if (!_held) return;
    setState(() => _held = false);
    final last = _latest ?? widget.value;
    _latest = null;
    widget.onChangeEnd?.call(last);
  }

  // Escape: back to the value before the press.
  void _undo(double before) {
    if (_held) _set(before);
  }

  void _tapCancelled() {
    _tapCancelPending = true;
    scheduleMicrotask(() {
      if (mounted && _tapCancelPending) _end();
    });
  }

  void _dragStart(BuildContext context, Offset local, Size size) {
    switch (widget.interaction) {
      case RawSliderInteraction.tapOnly:
        return;
      case RawSliderInteraction.tapAndSlide:
        if (_held) {
          // A press already took the pointer: the drag goes on from it.
          _tapCancelPending = false;
          _relative = false;
          _dragFraction = _fractionAt(context, local, size);
          _set(_valueOf(_dragFraction));
        } else {
          _start(_fractionAt(context, local, size), relative: false);
        }
      case RawSliderInteraction.slideOnly:
        _start(null, relative: true);
      case RawSliderInteraction.slideThumb:
        final f = rawSliderFraction(widget.value, widget.min, widget.max);
        if (_thumbRect(context, size, f).contains(local)) {
          _start(null, relative: true);
        }
    }
  }

  void _dragUpdate(BuildContext context, DragUpdateDetails d, Size size) {
    if (!_held) return;
    if (!_relative) {
      _dragFraction = _fractionAt(context, d.localPosition, size);
    } else {
      final run = (_along ? size.width : size.height) - _extent;
      if (run <= 0) return;
      final delta = (_along ? d.delta.dx : d.delta.dy) / run;
      _dragFraction += _reversed(context) ? -delta : delta;
    }
    _set(_valueOf(_dragFraction));
  }

  bool _valueIndicatorShows(Set<WidgetState> states) {
    if (widget.valueIndicatorBuilder == null) return false;
    return switch (widget.showValueIndicator) {
      RawSliderValueIndicator.always => true,
      RawSliderValueIndicator.whileActive =>
        _enabled && (_held || states.contains(WidgetState.focused)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.thumbSize;
    return LayoutBuilder(
      builder: (context, box) {
        const fallback = 144.0;
        final length = _along
            ? (box.maxWidth.isFinite ? box.maxWidth : fallback)
            : (box.maxHeight.isFinite ? box.maxHeight : fallback);
        final size = _along ? Size(length, t.height) : Size(t.width, length);
        return RawValueHandle(
          value: widget.value,
          onChanged: widget.onChanged,
          min: widget.min,
          max: widget.max,
          step: widget.step,
          pageStep: widget.pageStep,
          divisions: widget.divisions,
          axis: widget.axis,
          growsToward: widget.growsToward,
          onChangeStart: widget.onChangeStart,
          onChangeEnd: widget.onChangeEnd,
          dragging: _held,
          semanticLabel: widget.semanticLabel,
          semanticFormatterCallback: widget.semanticFormatterCallback,
          focusNode: _node,
          autofocus: widget.autofocus,
          mouseCursor: rawSliderCursor(
            given: widget.mouseCursor,
            enabled: _enabled,
            dragging: _held,
            thumb: false,
          ),
          minimumSize: size,
          statesController: _states,
          builder: (context, states) => _slider(context, size, states),
        );
      },
    );
  }

  Widget _slider(BuildContext context, Size size, Set<WidgetState> states) {
    final enabled = _enabled;
    final fraction = rawSliderFraction(widget.value, widget.min, widget.max);
    final details = RawSliderDetails(
      value: widget.value,
      min: widget.min,
      max: widget.max,
      fraction: fraction,
      divisions: widget.divisions,
      states: states,
      thumbHovered: _thumbHovered,
      axis: widget.axis,
      inset: _extent / 2,
    );
    final thumbRect = _thumbRect(context, size, fraction);
    final reversed = _reversed(context);
    final length = _along ? size.width : size.height;

    final marks = <Widget>[];
    final markBuilder = widget.markBuilder;
    if (markBuilder != null) {
      final d = widget.divisions;
      final values =
          widget.marks ??
          (d == null
              ? const <double>[]
              : [
                  for (var i = 0; i <= d; i++)
                    widget.min + (_range == 0 ? 0 : _range * i / d),
                ]);
      final sorted = [...values]..sort();
      for (final (i, v) in sorted.indexed) {
        final f = rawSliderFraction(v, widget.min, widget.max);
        final at = _extent / 2 + (reversed ? 1 - f : f) * (length - _extent);
        final mark = ExcludeSemantics(
          child: markBuilder(
            context,
            RawSliderMark(
              index: i,
              value: v,
              fraction: f,
              active: f <= fraction,
            ),
            details,
          ),
        );
        marks.add(
          _along
              ? Positioned(
                  left: at,
                  top: 0,
                  bottom: 0,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    child: Center(widthFactor: 1, child: mark),
                  ),
                )
              : Positioned(
                  top: at,
                  left: 0,
                  right: 0,
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5),
                    child: Center(heightFactor: 1, child: mark),
                  ),
                ),
        );
      }
    }

    final thumbBuilder = widget.thumbBuilder;
    final thumb = Positioned.fromRect(
      rect: thumbRect,
      child: CompositedTransformTarget(
        link: _link,
        child: MouseRegion(
          cursor: rawSliderCursor(
            given: widget.mouseCursor,
            enabled: enabled,
            dragging: _held,
            thumb: true,
          ),
          onEnter: (_) => setState(() => _thumbHovered = true),
          onExit: (_) => setState(() => _thumbHovered = false),
          child: SizedBox.fromSize(
            size: widget.thumbSize,
            child: thumbBuilder == null
                ? null
                : ExcludeSemantics(
                    child: Center(child: thumbBuilder(context, details)),
                  ),
          ),
        ),
      ),
    );

    final indicatorBuilder = widget.valueIndicatorBuilder;
    final shows = _valueIndicatorShows(states);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget follower(BuildContext context) => CompositedTransformFollower(
      link: _link,
      showWhenUnlinked: false,
      targetAnchor: _along
          ? Alignment.topCenter
          : (rtl ? Alignment.centerRight : Alignment.centerLeft),
      followerAnchor: _along
          ? Alignment.bottomCenter
          : (rtl ? Alignment.centerLeft : Alignment.centerRight),
      child: IgnorePointer(
        child: ExcludeSemantics(child: indicatorBuilder!(context, details)),
      ),
    );
    final hasOverlay = Overlay.maybeOf(context) != null;

    Widget slider = SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: widget.trackBuilder(context, details),
            ),
          ),
          ...marks,
          thumb,
          if (shows && !hasOverlay)
            Positioned(left: 0, top: 0, child: follower(context)),
        ],
      ),
    );

    if (enabled) {
      final interaction = widget.interaction;
      final taps =
          interaction == RawSliderInteraction.tapAndSlide ||
          interaction == RawSliderInteraction.tapOnly;
      final drags = interaction != RawSliderInteraction.tapOnly;
      void dragStart(DragStartDetails d) =>
          _dragStart(context, d.localPosition, size);
      void dragUpdate(DragUpdateDetails d) => _dragUpdate(context, d, size);
      void dragEnd(DragEndDetails _) => _end();
      slider = RawDragEscape<double>(
        value: widget.value,
        onEscape: _undo,
        child: GestureDetector(
          supportedDevices: controlDragDevices,
          behavior: HitTestBehavior.opaque,
          // The handle is the slider to a screen reader; the track's own taps
          // and drags stay out of its node.
          excludeFromSemantics: true,
          onTapDown: taps
              ? (d) => _start(
                  _fractionAt(context, d.localPosition, size),
                  relative: false,
                )
              : null,
          onTapUp: taps ? (_) => _end() : null,
          onTapCancel: taps ? _tapCancelled : null,
          onHorizontalDragStart: drags && _along ? dragStart : null,
          onHorizontalDragUpdate: drags && _along ? dragUpdate : null,
          onHorizontalDragEnd: drags && _along ? dragEnd : null,
          onHorizontalDragCancel: drags && _along ? _end : null,
          onVerticalDragStart: drags && !_along ? dragStart : null,
          onVerticalDragUpdate: drags && !_along ? dragUpdate : null,
          onVerticalDragEnd: drags && !_along ? dragEnd : null,
          onVerticalDragCancel: drags && !_along ? _end : null,
          child: slider,
        ),
      );
    }

    if (indicatorBuilder == null || !hasOverlay) return slider;
    if (shows != _bubble.isShowing) {
      // The portal shows or hides after this frame, never mid-build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_valueIndicatorShows(_states.value)) {
          _bubble.show();
        } else {
          _bubble.hide();
        }
      });
    }
    return FlutterPortal(
      child: OverlayPortal(
        controller: _bubble,
        overlayChildBuilder: (context) => HeardWhenMoved(
          child: Align(alignment: Alignment.topLeft, child: follower(context)),
        ),
        child: slider,
      ),
    );
  }
}
