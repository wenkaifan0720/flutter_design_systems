/// A slider, headless: one value along a track, set by a press or a drag on
/// the track, by the keyboard or by a screen reader. It holds the behaviour;
/// the design system paints the track, the thumb, the marks and the value
/// bubble through builders, and owns their layout inside the slider's box.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/slider_track.dart';
import 'range_slider.dart' show RawRangeSlider;
import 'value_handle.dart';

/// Which presses and drags move a [RawSlider], as Material's
/// `SliderInteraction`.
///
/// {@category Forms & fields}
enum RawSliderInteraction {
  /// A press anywhere on the track sends the thumb there, and a drag from
  /// anywhere moves it under the pointer.
  tapAndSlide,

  /// A press sends the thumb there; a drag does nothing.
  tapOnly,

  /// A drag from anywhere on the track moves the thumb by as far as the
  /// pointer goes, from where it was; a press alone does nothing.
  slideOnly,

  /// Only a drag that starts on the thumb moves it, by as far as the pointer
  /// goes; a press or a drag on the track does nothing.
  slideThumb,
}

/// When a [RawSlider] shows its value bubble
/// ([RawSlider.valueIndicatorBuilder]).
///
/// {@category Forms & fields}
enum RawSliderValueIndicator {
  /// While a pointer holds the slider, and while the keyboard's focus shows
  /// on it, as Material's `Slider` shows its value indicator.
  whileActive,

  /// Always.
  always,
}

/// What a [RawSlider]'s builders paint from.
///
/// {@category Forms & fields}
@immutable
class RawSliderDetails {
  /// A slider's details; the slider makes them.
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

  /// The current value, between [min] and [max].
  final double value;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Where [value] stands, 0 at [min] to 1 at [max], from the track's start:
  /// its left (its right in right to left), or the bottom of a vertical
  /// track that grows up ([RawSlider.growsToward]).
  final double fraction;

  /// The steps the value snaps to; null: none.
  final int? divisions;

  /// The slider's states: [WidgetState.disabled]; [WidgetState.hovered]
  /// while a pointer is over the slider; [WidgetState.focused] while the
  /// keyboard's focus shows on it; [WidgetState.pressed] and
  /// [WidgetState.dragged] while a pointer holds it; [WidgetState.error]
  /// while a field round it is in error (RawInputDecorator.isErrorOf).
  final Set<WidgetState> states;

  /// Whether a pointer is over the thumb's box.
  final bool thumbHovered;

  /// Which way the track runs.
  final Axis axis;

  /// How far in from each end of the slider's box the thumb's centre stops:
  /// half the thumb's length along the track ([RawSlider.thumbSize]). A
  /// rail that runs between the thumb's two ends of travel stands this far
  /// in.
  final double inset;

  /// Whether the slider takes input.
  bool get enabled => !states.contains(WidgetState.disabled);

  /// The thumb's states: [states], hovered only while a pointer is over the
  /// thumb itself, as Material's slider shows its thumb's hover.
  Set<WidgetState> get thumbStates => {
    for (final s in states)
      if (s != WidgetState.hovered) s,
    if (thumbHovered && enabled) WidgetState.hovered,
  };
}

/// A mark along a [RawSlider]'s track: one of its divisions, or a value
/// [RawSlider.marks] names.
///
/// {@category Forms & fields}
@immutable
class RawSliderMark {
  /// A mark; the slider makes it.
  const RawSliderMark({
    required this.index,
    required this.value,
    required this.fraction,
    required this.active,
  });

  /// Its place among the marks, from the least value.
  final int index;

  /// The value it marks.
  final double value;

  /// Where it stands, 0 to 1 from the track's start
  /// ([RawSliderDetails.fraction]).
  final double fraction;

  /// Whether it is on the filled part of the track, from the start to the
  /// value, as Material's active tick marks.
  final bool active;
}

/// Paints a part of a [RawSlider] (its track, thumb or value bubble).
///
/// {@category Forms & fields}
typedef RawSliderPartBuilder = Widget Function(
  BuildContext context,
  RawSliderDetails details,
);

/// Paints one mark of a [RawSlider].
///
/// {@category Forms & fields}
typedef RawSliderMarkBuilder = Widget Function(
  BuildContext context,
  RawSliderMark mark,
  RawSliderDetails details,
);

