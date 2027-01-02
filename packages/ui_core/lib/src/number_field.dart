/// A field for a number, with buttons that count up and down.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'form_field.dart' show RawInputDecorator;
import 'internal/decimal.dart' as decimal;
import 'internal/field_words.dart';
import 'internal/focus_leaving.dart';
import 'internal/key_owner.dart';
import 'internal/reach_tap.dart';
import 'localizations.dart';
import 'press_reach.dart';
import 'tap_target.dart' show RawTapTargetPadding;

/// What [RawNumberField.fieldBuilder] gets to build the text field. Give it all
/// of these, and make it read-only while [states] has [WidgetState.disabled].
///
/// {@category Forms & fields}
@immutable
class RawNumberFieldDetails {
  /// Made by the number field.
  const RawNumberFieldDetails({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.inputFormatters,
    required this.onEditingComplete,
    required this.states,
  });

  /// The field's controller. You dispose it only if you gave it to the number
  /// field.
  final TextEditingController controller;

  /// The field's focus node. You dispose it only if you gave it to the number
  /// field.
  final FocusNode focusNode;

  /// A number keyboard, with a decimal point or a minus only when the number
  /// can have one.
  final TextInputType keyboardType;

  /// Let through only what can become a number.
  final List<TextInputFormatter> inputFormatters;

  /// Takes the typed number. Give it to the text field as `onEditingComplete`,
  /// not as `onSubmitted`, so that the field keeps the focus after Enter.
  final VoidCallback onEditingComplete;

  /// The field's states: [WidgetState.focused], [WidgetState.hovered],
  /// [WidgetState.disabled], and [WidgetState.error] while the text isn't a
  /// number or a `RawInputDecorator` round it has an error.
  final Set<WidgetState> states;
}

/// What [RawNumberField.buttonBuilder] gets to draw a button.
///
/// {@category Forms & fields}
@immutable
class RawNumberFieldButtonDetails {
  /// Made by the number field.
  const RawNumberFieldButtonDetails({
    required this.isIncrement,
    required this.states,
  });

  /// Whether the button counts up; false for the one that counts down.
  final bool isIncrement;

  /// The button's states: [WidgetState.pressed] while it is held,
  /// [WidgetState.hovered], and [WidgetState.disabled] at the limit or when the
  /// field is disabled.
  final Set<WidgetState> states;
}

/// Builds the text field.
///
/// {@category Forms & fields}
typedef RawNumberFieldBuilder = Widget Function(
  BuildContext context,
  RawNumberFieldDetails details,
);

/// Builds a button that counts up or down. Make its tap target large enough for
/// a finger, such as with [RawTapTargetPadding].
///
/// {@category Forms & fields}
typedef RawNumberFieldButtonBuilder = Widget Function(
  BuildContext context,
  RawNumberFieldButtonDetails details,
);

/// Lays out the text field and its two buttons.
///
/// {@category Forms & fields}
typedef RawNumberFieldLayoutBuilder = Widget Function(
  BuildContext context,
  Widget field,
  Widget decrement,
  Widget increment,
);

