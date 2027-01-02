import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

// A radio button at rest, and the chosen one: its surface is turned the other
// way round.
final MacOs9Picture _radio = MacOs9Picture(const [
  '....4004....',
  '..05dddb40..',
  '.0bdefffd80.',
  '.5deffeedb4.',
  '4deffeeddb84',
  '0dffeeddbb80',
  '0dfeeddbba80',
  '4bfeddbbaa84',
  '.5dddbbaa84.',
  '.08bbbaa880.',
  '..05888840..',
  '....4004....',
]);

final MacOs9Picture _chosen = MacOs9Picture(const [
  '....2002....',
  '..20455540..',
  '.2457778890.',
  '.057IIII994.',
  '247IIIIII9b4',
  '057IIIIIIbb0',
  '057IIIIIIbd0',
  '258IIIIIIdf4',
  '.289IIIIdf4.',
  '.2999bbdff0.',
  '..24bbdf40..',
  '....4004....',
]);

final MacOs9Picture _pressedRadio = MacOs9Picture(const [
  '....2002....',
  '..20444440..',
  '.2445566670.',
  '.0455667774.',
  '245566777894',
  '045667778890',
  '046677788990',
  '2467778899b4',
  '.26778899b5.',
  '.4778899bb0.',
  '..24999b50..',
  '....4004....',
]);

final MacOs9Picture _pressedChosen = MacOs9Picture(const [
  '....2002....',
  '..20444440..',
  '.2445566670.',
  '.045IIII774.',
  '245IIIIII894',
  '045IIIIII890',
  '046IIIIII990',
  '246IIIIII9b4',
  '.267IIII9b5.',
  '.4778899bb0.',
  '..24999b50..',
  '....4004....',
]);

final MacOs9Picture _offRadio = MacOs9Picture(const [
  '....8888....',
  '..88dddd88..',
  '.8dddddddd8.',
  '.8dddddddd8.',
  '8dddddddddd8',
  '8dddddddddd8',
  '8dddddddddd8',
  '8dddddddddd8',
  '.8dddddddd8.',
  '.8dddddddd8.',
  '..88dddd88..',
  '....8888....',
]);

final MacOs9Picture _offChosen = MacOs9Picture(const [
  '....8888....',
  '..88dddd88..',
  '.8dddddddd8.',
  '.8dd8888dd8.',
  '8dd888888dd8',
  '8dd888888dd8',
  '8dd888888dd8',
  '8dd888888dd8',
  '.8dd8888dd8.',
  '.8dddddddd8.',
  '..88dddd88..',
  '....8888....',
]);

// Two pixels outside a radio button.
final MacOs9Picture _radioFocus = MacOs9Picture(const [
  '.....FFFFFF.....',
  '...FFFFFFFFFF...',
  '..FFFF....FFFF..',
  '.FFF........FFF.',
  '.FF..........FF.',
  'FFF..........FFF',
  'FF............FF',
  'FF............FF',
  'FF............FF',
  'FF............FF',
  'FFF..........FFF',
  '.FF..........FF.',
  '.FFF........FFF.',
  '..FFFF....FFFF..',
  '...FFFFFFFFFF...',
  '.....FFFFFF.....',
]);

// The tick and its shade over a checkbox. It reaches over the box.
final MacOs9Picture _tick = MacOs9Picture(const [
  '..............',
  '............I.',
  '..........I.7a',
  '.........II.a.',
  '........II5...',
  '..II...II77...',
  '...II.II7a....',
  '...aIII7a.....',
  '....aI7a......',
  '.....7a.......',
  '..............',
  '..............',
]);

final MacOs9Picture _pressedTick = MacOs9Picture(const [
  '.............',
  '............I',
  '..........I.5',
  '.........II.7',
  '........II4..',
  '..II...II45..',
  '...II.II45...',
  '...5III45....',
  '....5I45.....',
  '.....45......',
  '.............',
  '.............',
]);

final MacOs9Picture _offTick = MacOs9Picture(const [
  '..............',
  '............8.',
  '..........8...',
  '.........88...',
  '........88....',
  '..88...88.....',
  '...88.88......',
  '....888.......',
  '.....8........',
  '..............',
  '..............',
  '..............',
]);

// The same for a finger.
final MacOs9Picture _largeRadio = MacOs9Picture(const [
  '.....000000.....',
  '...00fffffe00...',
  '..0ffffffeeed0..',
  '.0ffffffeeeddd0.',
  '.0fffffeeedddd0.',
  '0fffffeeeddddbb0',
  '0ffffeeeddddbbb0',
  '0fffeeeddddbbba0',
  '0ffeeeddddbbbaa0',
  '0feeeddddbbbaaa0',
  '0eeeddddbbbaaaa0',
  '.0eddddbbbaaaa0.',
  '.0ddddbbbaaaaa0.',
  '..0ddbbbaaaaa0..',
  '...00bbaaaa00...',
  '.....000000.....',
]);

