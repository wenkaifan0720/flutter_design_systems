import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus.dart';

final PixelBitmap _check = PixelBitmap(const [
  '......#',
  '.....##',
  '#...##.',
  '##.##..',
  '.###...',
  '..#....',
]);

void _bevel(
  PixelCanvas canvas,
  PixelShape s,
  PixelRamp r,
  PixelRelief effects, {
  int dx = 0,
  int dy = 0,
  bool sunk = false,
}) {
  if (!effects.bevels) return;
  final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
  canvas.runs(light, sunk ? r.band : r.light, dx: dx, dy: dy);
  if (!sunk) canvas.runs(shade, r.shade, dx: dx, dy: dy);
}

/// A checkbox, with a label if you give one.
///
/// ```dart
/// PixelCheckbox(value: done, onChanged: (v) => setState(() => done = v!))
/// ```
///
/// {@category Choices}
class PixelCheckbox extends StatelessWidget {
  /// A checkbox.
  const PixelCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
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

  /// Whether it can be partly checked too, with the value null.
  final bool tristate;

  /// Whether it has an error. An error of a [PixelCheckboxGroup] or a
  /// [PixelField] around it counts too.
  final bool isError;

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

  /// Its style, over [PixelThemeData.checkboxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layers = [style, theme.checkboxStyle];
    return RawButton(
      role: RawButtonRole.checkbox,
      onPressed: change == null ? null : () => change(_next),
      checked: value ?? false,
      mixed: tristate && value == null,
      isError: isError || RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final hovered = states.contains(WidgetState.hovered);
        final pressed = states.contains(WidgetState.pressed);
        final error = states.contains(WidgetState.error);
        final on = value != false;
        final look = PixelStyleOf(layers, states);
        return _labelled(
          context,
          states,
          label,
          PixelPaint(
            size: (10, 10),
            painter: (canvas) {
              if (on && !disabled) {
                final s = PixelShape.box(10, 10, PixelCorners.small);
                final r = look.ramp(error ? c.danger : c.fill);
                final mark = look.glyph(r.onFace);
                canvas.shape(
                  s,
                  pressed
                      ? r.shade
                      : hovered
                      ? Color.lerp(r.face, r.light, 0.5)!
                      : r.face,
                );
                _bevel(canvas, s, r, look.relief(theme.relief), sunk: pressed);
                canvas.runs(s.outline(), r.edge);
                if (value == null) {
                  canvas.rect(2, 4, 6, 2, mark);
                } else {
                  canvas.bitmap(_check, 2, 2, mark);
                }
                return;
              }
              canvas.well(
                colors: c,
                effects: look.relief(theme.relief),
                corner: PixelCorners.small,
                hovered: hovered,
                disabled: disabled,
                error: error,
                fill: pressed ? c.well.band : null,
              );
              if (on) {
                if (value == null) {
                  canvas.rect(2, 4, 6, 2, c.textFaint);
                } else {
                  canvas.bitmap(_check, 2, 2, c.textFaint);
                }
              }
            },
          ),
        );
      },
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

/// A radio button.
///
/// For several, use a [PixelRadioGroup], in which the arrow keys choose.
///
/// ```dart
/// PixelRadio<String>(value: 'week', groupValue: span, onChanged: (v) => setState(() => span = v!))
/// ```
///
/// {@category Choices}
class PixelRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const PixelRadio({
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

  /// The selected value of the group.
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

  /// Its style, over [PixelThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final change = onChanged;
    final chosen = value == groupValue;
    final layers = [style, theme.radioStyle];
    return RawButton(
      role: RawButtonRole.radio,
      onPressed: change == null ? null : () => change(value),
      checked: chosen,
      isError: RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) => _labelled(
        context,
        states,
        label,
        _gem(context, states, chosen: chosen, layers: layers),
      ),
    );
  }
}