/// A field for a number that the user types, or changes with two buttons or the
/// arrow keys.
///
/// [onChanged] is called at each step, and for a typed number after Enter or
/// when the focus leaves, not at every key. A typed number is limited to [min]
/// and [max]; text that isn't a number is replaced by the last value. Numbers
/// are written as in the user's language.
///
/// ```dart
/// RawNumberField(
///   value: 2,
///   onChanged: (value) {},
///   min: 0,
///   fieldBuilder: (context, field) => EditableText(
///     controller: field.controller,
///     focusNode: field.focusNode,
///     keyboardType: field.keyboardType,
///     inputFormatters: field.inputFormatters,
///     onEditingComplete: field.onEditingComplete,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///   ),
///   buttonBuilder: (context, button) => Text(button.isIncrement ? '+' : '−'),
/// )
/// ```
///
/// {@category Forms & fields}
class RawNumberField extends StatefulWidget {
  /// A number field with [value].
  const RawNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.fieldBuilder,
    required this.buttonBuilder,
    this.layoutBuilder,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.repeatDelay = const Duration(milliseconds: 400),
    this.repeatInterval = const Duration(milliseconds: 80),
    this.repeatSteps,
    this.mouseCursor,
  }) : assert(step > 0),
       assert(min == null || max == null || min <= max);

  /// The number; null for an empty field.
  final double? value;

  /// Called with the new number, or null when the user empties the field.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double?>? onChanged;

  /// Builds the text field.
  final RawNumberFieldBuilder fieldBuilder;

  /// The mouse cursor over the buttons; a [WidgetStateMouseCursor] can differ
  /// by state. Null uses the click cursor, except at a limit.
  final MouseCursor? mouseCursor;

  /// Builds a button.
  final RawNumberFieldButtonBuilder buttonBuilder;

  /// Lays out the text field and the buttons; null uses a row with the field in
  /// the middle.
  final RawNumberFieldLayoutBuilder? layoutBuilder;

  /// The smallest number; null for no limit.
  final double? min;

  /// The largest number; null for no limit.
  final double? max;

  /// How much a step changes the number. It goes to the next multiple, counted
  /// from [min] or 0. In an empty field the first step gives [min] or 0.
  final double step;

  /// How much Page Up and Page Down change the number; null is ten steps.
  final double? pageStep;

  /// The most decimals; null uses as many as [step] and [min] have.
  final int? fractionDigits;

  /// The text field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader, such as "Quantity". Not used in a
  /// [RawInputDecorator] with a label.
  final String? semanticLabel;

  /// How a screen reader says the next and the previous number, such as "3
  /// guests"; null says only the number.
  final String Function(double value)? semanticFormatterCallback;

  /// How long a button is held before it repeats.
  final Duration repeatDelay;

  /// The time between two steps while a button is held.
  final Duration repeatInterval;

  /// How many steps a button takes at once after it has been held for a while,
  /// such as 1 in the first two seconds and then 5; null always takes one. The
  /// number goes to the next multiple of them.
  final int Function(Duration held)? repeatSteps;

  @override
  State<RawNumberField> createState() => _RawNumberFieldState();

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
      ..add(
        ObjectFlagProperty<RawNumberFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawNumberFieldButtonBuilder>.has(
          'buttonBuilder',
          buttonBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawNumberFieldLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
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
        ObjectFlagProperty<String Function(double)>.has(
          'semanticFormatterCallback',
          semanticFormatterCallback,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'repeatDelay',
          repeatDelay,
          defaultValue: const Duration(milliseconds: 400),
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'repeatInterval',
          repeatInterval,
          defaultValue: const Duration(milliseconds: 80),
        ),
      )
      ..add(
        ObjectFlagProperty<int Function(Duration)>.has(
          'repeatSteps',
          repeatSteps,
        ),
      )
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double?>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(IntProperty('fractionDigits', fractionDigits, defaultValue: null))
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

class _RawNumberFieldState extends State<RawNumberField> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;
  bool _hovered = false;
  bool _autofocused = false;
  // The value last taken or given: what an unreadable text goes back to.
  double? _value;
  // The text last shown for [_value]: unedited, it stands for [_value]
  // itself, not the number it rounds to.
  String _shown = '';
  // Whether the text was empty, or did not read, at the last build.
  bool _wasEmpty = true;
  bool _wasUnread = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'number field'));

  bool get _enabled => widget.onChanged != null;

  // The decimals a number keeps: the caller's, else the step's and min's.
  int get _places =>
      widget.fractionDigits ??
      [
        decimal.decimalsOf(widget.step),
        decimal.decimalsOf(widget.min ?? 0),
      ].reduce((a, b) => a > b ? a : b);

  bool get _whole => _places == 0;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
    _node.addListener(_focusChanged);
    _controller.addListener(_textChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_node.hasFocus) _show(_value);
    if (widget.autofocus && !_autofocused && _enabled) {
      _autofocused = true;
      FocusScope.of(context).autofocus(_node);
    }
  }

  @override
  void didUpdateWidget(RawNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_textChanged);
      _controller.addListener(_textChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownNode)?.removeListener(_focusChanged);
      _node.addListener(_focusChanged);
    }
    if (widget.value != _value) {
      _value = widget.value;
      // Text the reader is changing stays theirs; what the field shows itself
      // follows the app, also while it has the focus.
      if (!_node.hasFocus || _controller.text == _shown) _show(_value);
    } else if (oldWidget.fractionDigits != widget.fractionDigits ||
        oldWidget.controller != widget.controller) {
      if (!_node.hasFocus) _show(_value);
    }
    if (!_enabled && _node.hasFocus) _node.unfocus();
  }

  @override
  void dispose() {
    _leaving.dispose();
    _node.removeListener(_focusChanged);
    _controller.removeListener(_textChanged);
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (!_node.hasFocus) _leaving.lost();
    setState(() {});
  }

  late final RawFocusLeaving _leaving = RawFocusLeaving(
    hasFocus: () => !mounted || _node.hasFocus,
    left: _commit,
  );

  void _textChanged() {
    if (_controller.text.isEmpty != _wasEmpty || _unread != _wasUnread) {
      setState(() {});
    }
  }

  // Whether the text, edited, does not read as a number.
  bool get _unread {
    final text = _controller.text.trim();
    if (text.isEmpty || _controller.text == _shown) return false;
    return RawWidgetsLocalizations.of(context).parseDecimal(text) == null;
  }

  // With as many decimals as it has, up to those it keeps.
  String _format(double value) {
    final rounded = decimal.roundTo(value, _places);
    final written = rounded.toStringAsFixed(_places.clamp(0, 20));
    final has = written.contains('.')
        ? written.replaceFirst(RegExp(r'0+$'), '').split('.').last.length
        : 0;
    return RawWidgetsLocalizations.of(context)
        .formatDecimal(rounded, fractionDigits: has);
  }

  void _show(double? value) {
    final text = value == null ? '' : _format(value);
    _shown = text;
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  double _clamp(double value) {
    final min = widget.min;
    final max = widget.max;
    if (min != null && value < min) return min;
    if (max != null && value > max) return max;
    return value;
  }

  void _take(double? value) {
    final changed = value != _value;
    _value = value;
    _show(value);
    if (changed) widget.onChanged?.call(value);
  }

  // The typed text read, clamped and rounded; the value when unedited or
  // unreadable; null when empty.
  double? _read() {
    if (_controller.text == _shown) return _value;
    final text = _controller.text.trim();
    if (text.isEmpty) return null;
    final read = RawWidgetsLocalizations.of(context).parseDecimal(text);
    if (read == null) return _value;
    return _clamp(decimal.roundTo(read, _places));
  }

  void _commit() {
    if (!_enabled) return;
    if (_controller.text == _shown) return;
    _take(_read());
  }

  // The value [count] steps of [by] on from the value as typed.
  double _stepped(int count, {double? by}) {
    final from = _read();
    final min = widget.min;
    final max = widget.max;
    if (from == null) {
      // An empty field starts at its least value, or 0 within the bounds.
      final start = min ?? 0;
      return max != null && start > max ? max : start;
    }
    return decimal.stepDecimal(
      from,
      step: by ?? widget.step,
      count: count,
      min: min,
      max: max,
    );
  }

  bool _canStep(int way) {
    if (!_enabled) return false;
    final v = _read();
    if (v == null) return true;
    final bound = way > 0 ? widget.max : widget.min;
    return bound == null || (way > 0 ? v < bound : v > bound);
  }

  void _step(int count, {double? by}) {
    if (!_enabled) return;
    _take(_stepped(count, by: by));
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    if (!_enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final page = widget.pageStep ?? widget.step * 10;
    if (key == LogicalKeyboardKey.arrowUp) {
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _step(-1);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _step(1, by: page);
    } else if (key == LogicalKeyboardKey.pageDown) {
      _step(-1, by: page);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // Lets through text on its way to a number: empty, a lone minus, a
  // trailing separator, the grouping as it is being typed.
  bool _partial(String text, RawWidgetsLocalizations l) {
    if (text.isEmpty) return true;
    // The reader's separators, read off numbers written their way.
    final zero = l.formatDecimal(0).runes.first;
    String marks(String written) => String.fromCharCodes(
      written.runes.where((r) => r < 0x30 || r > 0x39 && (r - zero).abs() > 9),
    );
    final point = marks(l.formatDecimal(1.5));
    final grouped = marks(l.formatDecimal(1000000));
    final group = grouped.isEmpty ? '' : grouped.characters.first;
    final minus = marks(l.formatDecimal(-1));
    final signed =
        text.contains('-') ||
        text.contains('−') ||
        minus.runes.any((r) => r > 0x7F && text.runes.contains(r));
    if (signed && (widget.min ?? -1) >= 0) return false;
    if (_whole &&
        (text.contains(point) ||
            (point != '.' && group != '.' && text.contains('.')))) {
      return false;
    }
    final ungrouped = (group.isEmpty ? text : text.replaceAll(group, ''))
        .replaceAll(RegExp(r'[\s  ]'), '');
    bool reads(String t) => l.parseDecimal(t)?.isFinite ?? false;
    return reads(ungrouped) || reads('${ungrouped}0') || reads('${text}0');
  }

  Widget _button(bool up) => _StepButton(
    enabled: _canStep(up ? 1 : -1),
    isIncrement: up,
    builder: widget.buttonBuilder,
    onStep: (steps) {
      // A held button stops at the limit.
      if (!_canStep(up ? 1 : -1)) return false;
      _step(up ? 1 : -1, by: widget.step * steps);
      return true;
    },
    repeatDelay: widget.repeatDelay,
    repeatInterval: widget.repeatInterval,
    repeatSteps: widget.repeatSteps,
    cursor: widget.mouseCursor,
  );

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final empty = _wasEmpty = _controller.text.isEmpty;
    final unread = _wasUnread = _unread;
    // In error: text that does not read as a number, or a field round it in
    // error.
    final wrong = unread || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _node.hasFocus) WidgetState.focused,
      if (_enabled && _hovered) WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final up = _canStep(1) ? _stepped(1) : null;
    final down = _canStep(-1) ? _stepped(-1) : null;
    String say(double v) =>
        widget.semanticFormatterCallback?.call(v) ?? _format(v);
    final field = widget.fieldBuilder(
      context,
      RawNumberFieldDetails(
        controller: _controller,
        focusNode: _node,
        keyboardType: TextInputType.numberWithOptions(
          decimal: !_whole,
          signed: (widget.min ?? -1) < 0,
        ),
        inputFormatters: [
          TextInputFormatter.withFunction(
            (old, next) => _partial(next.text, l) ? next : old,
          ),
        ],
        onEditingComplete: _commit,
        states: states,
      ),
    );
    final decrement = _button(false);
    final increment = _button(true);
    // The field's words, when a RawInputDecorator round it gives them to this
    // field's node.
    final words = RawFieldWords.maybeOf(context);
    final entry = _Entry(
      child: RawFieldWordsCarried(isOn: words != null, child: field),
    );
    return _FieldNode(
      properties: SemanticsProperties(
        label: words?.name ?? widget.semanticLabel,
        hint: words?.hint,
        validationResult: wrong || (words?.invalid ?? false)
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        isRequired: words?.required ?? false ? true : null,
        enabled: _enabled,
        minValue: widget.min?.toString(),
        maxValue: widget.max?.toString(),
        // The next values beside the text's; an empty field has neither.
        increasedValue: up == null || empty ? null : say(up),
        decreasedValue: down == null || empty ? null : say(down),
        onIncrease: up == null ? null : () => _step(1),
        onDecrease: down == null ? null : () => _step(-1),
      ),
      textDirection: Directionality.maybeOf(context),
      child: ExcludeFocus(
        excluding: !_enabled,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child:
                widget.layoutBuilder?.call(
                  context,
                  entry,
                  decrement,
                  increment,
                ) ??
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    decrement,
                    Flexible(child: entry),
                    increment,
                  ],
                ),
          ),
        ),
      ),
    );
  }
}

