import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'looks.dart';

// How wide and high a box or a ring is.
const int _size = 13;

/// The mark [look], a box or a ring, with [label] beside it. A
/// [ring] stands a pixel lower than a box.
///
/// The one with the focus has dots round its label, or round the mark when there
/// is no label.
Widget _labelled(
  BuildContext context, {
  required Set<WidgetState> states,
  required WinXpStyleOf look,
  required WinXpSurface mark,
  WinXpSurface? tick,
  bool ring = false,
  required Widget? label,
}) => WinXpFocusDots(
  focused: states.contains(WidgetState.focused),
  builder: (context, dots) => _withLabel(
    context,
    dots: dots,
    disabled: states.contains(WidgetState.disabled),
    look: look,
    mark: mark,
    tick: tick,
    ring: ring,
    label: label,
  ),
);

Widget _withLabel(
  BuildContext context, {
  required bool dots,
  required bool disabled,
  required WinXpStyleOf look,
  required WinXpSurface mark,
  WinXpSurface? tick,
  bool ring = false,
  required Widget? label,
}) {
  final theme = WinXpTheme.of(context);
  final c = theme.colors;
  final Color ink = winXpDotOn(c.face);
  final words = look.text(theme.textTheme.body);
  final times = winXpTimesOf(context, words);
  Widget box = WinXpPaint(
    size: (_size, _size),
    painter: (canvas) {
      canvas.surface(mark);
      // A tick looks the same in every language.
      if (tick != null) canvas.surface(tick, directional: false);
    },
    foregroundPainter: dots && label == null
        ? (canvas) => canvas.dots(-2, -2, _size + 4, _size + 4, (_, _) => ink)
        : null,
  );
  if (times > 1) {
    box = WinXpGridScope(
      grid: WinXpGrid.of(context).enlarged(times),
      child: box,
    );
  }
  if (label == null) return box;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Level with the first line, whatever the size of the text.
      winXpPadding(
        context,
        box,
        top: math.max(
          0,
          (winXpLineOf(context, words) - _size * times) ~/ 2 + (ring ? 1 : 0),
        ),
        end: 2 * times,
      ),
      Flexible(
        child: WinXpDotOrigin(
          control: context,
          child: WinXpPaint(
            foregroundPainter: dots
                ? (canvas) => canvas.dots(
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    (_, _) => ink,
                  )
                : null,
            child: winXpPadding(
              context,
              winXpLabel(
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

/// A checkbox, with a label if you give one.
///
/// ```dart
/// WinXpCheckbox(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value!),
///   label: const Text('Show reminders'),
/// )
/// ```
///
/// {@category Choices}
class WinXpCheckbox extends StatelessWidget {
  /// A checkbox.
  const WinXpCheckbox({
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

  /// Its style, over [WinXpThemeData.checkboxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  bool? get _next => switch (value) {
    false => tristate ? null : true,
    true => false,
    null => true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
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
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) {
          final look = WinXpStyleOf(layers, states);
          return _labelled(
            context,
            states: states,
            look: look,
            label: label,
            mark: winXpTickBoxLook(
              c,
              isMixed: value == null,
              hovered: states.contains(WidgetState.hovered),
              pressed: states.contains(WidgetState.pressed),
              disabled: states.contains(WidgetState.disabled),
              surface: look.backgroundColor,
              ink: look.iconColor,
            ),
            tick: value ?? false
                ? winXpTickSign(
                    look.iconColor ??
                        (states.contains(WidgetState.disabled)
                            ? c.disabledLine
                            : c.mark),
                  )
                : null,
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

WinXpSurface _ring(
  WinXpColors c,
  Set<WidgetState> states,
  WinXpStyleOf look, {
  required bool chosen,
}) => winXpRadioLook(
  c,
  chosen: chosen,
  hovered: states.contains(WidgetState.hovered),
  pressed: states.contains(WidgetState.pressed),
  disabled: states.contains(WidgetState.disabled),
  surface: look.backgroundColor,
  dot: look.iconColor,
);

/// Radio buttons for [options], of which one can be chosen. The arrow keys
/// choose the next one.
///
/// ```dart
/// WinXpRadioGroup<String>(
///   options: const ['Day', 'Week', 'Month'],
///   groupValue: span,
///   labelOf: (value) => value,
///   onChanged: (value) => setState(() => span = value),
/// )
/// ```
///
/// {@category Choices}
class WinXpRadioGroup<T extends Object> extends StatelessWidget {
  /// Radio buttons for [options].
  const WinXpRadioGroup({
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
  /// [WinXpAccessText].
  final String Function(T value) labelOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; all of them when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final grid = WinXpGrid.of(context);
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
                  : WinXpTheme.isTouched(context)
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
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final layers = [style, theme.radioStyle];
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: winXpCursor(layers),
        groupRegistry: registry,
        enabled: enabled && registry != null,
        focusOnClick: true,
        builder: (context, radio, radioStates) {
          final states = {
            ...radioStates,
            if (radio.downPosition != null) WidgetState.pressed,
          };
          final look = WinXpStyleOf(layers, states);
          return Semantics(
            label: WinXpAccessWords.plain(label),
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
                  label: WinXpAccessText(label),
                  ring: true,
                  mark: _ring(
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

/// A radio button by itself. For several, use a [WinXpRadioGroup], in which the
/// arrow keys choose.
///
/// ```dart
/// WinXpRadio<String>(
///   value: 'week',
///   groupValue: span,
///   onChanged: (value) => setState(() => span = value!),
///   label: const Text('Week'),
/// )
/// ```
///
/// {@category Choices}
class WinXpRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const WinXpRadio({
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

  /// Its style, as in [WinXpRadioGroup.style].
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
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
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) {
          final look = WinXpStyleOf(layers, states);
          return _labelled(
            context,
            states: states,
            look: look,
            label: label,
            ring: true,
            mark: _ring(theme.colors, states, look, chosen: chosen),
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