/// A switch, which is on or off.
///
/// ```dart
/// PixelSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v))
/// ```
///
/// {@category Choices}
class PixelSwitch extends StatelessWidget {
  /// A switch that is on when [value] is true.
  const PixelSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.switchStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final change = onChanged;
    final layers = [style, theme.switchStyle];
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) => RawTapTargetPadding(
        child: PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: RawSwitchDrag(
            value: value,
            onChanged: change,
            builder: (context, thumb) => PixelFrames(
              value: thumb.isOn,
              frames: 4,
              motion: theme.motion,
              heldAt: thumb.isHeld ? thumb.position : null,
              builder: (context, frame) =>
                  PixelSwitchFace(frame: frame, states: states, style: style),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch as it looks at one moment of its animation, for components of your
/// own.
///
/// {@category Choices}
class PixelSwitchFace extends StatelessWidget {
  /// A switch at [frame].
  const PixelSwitchFace({
    super.key,
    required this.frame,
    this.states = const {},
    this.style,
  });

  /// The moment, from 0 (off) to 4 (on).
  final int frame;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Its style, as in [PixelSwitch.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.switchStyle], states);
    final effects = look.relief(theme.relief);
    final disabled = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final on = frame >= 2;
    final fill = look.ramp(c.fill);
    const tw = 22, th = 12;
    return PixelPaint(
      size: (tw, th),
      painter: (canvas) {
        if (on && !disabled) {
          final s = PixelShape.box(tw, th, PixelCorners.large);
          canvas.shape(
            s,
            hovered ? Color.lerp(fill.face, fill.light, 0.5)! : fill.face,
          );
          if (effects.bevels) {
            final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
            canvas
              ..runs(light, fill.band)
              ..runs(shade, fill.light);
          }
          canvas.runs(s.outline(), fill.edge);
        } else {
          canvas.well(
            colors: c,
            effects: effects,
            corner: PixelCorners.large,
            hovered: hovered,
            disabled: disabled,
          );
        }
        const steps = [1, 4, 6, 9, 11];
        final x = steps[frame.clamp(0, 4)];
        final tx = canvas.rtl ? tw - x - 10 : x;
        final thumb = PixelShape.box(10, 10, PixelCorners.large);
        final r = c.surface;
        final face = disabled
            ? c.well.face
            : pressed
            ? r.shade
            : (c.isDark ? const Color(0xFFF4F4FF) : r.light);
        canvas.shape(thumb, face, dx: tx, dy: 1);
        if (effects.bevels && !disabled) {
          final (light, shade) = thumb.erode().bevel(rtl: canvas.rtl);
          canvas
            ..runs(light, const Color(0xFFFFFFFF), dx: tx, dy: 1)
            ..runs(
              shade,
              c.isDark ? const Color(0xFFB8BCE0) : c.well.band,
              dx: tx,
              dy: 1,
            );
        }
        canvas.runs(
          thumb.outline(),
          disabled ? c.textFaint : (on ? fill.edge : c.well.edge),
          dx: tx,
          dy: 1,
        );
      },
    );
  }
}

/// A chip that can be on or off, such as a filter. When it is on, it has a
/// check mark.
///
/// ```dart
/// PixelChip(label: const Text('Fiction'), selected: fiction, onSelected: (v) => setState(() => fiction = v))
/// ```
///
/// {@category Choices}
class PixelChip extends StatelessWidget {
  /// A chip with [label].
  const PixelChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value; null makes it a label that can't be pressed.
  final ValueChanged<bool>? onSelected;

  /// An icon before the label, shown while it is off.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.chipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `padding`, `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    final layers = [style, theme.chipStyle];
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final disabled = !enabled;
        final hovered = states.contains(WidgetState.hovered);
        final pressed = states.contains(WidgetState.pressed);
        final look = PixelStyleOf(layers, {
          ...states,
          if (selected) WidgetState.selected,
        });
        final r = look.ramp(selected ? c.fill : c.key);
        final ink = disabled ? c.textFaint : look.words(r.onFace);
        final glyphInk = disabled ? ink : look.glyph(ink);
        final grid = PixelGrid.of(context);
        final u = grid.unit;
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            pixelRoom(theme, (left: 6, top: 2, right: 6, bottom: 2));
        final glyph = icon;
        return RawTapTargetPadding(
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              painter: (canvas) {
                final s = PixelShape.box(
                  canvas.width,
                  canvas.height,
                  look.cornerSteps(PixelCorners.small, height: canvas.height),
                );
                if (disabled) {
                  canvas
                    ..shape(s, c.well.face)
                    ..ditherShape(s, c.background, 8)
                    ..runs(s.outline(), c.textFaint);
                  return;
                }
                canvas.shape(
                  s,
                  pressed
                      ? r.shade
                      : hovered
                      ? Color.lerp(r.face, r.light, 0.5)!
                      : r.face,
                );
                _bevel(canvas, s, r, look.relief(theme.relief), sunk: pressed);
                canvas.runs(s.outline(), r.edge);
              },
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  room.left * u,
                  room.top * u,
                  room.right * u,
                  room.bottom * u,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      PixelPaint(
                        size: (7, 6),
                        painter: (canvas) => canvas.bitmap(_check, 0, 0, ink),
                      ),
                      const PixelGapX(3),
                    ] else if (glyph != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(color: glyphInk),
                        child: glyph,
                      ),
                      const PixelGapX(3),
                    ],
                    Flexible(
                      child: pixelLabel(
                        label,
                        style: look.text(theme.textTheme.label),
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selected', value: selected, ifTrue: 'selected'),
    );
  }
}