final MacOs9Picture _largeChosen = MacOs9Picture(const [
  '.....000000.....',
  '...0045557700...',
  '..044555777880..',
  '.04455577788880.',
  '.04555777888890.',
  '045557IIII8899b0',
  '05557IIIIII99bb0',
  '05577IIIIII9bbb0',
  '05777IIIIIIbbbd0',
  '07778IIIIIIbbdd0',
  '077888IIIIbbddd0',
  '.0888899bbbddd0.',
  '.088899bbbdddd0.',
  '..0899bbbdddd0..',
  '...00bbbddd00...',
  '.....000000.....',
]);

final MacOs9Picture _largePressedRadio = MacOs9Picture(const [
  '.....000000.....',
  '...0044555500...',
  '..044455556660..',
  '.04445555666770.',
  '.04455556667770.',
  '0445555666777780',
  '0455556667777880',
  '0555566677778880',
  '0555666777788890',
  '0556667777888990',
  '0566677778889990',
  '.06677778889990.',
  '.06777788899990.',
  '..077788899990..',
  '...0088899900...',
  '.....000000.....',
]);

final MacOs9Picture _largePressedChosen = MacOs9Picture(const [
  '.....000000.....',
  '...0044555500...',
  '..044455556660..',
  '.04445555666770.',
  '.04455556667770.',
  '044555IIII777780',
  '04555IIIIII77880',
  '05555IIIIII78880',
  '05556IIIIII88890',
  '05566IIIIII88990',
  '056667IIII889990',
  '.06677778889990.',
  '.06777788899990.',
  '..077788899990..',
  '...0088899900...',
  '.....000000.....',
]);

final MacOs9Picture _largeOffRadio = MacOs9Picture(const [
  '.....888888.....',
  '...88dddddd88...',
  '..8dddddddddd8..',
  '.8dddddddddddd8.',
  '.8dddddddddddd8.',
  '8dddddddddddddd8',
  '8dddddddddddddd8',
  '8dddddddddddddd8',
  '8dddddddddddddd8',
  '8dddddddddddddd8',
  '8dddddddddddddd8',
  '.8dddddddddddd8.',
  '.8dddddddddddd8.',
  '..8dddddddddd8..',
  '...88dddddd88...',
  '.....888888.....',
]);

final MacOs9Picture _largeOffChosen = MacOs9Picture(const [
  '.....888888.....',
  '...88dddddd88...',
  '..8dddddddddd8..',
  '.8dddddddddddd8.',
  '.8dddddddddddd8.',
  '8ddddd8888ddddd8',
  '8dddd888888dddd8',
  '8dddd888888dddd8',
  '8dddd888888dddd8',
  '8dddd888888dddd8',
  '8ddddd8888ddddd8',
  '.8dddddddddddd8.',
  '.8dddddddddddd8.',
  '..8dddddddddd8..',
  '...88dddddd88...',
  '.....888888.....',
]);

final MacOs9Picture _largeRadioFocus = MacOs9Picture(const [
  '.......FFFFFF.......',
  '.....FFFFFFFFFF.....',
  '...FFFF......FFFF...',
  '..FFF..........FFF..',
  '..FF............FF..',
  '.FF..............FF.',
  '.FF..............FF.',
  'FF................FF',
  'FF................FF',
  'FF................FF',
  'FF................FF',
  'FF................FF',
  'FF................FF',
  '.FF..............FF.',
  '.FF..............FF.',
  '..FF............FF..',
  '..FFF..........FFF..',
  '...FFFF......FFFF...',
  '.....FFFFFFFFFF.....',
  '.......FFFFFF.......',
]);

final MacOs9Picture _largeTick = MacOs9Picture(const [
  '...................',
  '................II.',
  '...............II88',
  '..............II88.',
  '.............II88..',
  '............II88...',
  '..II.......II88....',
  '..III.....II88.....',
  '...III...II88......',
  '....III.II88.......',
  '.....IIII88........',
  '......II88.........',
  '.......88..........',
  '...................',
  '...................',
  '...................',
  '...................',
]);

final MacOs9Picture _largePressedTick = MacOs9Picture(const [
  '...................',
  '................II.',
  '...............II55',
  '..............II55.',
  '.............II55..',
  '............II55...',
  '..II.......II55....',
  '..III.....II55.....',
  '...III...II55......',
  '....III.II55.......',
  '.....IIII55........',
  '......II55.........',
  '.......55..........',
  '...................',
  '...................',
  '...................',
  '...................',
]);

