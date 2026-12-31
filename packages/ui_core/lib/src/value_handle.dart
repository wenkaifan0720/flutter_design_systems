/// The focusable thumb that sliders, split views and colour pickers are built
/// on.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'arrow_key_control.dart';
import 'focus_shown.dart';
import 'form_field.dart' show RawInputDecorator;
import 'haptics.dart';
import 'internal/key_owner.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';

/// Draws a handle for its [states]. It is pressed and dragged while it is
/// dragged.
///
/// {@category Forms & fields}
typedef RawHandleBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// A value between [min] and [max] that the keyboard and a screen reader can
/// change: a slider's thumb or a split view's divider. The parent handles
/// dragging.
///
/// The arrow keys move by [step], Page Up and Page Down by [pageStep], Home and
/// End to the ends. On a vertical [axis] the arrow toward [growsToward] raises
/// the value.
///
/// ```dart
/// RawValueHandle(
///   value: 0.5,
///   onChanged: (value) {},
///   semanticLabel: 'Volume',
///   builder: (context, states) => const SizedBox(width: 20, height: 20),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawValueHandle extends StatefulWidget {
  /// A handle at [value].
  const RawValueHandle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.builder,
    this.min = 0,
    this.max = 1,
    this.step,
    this.pageStep,
    this.divisions,
    this.clampValue,
    this.axis = Axis.horizontal,
    this.growsToward = VerticalDirection.up,
    this.onChangeStart,
    this.onChangeEnd,
    this.dragging = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.minimumSize = const Size(40, 40),
    this.onKeyEvent,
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

  /// Called with the new value from the keyboard or a screen reader.
  ///
  /// {@template design.nullDisables}
  /// Null disables it.
  /// {@endtemplate}
  final ValueChanged<double>? onChanged;

  /// Draws the handle.
  final RawHandleBuilder builder;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// How far an arrow key moves it. Null: one of the [divisions], or a
  /// hundredth of the range.
  final double? step;

  /// How far Page Up and Page Down move it, at least one [step]. Null: a tenth
  /// of the range.
  final double? pageStep;

  /// How many equal steps the range has; null for none.
  final int? divisions;

  /// Limits a value before it goes to [onChanged], as a range slider does to
  /// keep its two thumbs apart. It must not have side effects.
  final double Function(double value)? clampValue;

  /// The direction of the track.
  final Axis axis;

  /// Which way the value grows on a vertical track.
  final VerticalDirection growsToward;

  /// Called with the old value before a key or a screen reader changes it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the new value after a key or a screen reader has changed it.
  final ValueChanged<double>? onChangeEnd;

  /// Whether the parent is dragging it. When it becomes true, the handle takes
  /// the focus.
  final bool dragging;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value as a screen reader reads it, as
  /// `Slider.semanticFormatterCallback`. Null: a percentage of the range, in
  /// the user's language.
  final String Function(double value)? semanticFormatterCallback;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The mouse cursor. Null: a grabbing hand, closed while [dragging], and an
  /// arrow when disabled.
  final MouseCursor? mouseCursor;

  /// The smallest size of the tap target.
  final Size minimumSize;

  /// Called for keys the handle doesn't use, such as Enter on a divider.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  /// Its states, to watch or set from outside. You dispose the one you give;
  /// null creates one.
  final WidgetStatesController? statesController;

  @override
  State<RawValueHandle> createState() => _RawValueHandleState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(ObjectFlagProperty<RawHandleBuilder>.has('builder', builder))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<double Function(double)>.has(
          'clampValue',
          clampValue,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        EnumProperty<VerticalDirection>(
          'growsToward',
          growsToward,
          defaultValue: VerticalDirection.up,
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
      ..add(
        FlagProperty(
          'dragging',
          value: dragging,
          ifTrue: 'dragging',
          defaultValue: false,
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
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: const Size(40, 40),
        ),
      )
      ..add(
        ObjectFlagProperty<
          KeyEventResult Function(FocusNode node, KeyEvent event)
        >.has('onKeyEvent', onKeyEvent),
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

class _RawValueHandleState extends State<RawValueHandle> {
  WidgetStatesController? _own;

  WidgetStatesController get _controller =>
      widget.statesController ?? (_own ??= WidgetStatesController());

  bool _hovered = false;
  bool _focused = false;
  // A field round it is in error ([RawInputDecorator.isErrorOf]).
  bool _fieldError = false;
  // Shown as a browser's :focus-visible shows it (internal/focus_visible.dart).
  late final RawFocusShown _focus;

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) {
      _focused = on;
      _putState(WidgetState.focused, _enabled && on);
    });
    _controller.addListener(_changed);
    _sync(null);
    RawWebSemantics.ensure();
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.removeListener(_changed);
    _own?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  // The node it takes the focus on: the caller's, or its own.
  FocusNode? _ownNode;
  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'RawValueHandle'));

  // A press on it, or on the look's track that drags it, takes the focus, so
  // the arrows after it move this handle rather than what was focused
  // before (a radio group the keys would change).
  void _takeFocus() {
    final node = _node;
    if (_enabled && node.canRequestFocus && !node.hasFocus) {
      node.requestFocus();
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _putState(WidgetState state, bool on) {
    if (_controller.value.contains(state) != on) {
      _controller.update(state, on);
    }
  }

  // Brings the states a change of the widget makes in line, during
  // build-time updates (no listener runs mid-build): disabled with
  // [RawValueHandle.onChanged], pressed and dragged with
  // [RawValueHandle.dragging]. What the pointer and the focus bring stays.
  void _sync(RawValueHandle? old) {
    final v = _controller.value;
    void put(WidgetState state, bool on) => on ? v.add(state) : v.remove(state);
    put(WidgetState.error, _fieldError);
    final enabled = _enabled;
    if (old == null || (old.onChanged != null) != enabled) {
      put(WidgetState.disabled, !enabled);
      put(WidgetState.hovered, enabled && _hovered);
      put(WidgetState.focused, enabled && _focused);
    }
    final dragged = enabled && widget.dragging;
    if (old == null
        ? dragged
        : (old.onChanged != null && old.dragging) != dragged) {
      put(WidgetState.pressed, dragged);
      put(WidgetState.dragged, dragged);
    }
  }

  double get _range => widget.max - widget.min;

  double get _step {
    final s = widget.step;
    if (s != null) return s;
    final d = widget.divisions;
    return d != null && d > 0 ? _range / d : _range / 100;
  }

  double get _page {
    final p = widget.pageStep ?? _range / 10;
    return p < _step ? _step : p;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final error = RawInputDecorator.isErrorOf(context);
    if (error == _fieldError) return;
    _fieldError = error;
    _sync(widget);
    // Told to the controller's listeners once the frame is built, as a
    // change of the widget is.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.value = Set.of(_controller.value);
    });
  }

  // A dragged thumb crossing a division plays the haptic
  // table's step (RawHaptics.selectionChanged).
  @override
  void didUpdateWidget(RawValueHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statesController != widget.statesController) {
      (oldWidget.statesController ?? _own)?.removeListener(_changed);
      if (widget.statesController != null) {
        _own?.dispose();
        _own = null;
      }
      _controller.addListener(_changed);
    }
    if (widget.dragging && !oldWidget.dragging) _takeFocus();
    final before = Set.of(_controller.value);
    _sync(oldWidget);
    // A change the widget brought is told to the controller's listeners once
    // the frame is built, as [RawButton] tells one.
    if (!setEquals(before, _controller.value)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.value = Set.of(_controller.value);
      });
    }
    final d = widget.divisions;
    if (!widget.dragging || d == null || _range == 0) return;
    int division(double v) => ((v - widget.min) / (_range / d)).round();
    if (division(widget.value) != division(oldWidget.value)) {
      RawHaptics.of(context).selectionChanged?.call();
    }
  }

  double _nextValue(double v) {
    final c = v.clamp(widget.min, widget.max);
    final d = widget.divisions;
    var snapped = c;
    if (d != null && d > 0 && _range > 0) {
      final unit = _range / d;
      snapped = widget.min + ((c - widget.min) / unit).round() * unit;
    }
    return (widget.clampValue?.call(snapped) ?? snapped).clamp(
      widget.min,
      widget.max,
    );
  }

  void _set(double v) {
    final change = widget.onChanged;
    if (change == null || v == widget.value) return;
    widget.onChangeStart?.call(widget.value);
    change(v);
    widget.onChangeEnd?.call(v);
  }

  String _say(double v) =>
      widget.semanticFormatterCallback?.call(v) ??
      RawWidgetsLocalizations.of(context)
          .formatPercent(_range == 0 ? 0 : (v - widget.min) / _range);

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (widget.onChanged == null) return KeyEventResult.ignored;
    if (isShortcutHeld) {
      return widget.onKeyEvent?.call(node, event) ?? KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey up;
    final LogicalKeyboardKey down;
    if (widget.axis == Axis.horizontal) {
      up = rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;
      down = rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;
    } else if (widget.growsToward == VerticalDirection.up) {
      up = LogicalKeyboardKey.arrowUp;
      down = LogicalKeyboardKey.arrowDown;
    } else {
      up = LogicalKeyboardKey.arrowDown;
      down = LogicalKeyboardKey.arrowUp;
    }
    final horizontal = widget.axis == Axis.horizontal;
    final v = widget.value;
    final double next;
    if (key == up || (horizontal && key == LogicalKeyboardKey.arrowUp)) {
      next = v + _step;
    } else if (key == down ||
        (horizontal && key == LogicalKeyboardKey.arrowDown)) {
      next = v - _step;
    } else if (key == LogicalKeyboardKey.pageUp) {
      next = v + _page;
    } else if (key == LogicalKeyboardKey.pageDown) {
      next = v - _page;
    } else if (key == LogicalKeyboardKey.home) {
      next = widget.min;
    } else if (key == LogicalKeyboardKey.end) {
      next = widget.max;
    } else {
      return widget.onKeyEvent?.call(node, event) ?? KeyEventResult.ignored;
    }
    _set(_nextValue(next));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final v = widget.value;
    final higher = _nextValue(v + _step);
    final lower = _nextValue(v - _step);
    final states = Set<WidgetState>.unmodifiable(_controller.value);
    final cursor =
        widget.mouseCursor ??
        (!enabled
            ? SystemMouseCursors.basic
            : widget.dragging
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab);
    return Semantics(
      container: true,
      slider: true,
      label: widget.semanticLabel,
      value: _say(v),
      increasedValue: higher > v ? _say(higher) : null,
      decreasedValue: lower < v ? _say(lower) : null,
      onIncrease: enabled && higher > v ? () => _set(higher) : null,
      onDecrease: enabled && lower < v ? () => _set(lower) : null,
      enabled: enabled,
      validationResult: _fieldError
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _key,
        child: RawArrowKeyControl(
          axis: widget.axis == Axis.horizontal ? null : Axis.vertical,
          child: FocusableActionDetector(
            enabled: enabled,
            focusNode: _node,
            autofocus: widget.autofocus,
            mouseCursor: cursor,
            onFocusChange: _focus.onFocusChange,
            child: Listener(
              onPointerDown: (_) => _takeFocus(),
              child: MouseRegion(
                onEnter: (_) {
                  _hovered = true;
                  _putState(WidgetState.hovered, _enabled);
                },
                onExit: (_) {
                  _hovered = false;
                  _putState(WidgetState.hovered, false);
                },
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minimumSize.width,
                    minHeight: widget.minimumSize.height,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: widget.builder(context, states),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
