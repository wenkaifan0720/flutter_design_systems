/// A rating, such as three of five stars.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'arrow_key_control.dart';
import 'focus_shown.dart';
import 'form_field.dart' show RawInputDecorator;
import 'haptics.dart';
import 'internal/decimal.dart' show digitValue;
import 'internal/drags.dart' show controlDragDevices;
import 'internal/key_owner.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'value_semantics.dart';

/// What [RawRating.itemBuilder] gets to draw an item, such as a star.
///
/// {@category Forms & fields}
@immutable
class RawRatingItemDetails {
  /// Made by the rating.
  const RawRatingItemDetails({
    required this.index,
    required this.fill,
    required this.isPreview,
    required this.states,
  });

  /// The place of the item, from 0.
  final int index;

  /// How much of the item is filled, from 0 to 1. For a value of 3.7 it is 0.7
  /// for the fourth item.
  final double fill;

  /// Whether [fill] shows what a press under the pointer would set, and not the
  /// value.
  final bool isPreview;

  /// The rating's states: focused (by the keyboard), hovered, disabled, pressed
  /// (only for the item under the pointer), and error while a
  /// [RawInputDecorator] round it has an error.
  final Set<WidgetState> states;
}

/// Builds an item of a rating.
///
/// {@category Forms & fields}
typedef RawRatingItemBuilder = Widget Function(
  BuildContext context,
  RawRatingItemDetails details,
);

/// Lays out the [items] of a rating.
///
/// {@category Forms & fields}
typedef RawRatingLayoutBuilder = Widget Function(
  BuildContext context,
  List<Widget> items,
);

/// A row of [itemCount] items, such as stars, with which the user sets a
/// [value].
///
/// A press or a drag sets the value, but not to 0: that takes Home or the 0
/// key. The arrow keys change it by a step. With [readOnly] it only shows a
/// value, such as an average of 3.7.
///
/// ```dart
/// RawRating(
///   value: 3,
///   onChanged: (value) {},
///   itemBuilder: (context, item) => Text(item.fill >= 1 ? '★' : '☆'),
/// )
/// ```
///
/// {@category Forms & fields}
class RawRating extends StatefulWidget {
  /// A rating at [value].
  const RawRating({
    super.key,
    required this.value,
    required this.onChanged,
    required this.itemBuilder,
    this.itemCount = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.layoutBuilder,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
  }) : assert(itemCount > 0),
       assert(value >= 0 && value <= itemCount);

  /// The number of filled items, from 0 to [itemCount]. Any fraction is shown.
  final double value;

  /// Called with the new value, also during a drag.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double>? onChanged;

  /// Builds an item.
  final RawRatingItemBuilder itemBuilder;

  /// The number of items.
  final int itemCount;

  /// Whether the user can set half an item.
  final bool allowHalf;

  /// Whether it only shows [value] and the user can't change it. Unlike a
  /// disabled one, it isn't read as disabled.
  final bool readOnly;

  /// Lays out the items; null uses a [Row].
  final RawRatingLayoutBuilder? layoutBuilder;

  /// Called with the value before a change, when a press, a drag or a key
  /// starts one.
  final ValueChanged<double>? onChangeStart;

  /// Called with the new value when the change ends.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.ratingLabel], "Rating".
  final String? semanticLabel;

  /// How a screen reader says a value; null uses
  /// [RawWidgetsLocalizations.ratingValueLabel], such as "3.5 of 5".
  final String Function(double value)? semanticFormatterCallback;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The mouse cursor; null uses the click cursor when it can be used.
  final MouseCursor? mouseCursor;

