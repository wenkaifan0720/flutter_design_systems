import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';

// The edge of a radio button: s is in the shadow, k in the dark shadow, f in the
// inner light and w in the light; x is the surface.
final Map<String, Win95Bitmap> _ring = Win95Bitmap.layers(const [
  '....ssss....',
  '..sskkkkss..',
  '.skkxxxxkkw.',
  '.skxxxxxxfw.',
  'skxxxxxxxxfw',
  'skxxxxxxxxfw',
  'skxxxxxxxxfw',
  'skxxxxxxxxfw',
  '.skxxxxxxfw.',
  '.sffxxxxffw.',
  '..wwffffww..',
  '....wwww....',
]);

final Win95Bitmap _dot = Win95Bitmap(const ['.##.', '####', '####', '.##.']);

// The same for a finger.
final Map<String, Win95Bitmap> _largeRing = Win95Bitmap.layers(const [
  '......ssss......',
  '....sskkkkss....',
  '..sskkxxxxkksw..',
  '..skxxxxxxxxfw..',
  '.skxxxxxxxxxxfw.',
  '.skxxxxxxxxxxfw.',
  'skxxxxxxxxxxxxfw',
  'skxxxxxxxxxxxxfw',
  'skxxxxxxxxxxxxfw',
  'skxxxxxxxxxxxxfw',
  '.skxxxxxxxxxxfw.',
  '.skxxxxxxxxxxfw.',
  '..sfxxxxxxxxfw..',
  '..wwffxxxxffww..',
  '....wwffffww....',
  '......wwww......',
]);

final Win95Bitmap _largeDot = Win95Bitmap(const [
  '..##..',
  '.####.',
  '######',
  '######',
  '.####.',
  '..##..',
]);

/// [box], a drawing [size] pixels wide and high, with [label] beside it.
///
/// The one with the focus has a dotted line round its label, or round the box
/// when there is no label.
Widget _labelled(
  BuildContext context, {
  required Set<WidgetState> states,
  required Win95StyleOf look,
  required int size,
  required Win95PainterCallback box,
  required Widget? label,
}) {
  final theme = Win95Theme.of(context);
  final c = theme.colors;
  final focused = states.contains(WidgetState.focused);
  final disabled = states.contains(WidgetState.disabled);
  final words = look.text(theme.textTheme.body);
  final times = win95TimesOf(context, words);
  final touched = Win95Theme.isTouched(context);
  Widget mark = Win95Paint(
    size: (size, size),
    painter: box,
    foregroundPainter: focused && label == null
        ? (canvas) => canvas.dots(-2, -2, size + 4, size + 4, c.text)
        : null,
  );
  if (times > 1) {
    mark = Win95GridScope(
      grid: Win95Grid.of(context).enlarged(times),
      child: mark,
    );
  }
  if (label == null) return mark;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Level with the first line, whatever the size of the text.
      win95Padding(
        context,
        mark,
        top: touched
            ? math.max(0, (win95LineOf(context, words) - size * times) ~/ 2) + 1
            : (win95LineOf(context, words) - 13 * times) ~/ 2 + 1,
        end: (touched ? 6 : 4) * times,
      ),
      Flexible(
        child: Win95DotOrigin(
          control: context,
          child: Win95Paint(
            foregroundPainter: focused
                ? (canvas) =>
                      canvas.dots(0, 0, canvas.width, canvas.height, c.text)
                : null,
            child: win95Padding(
              context,
              win95Label(
                context,
                label,
                style: words,
                color:
                    look.foregroundColor ??
                    (disabled ? c.disabledText : c.text),
                maxLines: null,
              ),
              start: 1,
              top: 1,
              end: 1,
              bottom: 2,
            ),
          ),
        ),
      ),
    ],
  );
}

// What a box or a ring is filled with.
Color _surface(Win95Colors c, Set<WidgetState> states, Win95StyleOf look) =>
    look.backgroundColor ??
    (states.contains(WidgetState.disabled) ||
            states.contains(WidgetState.pressed)
        ? c.face
        : c.field);

/// A checkbox, with a label if you give one.
///
/// ```dart
/// Win95Checkbox(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value!),
///   label: const Text('Show reminders'),
/// )
/// ```
///
/// {@category Choices}
class Win95Checkbox extends StatelessWidget {
  /// A checkbox.
  const Win95Checkbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
    this.label,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it can be partly checked too, with the value null. A press goes from
  /// there to checked, then to not checked and back.
  final bool tristate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The label.
  final Widget? label;

  /// Its style, over [Win95ThemeData.checkboxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  bool? get _next => switch (value) {
    false => tristate ? null : true,
    true => false,
    null => true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layers = [style, theme.checkboxStyle];
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.checkbox,
        onPressed: change == null ? null : () => change(_next),
        checked: value ?? false,
        mixed: tristate && value == null,
        isError: RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        focusOnClick: true,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) {
          final look = Win95StyleOf(layers, states);
          final faint = states.contains(WidgetState.disabled) || value == null;
          return _labelled(
            context,
            states: states,
            look: look,
            size: win95TickBoxSize(context),
            label: label,
            box: (canvas) => win95TickBox(
              canvas,
              c,
              size: canvas.width,
              checked: value != false,
              mixed: value == null,
              surface: _surface(c, states, look),
              tick: look.iconColor ?? (faint ? c.disabledText : c.fieldText),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool?>('value', value))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'));
  }
}