// A radio's gem in [states]: a round well, and in it, when [chosen], a
// pixel gem in the fill colour (the danger colour in error).
Widget _gem(
  BuildContext context,
  Set<WidgetState> states, {
  required bool chosen,
  required List<PixelStyle?> layers,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final look = PixelStyleOf(layers, states);
  final disabled = states.contains(WidgetState.disabled);
  final error = states.contains(WidgetState.error);
  return PixelPaint(
    size: (10, 10),
    painter: (canvas) {
      canvas.well(
        colors: c,
        effects: look.relief(theme.relief),
        corner: PixelCorners.large,
        hovered: states.contains(WidgetState.hovered),
        disabled: disabled,
        error: error,
        fill: states.contains(WidgetState.pressed) ? c.well.band : null,
      );
      if (!chosen) return;
      final r = look.ramp(error ? c.danger : c.fill);
      canvas.shape(
        PixelShape.box(4, 4, PixelCorners.small),
        disabled ? c.textFaint : r.face,
        dx: 3,
        dy: 3,
      );
      if (!disabled && look.relief(theme.relief).bevels) {
        canvas
          ..startRect(4, 3, 1, 1, r.light)
          ..startRect(3, 4, 1, 1, r.light);
      }
    },
  );
}

// A choice's box (or gem) with its [label] beside it, the corner brackets
// round both when focused; the box alone when there is no label.
Widget _labelled(
  BuildContext context,
  Set<WidgetState> states,
  Widget? label,
  Widget box,
) {
  final shown = states.contains(WidgetState.focused);
  // A bare box takes a tap over the reach round it; a row with words over
  // the row, at least that tall.
  if (label == null) {
    return RawTapTargetPadding(
      child: PixelFocusMark(shown: shown, child: box),
    );
  }
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  return RawTapTargetPadding(
    alignment: AlignmentDirectional.centerStart,
    child: PixelFocusMark(
      shown: shown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pixelFirstLine(context, theme.textTheme.body, box),
          const PixelGapX(4),
          Flexible(
            child: pixelLabel(
              label,
              style: theme.textTheme.body,
              color: states.contains(WidgetState.disabled)
                  ? c.textFaint
                  : c.text,
              maxLines: null,
            ),
          ),
        ],
      ),
    ),
  );
}

/// A question with several checkboxes, and a label above them.
///
/// Put [PixelCheckbox]es with labels into it. An [errorText] marks every one of
/// them.
///
/// ```dart
/// PixelCheckboxGroup(legendText: 'Remind me', children: [PixelCheckbox(value: mail, onChanged: setMail, label: const Text('By mail'))])
/// ```
///
/// {@category Choices}
class PixelCheckboxGroup extends StatelessWidget {
  /// A group of [children].
  const PixelCheckboxGroup({
    super.key,
    required this.children,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  });