/// A slider of one [value] between [min] and [max].
///
/// ## Anatomy
///
/// The slider's box is as long as the room it is given along
/// [axis] (144 where that is unbounded) and as thick as [thumbSize] across
/// it. Four builders paint it, each from the [RawSliderDetails]:
/// [trackBuilder] fills the box (under the rest); [markBuilder], when
/// given, paints each of [marks] (else each of the [divisions]), centred on
/// where it stands; [thumbBuilder], when given, paints the thumb, centred
/// in its [thumbSize] box at the value; [valueIndicatorBuilder], when given,
/// paints the value bubble, beside the thumb in the app's [Overlay] (above
/// it, or before it on a vertical track) so no scroll view clips it. The
/// thumb's centre runs from [RawSliderDetails.inset] in from one end to the
/// same in from the other. A design system that paints everything in one
/// painter leaves the thumb out and draws it in the track.
///
/// ## States
///
/// Disabled while [onChanged] is null; hovered while a pointer
/// is over the slider (the thumb's own hover in
/// [RawSliderDetails.thumbStates]); focused while the keyboard's focus shows
/// on it (a press focuses it without showing focus, as a browser's range
/// input takes keyboard input after a click); pressed and dragged while a
/// pointer holds it, from the press to the release.
///
/// ## Pointer
///
/// By [interaction]: a press sends the thumb under the pointer
/// and a drag moves it there (the default), as Material's `Slider`. Values
/// snap to [divisions]; a drag across one plays the haptic table's step.
/// [onChangeStart] is called as a press or a drag starts, with the value
/// before it, and [onChangeEnd] as it ends, with the last value set. The
/// cursor is a click over the track, a grab over the thumb, grabbing while
/// it is dragged and the basic arrow while it is off ([mouseCursor]).
///
/// ## Keyboard
///
/// The arrows step it by [step] (along the track: Right
/// raises it, Left in right to left; Up raises it too), Page Up and Page
/// Down by [pageStep], Home and End to the ends, each change a whole
/// start-change-end, as Material's.
///
/// ## Screen reader
///
/// One slider node over the whole box, with
/// [semanticLabel], the value as a whole percentage (or
/// [semanticFormatterCallback]'s text), and the values Increase and
/// Decrease reach. Nothing the builders paint is read.
///
/// For two values on one track see [RawRangeSlider]; for a thumb of your
/// own on a track you lay out yourself, [RawValueHandle].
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

  /// The current value, between [min] and [max].
  final double value;

  /// A press's, a drag's, a key's or a screen reader's new value.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double>? onChanged;

  /// Paints the track: it fills the slider's box, under the marks and the
  /// thumb.
  final RawSliderPartBuilder trackBuilder;

  /// Paints the thumb, centred in a [thumbSize] box at the value (from
  /// [RawSliderDetails.thumbStates]); null: no thumb of its own (the track
  /// draws it), though its box still takes the grab cursor.
  final RawSliderPartBuilder? thumbBuilder;

  /// Paints each mark, centred on where it stands along the track and
  /// across it; null: no marks.
  final RawSliderMarkBuilder? markBuilder;

  /// The values [markBuilder] marks, between [min] and [max]; null: each of
  /// the [divisions], ends included (none without divisions).
  final List<double>? marks;

  /// Paints the value bubble, beside the thumb in the [Overlay] (in the
  /// slider itself when there is none), while [showValueIndicator] says;
  /// null: no bubble. It takes no pointer and no screen reader node.
  final RawSliderPartBuilder? valueIndicatorBuilder;

  /// When [valueIndicatorBuilder]'s bubble shows.
  final RawSliderValueIndicator showValueIndicator;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How many steps the value snaps to; null: none.
  final int? divisions;

  /// An arrow's change; null: a division, else a hundredth of the range.
  final double? step;

  /// A page key's change; null: a tenth of the range (at least a [step]).
  final double? pageStep;

  /// Which way the track runs.
  final Axis axis;

  /// Which way the value grows along a vertical track.
  final VerticalDirection growsToward;

  /// The thumb's box: its length along the track sets where the thumb stops
  /// at each end ([RawSliderDetails.inset]); its thickness across the track
  /// is the slider's.
  final Size thumbSize;

  /// Which presses and drags move it.
  final RawSliderInteraction interaction;

  /// Called as a press, a drag or a key starts a change, with the value
  /// before it.
  final ValueChanged<double>? onChangeStart;

  /// Called as a press, a drag or a key ends a change, with the last value
  /// it set.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader hears for a value, as
  /// `Slider.semanticFormatterCallback`; null: a whole percentage of the
  /// range, formatted in the reader's locale.
  final String Function(double value)? semanticFormatterCallback;

  /// Its focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// The cursor over the track and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged). Null: a click over the track,
  /// a grab over the thumb, grabbing over both while it is dragged and the
  /// basic arrow while it is off, as [RawRangeSlider].
  final MouseCursor? mouseCursor;

  /// The states, when the caller watches or drives them itself, as
  /// [RawValueHandle.statesController]. The caller's, who disposes it; null:
  /// the slider makes its own.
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
      slider = GestureDetector(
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
    return OverlayPortal(
      controller: _bubble,
      overlayChildBuilder: (context) =>
          Align(alignment: Alignment.topLeft, child: follower(context)),
      child: slider,
    );
  }
}