int _ringSize(BuildContext context) => win95HasLargeMarks(context) ? 16 : 12;

Win95PainterCallback _ringPainter(
  Win95Colors c,
  Set<WidgetState> states,
  Win95StyleOf look, {
  required bool chosen,
}) => (canvas) {
  final large = canvas.width > 12;
  for (final MapEntry(:key, :value) in (large ? _largeRing : _ring).entries) {
    canvas.bitmap(value, 0, 0, switch (key) {
      's' => c.shadow,
      'k' => c.darkShadow,
      'f' => c.innerLight,
      'w' => c.light,
      _ => _surface(c, states, look),
    }, directional: true);
  }
  if (!chosen) return;
  final disabled = states.contains(WidgetState.disabled);
  canvas.bitmap(
    large ? _largeDot : _dot,
    large ? 5 : 4,
    large ? 5 : 4,
    look.iconColor ?? (disabled ? c.disabledText : c.fieldText),
  );
};

/// Radio buttons for [options], of which one can be chosen. The arrow keys
/// choose the next one.
///
/// ```dart
/// Win95RadioGroup<String>(
///   options: const ['Day', 'Week', 'Month'],
///   groupValue: span,
///   labelOf: (value) => value,
///   onChanged: (value) => setState(() => span = value),
/// )
/// ```
///
/// {@category Choices}
class Win95RadioGroup<T extends Object> extends StatelessWidget {
  /// Radio buttons for [options].
  const Win95RadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen option; null for none.
  final T? groupValue;

  /// The label of an option. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String Function(T value) labelOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; all of them when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final grid = Win95Grid.of(context);
    final rows = [
      for (final option in options)
        _GroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          style: style,
        ),
    ];
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (choice) {
        if (choice != null && choice != groupValue) change?.call(choice);
      },
      child: RawRadioGroupTraversal<T>(
        child: Semantics(
          label: semanticLabel,
          child: RawChipGroup(
            direction: direction,
            spacing: grid.size(
              direction == Axis.vertical
                  ? 4
                  : Win95Theme.isTouched(context)
                  ? 20
                  : 12,
            ),
            runSpacing: grid.size(4),
            children: rows,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue));
  }
}

class _GroupRadio<T extends Object> extends StatelessWidget {
  const _GroupRadio({
    super.key,
    required this.value,
    required this.enabled,
    required this.label,
    required this.style,
  });

  final T value;
  final bool enabled;
  final String label;
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final layers = [style, theme.radioStyle];
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: win95Cursor(layers),
        groupRegistry: registry,
        enabled: enabled && registry != null,
        focusOnClick: true,
        builder: (context, radio, radioStates) {
          final states = {
            ...radioStates,
            if (radio.downPosition != null) WidgetState.pressed,
          };
          final look = Win95StyleOf(layers, states);
          return Semantics(
            label: Win95AccessWords.plain(label),
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // The space between the ring and its label takes a press too.
              child: MetaData(
                behavior: HitTestBehavior.opaque,
                child: _labelled(
                  context,
                  states: states,
                  look: look,
                  size: _ringSize(context),
                  label: Win95AccessText(label),
                  box: _ringPainter(
                    theme.colors,
                    states,
                    look,
                    chosen: states.contains(WidgetState.selected),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A radio button by itself. For several, use a [Win95RadioGroup], in which the
/// arrow keys choose.
///
/// ```dart
/// Win95Radio<String>(
///   value: 'week',
///   groupValue: span,
///   onChanged: (value) => setState(() => span = value!),
///   label: const Text('Week'),
/// )
/// ```
///
/// {@category Choices}
class Win95Radio<T> extends StatelessWidget {
  /// A radio button for [value].
  const Win95Radio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
    this.label,
  });

  /// The value it stands for.
  final T value;

  /// The chosen value of the group.
  final T? groupValue;

  /// Called with [value] when chosen; null disables the button.
  final ValueChanged<T?>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The label.
  final Widget? label;

  /// Its style, as in [Win95RadioGroup.style].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final change = onChanged;
    final chosen = value == groupValue;
    final layers = [style, theme.radioStyle];
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.radio,
        onPressed: change == null ? null : () => change(value),
        checked: chosen,
        isError: RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        focusOnClick: true,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) {
          final look = Win95StyleOf(layers, states);
          return _labelled(
            context,
            states: states,
            look: look,
            size: _ringSize(context),
            label: label,
            box: _ringPainter(theme.colors, states, look, chosen: chosen),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T?>('groupValue', groupValue));
  }
}
