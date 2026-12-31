import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'list_group.dart';
import 'list_tile.dart';
import 'row_face.dart';
import 'row_place.dart';

/// The round check mark of a checkbox and a radio button.
class WeTick extends StatelessWidget {
  /// The check mark of [part].
  const WeTick({
    super.key,
    required this.part,
    required this.on,
    this.mixed = false,
  });

  /// The control it belongs to.
  final WePart part;

  /// Whether it is on.
  final bool on;

  /// Whether only some are on.
  final bool mixed;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final filled = on || mixed;
    return Opacity(
      opacity: part.isDisabled ? weOffShare : 1,
      child: CustomPaint(
        size: const Size.square(24),
        painter: _TickPainter(
          ground: filled ? part.look.backgroundColor ?? c.accent : null,
          ring: part.isError
              ? c.danger
              : filled
              ? null
              : part.look.sideColor ?? (part.isOver ? c.inkMuted : c.inkFaint),
          mark: part.look.iconColor ?? c.onAccent,
          mixed: mixed,
          focus: part.isFocused && !part.isDisabled ? c.ink : null,
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.ground,
    required this.ring,
    required this.mark,
    required this.mixed,
    required this.focus,
  });

  final Color? ground;
  final Color? ring;
  final Color mark;
  final bool mixed;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = Offset(12, 12);
    if (ground case final color?) {
      canvas.drawCircle(middle, 12, Paint()..color = color);
      final paint = Paint()..color = mark;
      if (mixed) {
        canvas.drawRRect(
          RRect.fromLTRBR(7, 11.33, 17, 12.67, const Radius.circular(0.3)),
          paint,
        );
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(9.7712, 16.2899)
            ..lineTo(6, 12.5187)
            ..lineTo(6.9428, 11.5759)
            ..lineTo(10.2426, 14.8757)
            ..lineTo(17.7851, 7.3333)
            ..lineTo(18.7279, 8.2761)
            ..lineTo(10.714, 16.2899)
            ..cubicTo(10.4537, 16.5503, 10.0316, 16.5503, 9.7712, 16.2899)
            ..close(),
          paint,
        );
      }
    }
    if (ring case final color?) {
      canvas.drawCircle(
        middle,
        11.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color,
      );
    }
    if (focus case final color?) {
      canvas.drawCircle(
        middle,
        15,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.ground != ground ||
      old.ring != ring ||
      old.mark != mark ||
      old.mixed != mixed ||
      old.focus != focus;
}

/// The check mark at the end of the selected row.
class WeChosenTick extends StatelessWidget {
  /// The check mark of [part].
  const WeChosenTick({super.key, required this.part, required this.on});

  /// The control it belongs to.
  final WePart part;

  /// Whether it is shown. Its space stays.
  final bool on;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: on
        ? Opacity(
            opacity: part.isDisabled ? weOffShare : 1,
            child: WeIcon(
              WeIcons.doneFilled,
              applyTextScaling: false,
              color: part.look.iconColor ?? part.colors.accent,
            ),
          )
        : null,
  );
}

// A control with its [label] beside it, before it or after it: a press on the
// words reaches it. As a row of a group it has the row's room and its ground.
Widget _labelled(
  BuildContext context,
  List<WeStyle?> layers,
  Set<WidgetState> states,
  Widget? label,
  Widget Function(WePart part) mark, {
  double size = 24,
  bool after = false,
}) {
  final part = WePart(context, layers, states);
  if (label == null) return WePressable(child: mark(part));
  if (WeRowPlace.maybeOf(context) != null) {
    // The row shows the pointer, the press and the focus.
    final control = mark(
      WePart(
        context,
        layers,
        states.difference(const {
          WidgetState.focused,
          WidgetState.hovered,
          WidgetState.pressed,
        }),
      ),
    );
    return WePressable(
      child: weRow(
        context,
        WePart(context, [WeTheme.of(context).listTileStyle], states),
        lead: after ? null : control,
        title: DefaultTextStyle.merge(
          style: (part.look.textStyle ?? const TextStyle()).copyWith(
            color: part.look.foregroundColor,
          ),
          child: label,
        ),
        end: after ? control : null,
      ),
    );
  }
  final style = part.text(
    part.type.body,
    part.look.foregroundColor ??
        (part.isDisabled ? part.colors.inkFaint : part.colors.ink),
  );
  double line(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
  // Beside the first line, whatever its height.
  final Widget control = Builder(
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: line(context)),
      child: Center(widthFactor: 1, heightFactor: 1, child: mark(part)),
    ),
  );
  final Widget words = Flexible(
    child: Builder(
      builder: (context) {
        final own = line(context);
        return Padding(
          padding: EdgeInsets.only(top: own < size ? (size - own) / 2 : 0),
          child: weWords(label, style: style),
        );
      },
    ),
  );
  return WePressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: after ? [words, control] : [control, words],
    ),
  );
}