  @override
  State<RawRating> createState() => _RawRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawRatingItemBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawRatingLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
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
        ObjectFlagProperty<String Function(double)>.has(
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
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('itemCount', itemCount, defaultValue: 5))
      ..add(
        FlagProperty(
          'allowHalf',
          value: allowHalf,
          ifTrue: 'allowHalf',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'readOnly',
          value: readOnly,
          ifTrue: 'readOnly',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawRatingState extends State<RawRating> {
  FocusNode? _ownNode;
  List<GlobalKey> _keys = const [];
  // The value a hovering pointer would set; null, none.
  double? _preview;
  // The value a drag has set so far; null, no drag.
  double? _dragged;
  int? _pressedItem;
  bool _hovered = false;
  // The rating's focus, shown as a browser's :focus-visible shows it: after
  // a key, not after a pointer's press or a click that reaches the app as
  // the node's focus (the web with semantics on).
  bool _focused = false;
  late final RawFocusShown _focus;

  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'rating'));

  bool get _interactive => widget.onChanged != null && !widget.readOnly;
  double get _step => widget.allowHalf ? 0.5 : 1;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) {
      if (mounted && on != _focused) setState(() => _focused = on);
    });
    _node.addListener(_focusChanged);
    RawWebSemantics.ensure();
  }

  @override
  void didUpdateWidget(RawRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownNode)?.removeListener(_focusChanged);
      _node.addListener(_focusChanged);
      _focusChanged();
    }
    if (!_interactive) {
      _preview = null;
      _dragged = null;
      _pressedItem = null;
    }
  }

  @override
  void dispose() {
    _node.removeListener(_focusChanged);
    _focus.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  void _focusChanged() => _focus.onFocusChange(_node.hasFocus);

  // One whole change (a tap, a key, a screen reader's step).
  void _change(double value) {
    final next = value.clamp(0, widget.itemCount).toDouble();
    if (next == widget.value) return;
    widget.onChangeStart?.call(widget.value);
    widget.onChanged?.call(next);
    widget.onChangeEnd?.call(next);
  }

  // The step above [value], or below it, on this rating's steps.
  double _stepFrom(double value, int way) {
    final steps = value / _step;
    final on = (steps - steps.roundToDouble()).abs() < 1e-9;
    final n = way > 0
        ? (on ? steps.round() + 1 : steps.ceil())
        : (on ? steps.round() - 1 : steps.floor());
    return (n * _step).clamp(0, widget.itemCount).toDouble();
  }

  // The value a pointer at [global] sets: the item under it, its first
  // half a half; before the first item the least step, past the last all.
  double? _valueAt(Offset global) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return null;
      final local = box.globalToLocal(global);
      final width = box.size.width;
      final fraction = rtl ? (width - local.dx) / width : local.dx / width;
      if (fraction < 0 && i == 0) return _step;
      if (fraction >= 0 && fraction < 1) {
        return widget.allowHalf && fraction < 0.5 ? i + 0.5 : i + 1.0;
      }
    }
    return widget.itemCount.toDouble();
  }

  void _hover(PointerHoverEvent event) {
    // Not a finger's hover: the web sends one as a finger lifts, and no
    // exit follows it.
    if (!_interactive || _dragged != null) return;
    if (event.kind == PointerDeviceKind.touch) return;
    final at = _valueAt(event.position);
    if (at != _preview) setState(() => _preview = at);
  }

  void _dragStart(Offset global) {
    _node.requestFocus();
    widget.onChangeStart?.call(widget.value);
    _dragged = widget.value;
    _preview = null;
    _dragTo(global);
  }

  void _press(double? value) {
    final index = value?.ceil();
    final pressed = index == null ? null : index - 1;
    if (pressed != _pressedItem) setState(() => _pressedItem = pressed);
  }

  void _dragTo(Offset global) {
    final at = _valueAt(global);
    _press(at);
    if (at == null || at == _dragged) return;
    _dragged = at;
    RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged?.call(at);
    setState(() {});
  }

  void _dragEnd() {
    if (_pressedItem != null) setState(() => _pressedItem = null);
    // A tap cancels the drag it never became: nothing to end.
    final at = _dragged;
    if (at == null) return;
    setState(() => _dragged = null);
    widget.onChangeEnd?.call(at);
  }

  // What a key or a screen reader gives shows, not what a resting pointer
  // would.
  void _endPreview() {
    if (_preview != null) setState(() => _preview = null);
  }

  void _stepTo(double value) {
    _endPreview();
    _change(value);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    if (!_interactive) return KeyEventResult.ignored;
    _endPreview();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final v = widget.value;
    if (key == LogicalKeyboardKey.arrowUp || key == forward) {
      _change(_stepFrom(v, 1));
    } else if (key == LogicalKeyboardKey.arrowDown || key == back) {
      _change(_stepFrom(v, -1));
    } else if (key == LogicalKeyboardKey.home) {
      _change(0);
    } else if (key == LogicalKeyboardKey.end) {
      _change(widget.itemCount.toDouble());
    } else {
      final c = event.character;
      final digit = c == null ? null : digitValue(c);
      if (digit == null || digit > widget.itemCount) {
        return KeyEventResult.ignored;
      }
      _change(digit.toDouble());
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    if (_keys.length != widget.itemCount) {
      _keys = [for (var i = 0; i < widget.itemCount; i++) GlobalKey()];
    }
    final v = widget.value;
    final preview = _interactive ? _preview : null;
    final shown = preview ?? v;
    final disabled = widget.onChanged == null && !widget.readOnly;
    final wrong = !widget.readOnly && RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (wrong) WidgetState.error,
      if (_interactive && _focused) WidgetState.focused,
      if (_interactive && _hovered) WidgetState.hovered,
      if (disabled) WidgetState.disabled,
    };
    final items = [
      for (var i = 0; i < widget.itemCount; i++)
        KeyedSubtree(
          key: _keys[i],
          child: widget.itemBuilder(
            context,
            RawRatingItemDetails(
              index: i,
              fill: (shown - i).clamp(0, 1).toDouble(),
              isPreview: preview != null,
              states: i == _pressedItem
                  ? {...states, WidgetState.pressed}
                  : states,
            ),
          ),
        ),
    ];
    String say(double value) =>
        widget.semanticFormatterCallback?.call(value) ??
        l.ratingValueLabel(value, widget.itemCount);
    final up = _interactive && v < widget.itemCount ? _stepFrom(v, 1) : null;
    final down = _interactive && v > 0 ? _stepFrom(v, -1) : null;
    final laidOut =
        widget.layoutBuilder?.call(context, items) ??
        Row(mainAxisSize: MainAxisSize.min, children: items);
    final name = widget.semanticLabel ?? l.ratingLabel;
    final validity = wrong
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
    final drawn = RawArrowKeyControl(
      child: Focus(
        focusNode: _node,
        autofocus: widget.autofocus,
        canRequestFocus: _interactive,
        skipTraversal: !_interactive,
        includeSemantics: !widget.readOnly,
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: _interactive
              ? widget.mouseCursor ?? SystemMouseCursors.click
              : MouseCursor.defer,
          onEnter: (_) => setState(() => _hovered = true),
          onHover: _hover,
          onExit: (_) => setState(() {
            _hovered = false;
            _preview = null;
          }),
          child: GestureDetector(
            supportedDevices: controlDragDevices,
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onHorizontalDragDown: _interactive
                ? (details) => _press(_valueAt(details.globalPosition))
                : null,
            onTapUp: _interactive
                ? (details) {
                    _node.requestFocus();
                    final at = _valueAt(details.globalPosition);
                    if (at != null) _change(at);
                  }
                : null,
            onHorizontalDragStart: _interactive
                ? (details) => _dragStart(details.globalPosition)
                : null,
            onHorizontalDragUpdate: _interactive
                ? (details) => _dragTo(details.globalPosition)
                : null,
            onHorizontalDragEnd: _interactive ? (_) => _dragEnd() : null,
            onHorizontalDragCancel: _interactive ? _dragEnd : null,
            child: ExcludeSemantics(child: laidOut),
          ),
        ),
      ),
    );
    if (widget.readOnly) {
      return RawValueSemantics(
        container: true,
        label: name,
        value: say(v),
        validationResult: validity,
        child: drawn,
      );
    }
    return Semantics(
      container: true,
      slider: true,
      label: name,
      value: say(v),
      increasedValue: up == null ? null : say(up),
      decreasedValue: down == null ? null : say(down),
      onIncrease: up == null ? null : () => _stepTo(up),
      onDecrease: down == null ? null : () => _stepTo(down),
      enabled: !disabled,
      validationResult: validity,
      child: drawn,
    );
  }
}