  /// The checkboxes.
  final List<Widget> children;

  /// The label above it.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether at least one must be checked. The label then has a mark.
  final bool required;

  /// Whether its label and its help text look enabled. Disable the checkboxes
  /// themselves.
  final bool enabled;

  @override
  Widget build(BuildContext context) => PixelField(
    labelText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    mergeSemantics: false,
    // 4 art pixels between the rows' words; their targets reach into it.
    // A column hands its rows no width of its own: each takes the group's,
    // so long words wrap in it.
    child: LayoutBuilder(
      builder: (context, box) => RawChipGroup(
        direction: Axis.vertical,
        spacing: PixelGrid.of(context).art(4),
        children: [
          for (final child in children)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth),
              child: child,
            ),
        ],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('legendText', legendText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// Radio buttons with labels, of which one can be chosen.
///
/// The Tab key goes to the chosen one, and the arrow keys choose another.
///
/// ```dart
/// PixelRadioGroup<String>(options: const ['Week', 'Month'], groupValue: span, labelOf: (s) => s, onChanged: (s) => setState(() => span = s))
/// ```
///
/// {@category Choices}
class PixelRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const PixelRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
    this.errorText,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen option; null for none.
  final T? groupValue;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Builds the label of an option, in place of the text from [labelOf]. A
  /// screen reader still reads that text.
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Whether an option can be chosen; all of them when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The error text under it; null when there is no error.
  ///
  /// Inside a [PixelField], give the error to the field instead.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final change = onChanged;
    final layers = [style, theme.radioStyle];
    final cursor = pixelPressCursor(layers);
    final rows = [
      for (final option in options)
        _GroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          cursor: cursor,
          builder: (context, states) => _labelled(
            context,
            states,
            itemBuilder?.call(context, option) ?? Text(labelOf(option)),
            _gem(
              context,
              states,
              chosen: states.contains(WidgetState.selected),
              layers: layers,
            ),
          ),
        ),
    ];
    // The spacing stands between the rows' words; their targets reach into
    // it.
    final laidOut = direction == Axis.vertical
        ? RawChipGroup(
            direction: Axis.vertical,
            spacing: grid.art(4),
            children: rows,
          )
        : RawChipGroup(
            spacing: grid.art(8),
            runSpacing: grid.art(4),
            children: rows,
          );
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (choice) {
        if (choice != null && choice != groupValue) change?.call(choice);
      },
      child: RawRadioGroupTraversal<T>(
        // The name joins the group's own node (Flutter's radio group's).
        child: semanticLabel == null
            ? laidOut
            : Semantics(label: semanticLabel, child: laidOut),
      ),
    );
    final error = errorText;
    if (error == null) return group;
    // The field writes the message and marks the choices inside it; each
    // choice keeps its own node.
    return PixelField(
      errorText: error,
      enabled: change != null,
      mergeSemantics: false,
      child: group,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// One radio of the RadioGroup above it: a RawRadio that takes the focus,
// the press, the group's keys and the radio's semantics (checked, one of a
// group), named [label], drawn by [builder] from its states, the whole row
// its target. Inside a field in error it draws the error and is heard as
// invalid.
class _GroupRadio<T> extends StatefulWidget {
  const _GroupRadio({
    super.key,
    required this.value,
    required this.enabled,
    required this.label,
    required this.cursor,
    required this.builder,
  });

  final T value;
  final bool enabled;
  final String label;
  final WidgetStateMouseCursor cursor;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<_GroupRadio<T>> createState() => _GroupRadioState<T>();
}

class _GroupRadioState<T> extends State<_GroupRadio<T>> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: widget.cursor,
        toggleable: false,
        focusNode: _node,
        autofocus: false,
        groupRegistry: registry,
        enabled: widget.enabled && registry != null,
        builder: (context, radio) => Semantics(
          label: widget.label,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            // The gem, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: widget.builder(context, {
                ...radio.states,
                if (radio.downPosition != null) WidgetState.pressed,
                if (wrong) WidgetState.error,
              }),
            ),
          ),
        ),
      ),
    );
  }
}