final MacOs9Picture _largeOffTick = MacOs9Picture(const [
  '...................',
  '................88.',
  '...............88..',
  '..............88...',
  '.............88....',
  '............88.....',
  '..88.......88......',
  '..888.....88.......',
  '...888...88........',
  '....888.88.........',
  '.....8888..........',
  '......88...........',
  '...................',
  '...................',
  '...................',
  '...................',
  '...................',
]);

/// How large a checkbox is, in pixels: larger with a finger.
int macOs9BoxSizeOf(BuildContext context) =>
    MacOs9Theme.isTouched(context) ? 17 : 12;

// A radio button is a pixel smaller than a checkbox then.
int _radioSizeOf(BuildContext context) =>
    MacOs9Theme.isTouched(context) ? 16 : 12;

/// Draws a checkbox of [size] pixels at [x], [y]; `null` is partly checked.
void macOs9CheckboxFace(
  MacOs9Canvas canvas,
  int x,
  int y,
  MacOs9Colors c,
  Set<WidgetState> states, {
  required int size,
  required bool? checked,
  Color? surface,
}) {
  final s = c.shades;
  final isLarge = size > 12;
  if (states.contains(WidgetState.focused)) {
    macOs9FocusLines(canvas, x, y, size, size, c.focus);
  }
  final disabled = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  canvas
    ..rect(x, y, size, size, surface ?? (pressed ? s[7] : c.face))
    ..outline(x, y, size, size, disabled ? s[8] : macOs9BoxLine(c));
  if (!disabled) {
    final light = pressed ? s[5] : s[15], shade = pressed ? s[9] : s[8];
    canvas
      ..rect(x + 1, y + 1, size - 3, 1, light)
      ..rect(x + 1, y + 2, 1, size - 4, light)
      ..rect(x + 2, y + size - 2, size - 3, 1, shade)
      ..rect(x + size - 2, y + 2, 1, size - 4, shade);
    if (pressed) {
      canvas
        ..rect(x + 1, y + size - 2, 1, 1, s[7])
        ..rect(x + size - 2, y + 1, 1, 1, s[7]);
    }
  }
  switch (checked) {
    case true:
      final tick = disabled
          ? (isLarge ? _largeOffTick : _offTick)
          : pressed
          ? (isLarge ? _largePressedTick : _pressedTick)
          : (isLarge ? _largeTick : _tick);
      // It isn't turned round, and reaches over the same side everywhere.
      final rtl = canvas.textDirection == TextDirection.rtl;
      canvas.picture(tick, rtl ? x - (tick.width - size) : x, y, c);
    case null:
      final high = isLarge ? 3 : 2, inset = isLarge ? 4 : 3;
      canvas.rect(
        x + inset,
        y + (size - high) ~/ 2,
        size - 2 * inset,
        high,
        disabled ? s[8] : c.text,
      );
    case false:
  }
}

/// [box], of [size] pixels, with [label] beside it, in the middle of the first
/// line of the label.
Widget _labelled(
  BuildContext context, {
  required MacOs9StyleOf look,
  required int size,
  required MacOs9PainterCallback box,
  required Widget? label,
}) {
  final theme = MacOs9Theme.of(context);
  final c = theme.colors;
  final words = look.text(theme.textTheme.body);
  final times = macOs9TimesOf(context, words);
  Widget mark = MacOs9Paint(size: (size, size), painter: box);
  if (times > 1) {
    mark = MacOs9GridScope(
      grid: MacOs9Grid.of(context).enlarged(times),
      child: mark,
    );
  }
  if (label == null) return mark;
  final line = macOs9LineOf(context, words) ~/ times;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      macOs9Padding(
        context,
        mark,
        top: math.max(0, (line - size) ~/ 2 * times),
        end: (size > 12 ? 7 : 4) * times,
      ),
      Flexible(
        child: macOs9Label(
          label,
          style: words,
          color:
              look.foregroundColor ??
              (look.states.contains(WidgetState.disabled)
                  ? c.disabledText
                  : c.text),
          maxLines: null,
        ),
      ),
    ],
  );
}