/// A checkbox, with a label if you give one.
///
/// ```dart
/// WeCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class WeCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const WeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(tristate || value != null, 'null needs tristate');

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it can be partly checked too, with the value null.
  final bool tristate;

  /// Whether it has an error, which makes it red. In a [WeField] with an error
  /// it is red too.
  final bool isError;

  /// The label.
  final Widget? label;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.checkboxStyle]. `iconColor` is for the check
  /// mark.
  ///
  /// Uses only this, `backgroundColor`, `sideColor`, `foregroundColor`,
  /// `textStyle` and `mouseCursor`.
  final WeStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).checkboxStyle];
    final change = onChanged;
    final on = value != false;
    return RawButton(
      role: RawButtonRole.checkbox,
      onPressed: change == null ? null : () => change(_next),
      checked: value ?? false,
      mixed: tristate && value == null,
      selected: on,
      isError: isError || RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => _labelled(
        context,
        layers,
        states,
        label,
        (part) => WeTick(part: part, on: value ?? false, mixed: value == null),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// An option of which only one can be selected.
///
/// For a whole list of them, use a [WeRadioGroup].
///
/// {@category Inputs}
class WeRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const WeRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// The value it stands for.
  final T value;

  /// The selected value of the group.
  final T? groupValue;

  /// Called with [value] when pressed; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final Widget? label;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.radioStyle]. `iconColor` is for the check
  /// mark.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`. In a row of a list
  /// only `foregroundColor`, `textStyle`, `iconColor` and `mouseCursor` have an
  /// effect.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).radioStyle];
    final change = onChanged;
    final on = value == groupValue;
    return RawButton(
      role: RawButtonRole.radio,
      onPressed: change == null ? null : () => change(value),
      checked: on,
      selected: on,
      isError: RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final row = WeRowPlace.maybeOf(context) != null;
        final control = _labelled(
          context,
          layers,
          states,
          label,
          (part) => label == null
              ? WeTick(part: part, on: on)
              : WeChosenTick(part: part, on: on),
          after: true,
        );
        return label == null || row
            ? control
            : WePart(
                context,
                layers,
                states,
              ).surface(const WeFace(), child: control);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A list of options of which one can be selected.
///
/// The Tab key reaches the list once, and the arrow keys move inside it.
///
/// {@category Inputs}
class WeRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const WeRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The selected option; null for none.
  final T? groupValue;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Called with the new value; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Builds the label of an option, instead of [labelOf].
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Whether an option can be selected; all can when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// The style of the radio buttons, over [WeThemeData.radioStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final down = direction == Axis.vertical;
    final choices = [
      for (final option in options)
        _GroupRadio<T>(
          option: option,
          chosen: option == groupValue,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: itemBuilder?.call(context, option) ?? Text(labelOf(option)),
          row: down,
          style: style,
        ),
    ];
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: down
            ? WePanel(
                part: WePart(context, [
                  WeTheme.of(context).listGroupStyle,
                ], const {}),
                children: choices,
              )
            : WeRowPlace.none(
                child: RawChipGroup(spacing: 24, children: choices),
              ),
      ),
    );
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: group,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged));
  }
}

// One radio of the RadioGroup above it: the group moves the focus and the
// choice with the arrow keys.
class _GroupRadio<T> extends StatefulWidget {
  const _GroupRadio({
    required this.option,
    required this.chosen,
    required this.enabled,
    required this.label,
    required this.row,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final bool row;
  final WeStyle? style;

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
    final layers = [widget.style, WeTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              WePart.cursor(layers, enabled: widget.enabled) ??
              (widget.enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic),
        ),
        toggleable: false,
        focusNode: _node,
        autofocus: false,
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio) {
          final states = {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          };
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The tick, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: _labelled(
                context,
                layers,
                states,
                widget.label,
                (part) => widget.row
                    ? WeChosenTick(part: part, on: widget.chosen)
                    : WeTick(part: part, on: widget.chosen),
                after: widget.row,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch at [value], without its label.
Widget weSwitchFace(
  BuildContext context,
  WePart part, {
  required bool value,
  required ValueChanged<bool>? onChanged,
}) => RawSwitchDrag(
  value: value,
  onChanged: onChanged,
  builder: (context, thumb) => _switchFace(context, part, thumb),
);

Widget _switchFace(BuildContext context, WePart part, RawSwitchThumb thumb) {
  final value = thumb.isOn;
  final c = part.colors;
  final calm = rawReduceMotionOf(context);
  return Opacity(
    opacity: part.isDisabled ? 0.1 : 1,
    child: part.surface(
      WeFace(
        fill: value ? c.accent : c.line,
        veil: part.isPressed ? null : part.mask,
        radius: double.infinity,
      ),
      duration: calm ? Duration.zero : const Duration(milliseconds: 100),
      child: SizedBox(
        width: 52,
        height: 32,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: thumb.position),
          duration: calm || thumb.isHeld
              ? Duration.zero
              : const Duration(milliseconds: 350),
          // Past its place and back.
          curve: const Cubic(0.4, 0.4, 0.25, 1.35),
          builder: (context, at, knob) => Stack(
            children: [
              PositionedDirectional(top: 2, start: 2 + 20 * at, child: knob!),
            ],
          ),
          child: DecoratedBox(
            decoration: RawBoxDecoration(
              color: part.look.iconColor ?? const Color(0xFFFFFFFF),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  offset: Offset(0, 2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: const SizedBox.square(dimension: 28),
          ),
        ),
      ),
    ),
  );
}

/// A switch that is on or off.
///
/// For a switch in a list, use [WeListTile.toggle].
///
/// {@category Inputs}
class WeSwitch extends StatelessWidget {
  /// A switch.
  const WeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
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

  /// The label.
  final Widget? label;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.switchStyle]. `iconColor` is the handle.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).switchStyle];
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => _labelled(
        context,
        layers,
        states,
        label,
        (part) => weSwitchFace(context, part, value: value, onChanged: change),
        size: 32,
        after: true,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