// The field's node: what it says and does, over the entry's box alone, so
// the buttons beside the entry stand under no node that takes a tap in
// their place.
class _FieldNode extends SingleChildRenderObjectWidget {
  const _FieldNode({
    required this.properties,
    required this.textDirection,
    required super.child,
  });

  final SemanticsProperties properties;
  final TextDirection? textDirection;

  @override
  _RenderFieldNode createRenderObject(BuildContext context) =>
      _RenderFieldNode(properties: properties, textDirection: textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderFieldNode renderObject) {
    renderObject
      ..properties = properties
      ..textDirection = textDirection;
  }
}

class _RenderFieldNode extends RenderSemanticsAnnotations
    implements RawPaintsNothing {
  _RenderFieldNode({required super.properties, super.textDirection})
    : super(container: true);

  // The field, each step button cut away from the side of the entry it
  // stands on (a button over the entry is left), so a tap through the
  // semantics tree on a button finds no node in its place.
  @override
  Rect get semanticBounds {
    final whole = super.semanticBounds;
    RenderBox? entry;
    final buttons = <RenderBox>[];
    void visit(RenderObject c) {
      if (c is _RenderEntry) {
        entry ??= c;
      } else if (c is _RenderButtonBox) {
        buttons.add(c);
      } else {
        c.visitChildren(visit);
      }
    }

    visitChildren(visit);
    final e = _rectOf(entry);
    if (e == null) return whole;
    var left = whole.left, top = whole.top;
    var right = whole.right, bottom = whole.bottom;
    const slack = .5;
    for (final button in buttons) {
      final r = _rectOf(button);
      if (r == null || r.isEmpty) continue;
      if (r.left >= e.right - slack) {
        right = math.min(right, r.left);
      } else if (r.right <= e.left + slack) {
        left = math.max(left, r.right);
      } else if (r.top >= e.bottom - slack) {
        bottom = math.min(bottom, r.top);
      } else if (r.bottom <= e.top + slack) {
        top = math.max(top, r.bottom);
      }
    }
    return Rect.fromLTRB(left, top, right, bottom).expandToInclude(e);
  }

  Rect? _rectOf(RenderBox? box) {
    if (box == null || !box.hasSize || !box.attached) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(this),
      Offset.zero & box.size,
    );
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    // An input that says itself whether it is enabled, as this node does
    // (Material's TextField), would stand in a node of its own: Flutter
    // keeps apart two nodes that both say it, the field's name and steps on
    // one, the input's text unnamed on the other. Its word stands for both.
    if (_inputSaysEnabled) config.isEnabled = null;
  }

  bool get _inputSaysEnabled {
    final enabled = properties.enabled;
    if (enabled == null) return false;
    var says = false;
    void visit(RenderObject c) {
      if (says || c is _RenderButtonBox) return;
      if (c is RenderSemanticsAnnotations) {
        if (c.properties.enabled == enabled) {
          says = true;
          return;
        }
        if (c.container) return;
      }
      c.visitChildren(visit);
    }

    visitChildren(visit);
    return says;
  }

  @override
  void performLayout() {
    super.performLayout();
    // The entry may move inside a field whose size stays: its node follows.
    markNeedsSemanticsUpdate();
  }
}