/// A checkbox, with a label if you give one.
///
/// ```dart
/// MacOs9Checkbox(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value!),
///   label: const Text('Show reminders'),
/// )
/// ```
///
/// {@category Choices}
class MacOs9Checkbox extends StatelessWidget {
  /// A checkbox.
  const MacOs9Checkbox({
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

  /// Its style, over [MacOs9ThemeData.checkboxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  bool? get _next => switch (value) {
    false => tristate ? null : true,
    true => false,
    null => true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layers = [style, theme.checkboxStyle];
    final size = macOs9BoxSizeOf(context);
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
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, own, _) {
          final states = macOs9Shown(context, own);
          final look = MacOs9StyleOf(layers, states);
          return _labelled(
            context,
            look: look,
            size: size,
            label: label,
            box: (canvas) => macOs9CheckboxFace(
              canvas,
              0,
              0,
              c,
              states,
              size: size,
              checked: value,
              surface: look.backgroundColor,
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

// The line round a radio button in dark mode.
final MacOs9Picture _radioLine = MacOs9Picture(const [
  '....0000....',
  '..00....00..',
  '.0........0.',
  '.0........0.',
  '0..........0',
  '0..........0',
  '0..........0',
  '0..........0',
  '.0........0.',
  '.0........0.',
  '..00....00..',
  '....0000....',
]);

final MacOs9Picture _largeRadioLine = MacOs9Picture(const [
  '.....000000.....',
  '...00......00...',
  '..0..........0..',
  '.0............0.',
  '.0............0.',
  '0..............0',
  '0..............0',
  '0..............0',
  '0..............0',
  '0..............0',
  '0..............0',
  '.0............0.',
  '.0............0.',
  '..0..........0..',
  '...00......00...',
  '.....000000.....',
]);

MacOs9PainterCallback _radioPainter(
  MacOs9Colors c,
  Set<WidgetState> states, {
  required bool isLarge,
  required bool chosen,
}) => (canvas) {
  if (states.contains(WidgetState.focused)) {
    final ring = isLarge ? _largeRadioFocus : _radioFocus;
    canvas.picture(ring, -2, -2, c, directional: true);
  }
  final (off, pressed, rest) = switch ((isLarge, chosen)) {
    (false, false) => (_offRadio, _pressedRadio, _radio),
    (false, true) => (_offChosen, _pressedChosen, _chosen),
    (true, false) => (_largeOffRadio, _largePressedRadio, _largeRadio),
    (true, true) => (_largeOffChosen, _largePressedChosen, _largeChosen),
  };
  canvas.picture(
    states.contains(WidgetState.disabled)
        ? off
        : states.contains(WidgetState.pressed)
        ? pressed
        : rest,
    0,
    0,
    c,
    directional: true,
  );
  if (c.isDark && !states.contains(WidgetState.disabled)) {
    canvas.picture(
      isLarge ? _largeRadioLine : _radioLine,
      0,
      0,
      c,
      color: macOs9BoxLine(c),
    );
  }
};

/// Radio buttons for [options], of which one can be chosen. The arrow keys
/// choose the next one.
///
/// ```dart
/// MacOs9RadioGroup<String>(
///   options: const ['Day', 'Week', 'Month'],
///   groupValue: span,
///   labelOf: (value) => value,
///   onChanged: (value) => setState(() => span = value),
/// )
/// ```
///
/// {@category Choices}
class MacOs9RadioGroup<T extends Object> extends StatelessWidget {
  /// Radio buttons for [options].
  const MacOs9RadioGroup({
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

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; all of them when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final grid = MacOs9Grid.of(context);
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
                  : MacOs9Theme.isTouched(context)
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
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [style, theme.radioStyle];
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    final size = _radioSizeOf(context);
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: macOs9Cursor(layers),
        groupRegistry: registry,
        enabled: enabled && registry != null,
        builder: (context, radio, radioStates) {
          final states = macOs9Shown(context, {
            ...radioStates,
            if (radio.downPosition != null) WidgetState.pressed,
          });
          final look = MacOs9StyleOf(layers, states);
          return Semantics(
            label: label,
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // The space between the ring and its label takes a press too.
              child: MetaData(
                behavior: HitTestBehavior.opaque,
                child: _labelled(
                  context,
                  look: look,
                  size: size,
                  label: Text(label),
                  box: _radioPainter(
                    theme.colors,
                    states,
                    isLarge: size > 12,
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

/// A radio button by itself. For several, use a [MacOs9RadioGroup], in which the
/// arrow keys choose.
///
/// ```dart
/// MacOs9Radio<String>(
///   value: 'week',
///   groupValue: span,
///   onChanged: (value) => setState(() => span = value!),
///   label: const Text('Week'),
/// )
/// ```
///
/// {@category Choices}
class MacOs9Radio<T> extends StatelessWidget {
  /// A radio button for [value].
  const MacOs9Radio({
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

  /// Its style, as in [MacOs9RadioGroup.style].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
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
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, own, _) {
          final states = macOs9Shown(context, own);
          final look = MacOs9StyleOf(layers, states);
          final size = _radioSizeOf(context);
          return _labelled(
            context,
            look: look,
            size: size,
            label: label,
            box: _radioPainter(
              theme.colors,
              states,
              isLarge: size > 12,
              chosen: chosen,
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
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T?>('groupValue', groupValue));
  }
}
