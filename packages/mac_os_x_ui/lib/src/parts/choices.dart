import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

// How large both are with a mouse.
const double _size = 14;

/// A box or a ring that [paint] draws in its numbers for a mouse, with [label]
/// beside it, in the middle of the first line of the label.
Widget _labelled(
  BuildContext context, {
  required RawStyleOf look,
  required void Function(MacOsXCanvas canvas, double scale, double opacity)
  paint,
  required Widget? label,
}) {
  final theme = MacOsXTheme.of(context);
  final words = theme.textTheme.body.merge(look.textStyle);
  final scale = macOsXScaleOf(context, words);
  final disabled = look.states.contains(WidgetState.disabled);
  final mark = MacOsXPaint(
    minSize: Size.square(_size * scale),
    painter: (canvas) => paint(canvas, scale, disabled ? .5 : 1),
  );
  if (label == null) return mark;
  final line = macOsXLineOf(context, words);
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4 * scale,
    children: [
      SizedBox(
        height: math.max(line, _size * scale),
        child: Center(widthFactor: 1, child: mark),
      ),
      Flexible(
        child: Padding(
          padding: EdgeInsets.only(
            top: math.max(0, (_size * scale - line) / 2),
          ),
          child: macOsXLabel(
            label,
            style: words,
            color: macOsXInk(
              look.foregroundColor ?? theme.colors.text,
              disabled: disabled,
            ),
            maxLines: null,
          ),
        ),
      ),
    ],
  );
}

void _paintCheckbox(
  MacOsXCanvas canvas,
  double scale,
  double opacity,
  MacOsXColors c,
  Set<WidgetState> states,
  bool? checked,
) {
  final size = canvas.size.width;
  final pressed = states.contains(WidgetState.pressed);
  canvas.gel(
    0,
    0,
    size,
    size,
    MacOsXGelLook(
      switch ((checked ?? true, pressed)) {
        (false, false) => MacOsXGels.box,
        (false, true) => MacOsXGels.boxPressed,
        (true, false) => MacOsXGels.boxOn,
        (true, true) => MacOsXGels.boxOnPressed,
      },
      opacity: opacity,
      scale: scale,
    ),
  );
  if (states.contains(WidgetState.focused)) {
    canvas.ring(
      0,
      0,
      size,
      size,
      MacOsXRing(c.focus, radius: 3 * scale, scale: scale),
    );
  }
  final ink = c.text.withValues(alpha: c.text.a * opacity);
  Offset at(double x, double y) => Offset(x, y) * (size / _size);
  switch (checked) {
    case true:
      // It isn't turned round, and reaches over the same side everywhere.
      canvas.upright(0, 0, size, () {
        canvas.fill(
          macOsXStroke([
            at(3.5, 4),
            at(6.7, 10),
            at(13.9, -2),
          ], 1.8 * size / _size),
          ink,
        );
      });
    case null:
      canvas.fill(Path()..addRect(at(3.5, 6) & Size(size / 2, size / 7)), ink);
    case false:
  }
}

void _paintRadio(
  MacOsXCanvas canvas,
  double scale,
  double opacity,
  MacOsXColors c,
  Set<WidgetState> states, {
  required bool chosen,
}) {
  final size = canvas.size.width;
  final pressed = states.contains(WidgetState.pressed);
  canvas.gel(
    0,
    0,
    size,
    size,
    MacOsXGelLook(
      switch ((chosen, pressed)) {
        (false, false) => MacOsXGels.radio,
        (false, true) => MacOsXGels.radioPressed,
        (true, false) => MacOsXGels.radioOn,
        (true, true) => MacOsXGels.radioOnPressed,
      },
      opacity: opacity,
      scale: scale,
    ),
  );
  if (states.contains(WidgetState.focused)) {
    canvas.ring(
      0,
      0,
      size,
      size,
      MacOsXRing(c.focus, radius: size / 2, scale: scale),
    );
  }
  if (!chosen) return;
  canvas.fill(
    Path()..addOval(
      Rect.fromCircle(
        center: const Offset(7, 6.5) * (size / _size),
        radius: 2.15 * size / _size,
      ),
    ),
    c.text.withValues(alpha: c.text.a * opacity),
  );
}

/// A checkbox, with a label if you give one.
///
/// ```dart
/// MacOsXCheckbox(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value!),
///   label: const Text('Show reminders'),
/// )
/// ```
///
/// {@category Choices}
class MacOsXCheckbox extends StatelessWidget {
  /// A checkbox.
  const MacOsXCheckbox({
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

  /// Its style, over [MacOsXThemeData.checkboxStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  bool? get _next => switch (value) {
    false => tristate ? null : true,
    true => false,
    null => true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final change = onChanged;
    final layers = [style, theme.checkboxStyle];
    return RawTapTargetPadding(
      alignment: label == null
          ? Alignment.center
          : AlignmentDirectional.centerStart,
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
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          return _labelled(
            context,
            look: look,
            label: label,
            paint: (canvas, scale, opacity) => _paintCheckbox(
              canvas,
              scale,
              opacity,
              theme.colors,
              states,
              value,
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

/// Radio buttons for [options], of which one can be chosen. The arrow keys
/// choose the next one.
///
/// ```dart
/// MacOsXRadioGroup<String>(
///   options: const ['Day', 'Week', 'Month'],
///   groupValue: span,
///   labelOf: (value) => value,
///   onChanged: (value) => setState(() => span = value),
/// )
/// ```
///
/// {@category Choices}
class MacOsXRadioGroup<T extends Object> extends StatelessWidget {
  /// Radio buttons for [options].
  const MacOsXRadioGroup({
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

  /// Its style, over [MacOsXThemeData.radioStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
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
            spacing: switch (direction) {
              Axis.vertical => MacOsXTheme.isTouched(context) ? 0 : 5,
              Axis.horizontal => 18,
            },
            runSpacing: 5,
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
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.radioStyle];
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: macOsXCursor(layers),
        groupRegistry: registry,
        enabled: enabled && registry != null,
        builder: (context, radio, radioStates) {
          final states = {
            ...radioStates,
            if (radio.downPosition != null) WidgetState.pressed,
          };
          final look = RawStyleOf(layers, states);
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
                  label: Text(label),
                  paint: (canvas, scale, opacity) => _paintRadio(
                    canvas,
                    scale,
                    opacity,
                    theme.colors,
                    states,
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

/// A radio button by itself. For several, use a [MacOsXRadioGroup], in which the
/// arrow keys choose.
///
/// ```dart
/// MacOsXRadio<String>(
///   value: 'week',
///   groupValue: span,
///   onChanged: (value) => setState(() => span = value!),
///   label: const Text('Week'),
/// )
/// ```
///
/// {@category Choices}
class MacOsXRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const MacOsXRadio({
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

  /// Its style, as in [MacOsXRadioGroup.style].
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final change = onChanged;
    final chosen = value == groupValue;
    final layers = [style, theme.radioStyle];
    return RawTapTargetPadding(
      alignment: label == null
          ? Alignment.center
          : AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.radio,
        onPressed: change == null ? null : () => change(value),
        checked: chosen,
        isError: RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          return _labelled(
            context,
            look: look,
            label: label,
            paint: (canvas, scale, opacity) => _paintRadio(
              canvas,
              scale,
              opacity,
              theme.colors,
              states,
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