// The box the entry stands in, which the field's node always spans.
class _Entry extends SingleChildRenderObjectWidget {
  const _Entry({required super.child});

  @override
  _RenderEntry createRenderObject(BuildContext context) => _RenderEntry();
}

class _RenderEntry extends RenderProxyBox implements RawPaintsNothing {}

// The box a step button stands in, which the field's node leaves out.
class _ButtonBox extends SingleChildRenderObjectWidget {
  const _ButtonBox({required super.child});

  @override
  _RenderButtonBox createRenderObject(BuildContext context) =>
      _RenderButtonBox();
}

class _RenderButtonBox extends RenderProxyBox implements RawPaintsNothing {}

// A step button: a press steps, a hold repeats; pointer only.
class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.enabled,
    required this.isIncrement,
    required this.builder,
    required this.onStep,
    required this.repeatDelay,
    required this.repeatInterval,
    this.repeatSteps,
    this.cursor,
  });

  final bool enabled;
  final bool isIncrement;
  final MouseCursor? cursor;
  final RawNumberFieldButtonBuilder builder;
  // Takes so many steps at once; false when it could not (the limit), which
  // ends a hold.
  final bool Function(int steps) onStep;
  final Duration repeatDelay;
  final Duration repeatInterval;
  final int Function(Duration held)? repeatSteps;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _timer;
  bool _pressed = false;
  bool _hovered = false;
  RawPressReach _reach = RawPressReach.fallback;
  // The pointer that came down on it, and whether it is past a reach from the
  // edge: nothing steps then, until it comes back.
  int? _pointer;
  bool _out = false;
  // How long it has been held, since the pointer last came on it.
  Duration _held = Duration.zero;

  @override
  void didUpdateWidget(_StepButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _release();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _press() {
    if (!widget.enabled) return;
    setState(() {
      _pressed = true;
      _out = false;
    });
    if (!widget.onStep(1)) return _release();
    _held = widget.repeatDelay;
    _timer = Timer(widget.repeatDelay, () {
      _timer = Timer.periodic(widget.repeatInterval, (_) {
        if (_out) return;
        _held += widget.repeatInterval;
        final steps = widget.repeatSteps?.call(_held) ?? 1;
        if (!mounted || !widget.onStep(steps)) _release();
      });
    });
  }

  void _release() {
    _timer?.cancel();
    _timer = null;
    if (_pressed && mounted) setState(() => _pressed = false);
  }

  void _move(PointerMoveEvent event) {
    if (!_pressed || !_reach.fromEdge || event.pointer != _pointer) return;
    final reach = _reach.distanceFor(event.kind);
    final out = !isWithinReach(context, event.position, reach);
    if (out == _out) return;
    _held = Duration.zero;
    setState(() => _out = out);
  }

  void _lift(PointerEvent event) {
    if (event.pointer == _pointer) _pointer = null;
  }

  Set<WidgetState> get _states => {
    if (!widget.enabled) WidgetState.disabled,
    if (widget.enabled && _pressed && !_out) WidgetState.pressed,
    if (widget.enabled && _hovered) WidgetState.hovered,
  };

  @override
  Widget build(BuildContext context) {
    _reach = RawPressReach.of(context);
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return _ButtonBox(
      child: ExcludeSemantics(
        child: MouseRegion(
          // As a RawButton's.
          cursor: WidgetStateProperty.resolveAs<MouseCursor>(
            widget.cursor ??
                (widget.enabled ? SystemMouseCursors.click : MouseCursor.defer),
            _states,
          ),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Listener(
            onPointerDown: (event) => _pointer ??= event.pointer,
            onPointerMove: _move,
            onPointerUp: _lift,
            onPointerCancel: _lift,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              gestures: {
                ReachTap: GestureRecognizerFactoryWithHandlers<ReachTap>(
                  () => ReachTap(debugOwner: this),
                  (r) => r
                    ..slop = _reach.fromEdge ? null : _reach.distance
                    ..onTapDown = ((_) => _press())
                    ..onTapUp = ((_) => _release())
                    ..onTapCancel = _release
                    ..gestureSettings = settings,
                ),
              },
              child: widget.builder(
                context,
                RawNumberFieldButtonDetails(
                  isIncrement: widget.isIncrement,
                  states: _states,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
