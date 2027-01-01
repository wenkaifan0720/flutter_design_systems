import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

// The colour of what is on, of the edge of what is off, and the ring of focus,
// alike for a box, a ring and a switch.
({Color on, Color edge}) _tones(SpectrumPart part, {required bool emphasized}) {
  final c = part.colors;
  if (part.isDisabled) return (on: c.gray[400], edge: c.gray[400]);
  final black = part.isActive ? c.heading : c.body;
  if (part.isError) {
    final red = part.step(c.negative, 900);
    return (on: red, edge: red);
  }
  return (on: emphasized ? part.step(c.accent, 900) : black, edge: black);
}

/// The box of a checkbox.
Widget spectrumCheckFace(
  SpectrumPart part, {
  required bool? value,
  required bool emphasized,
}) {
  final on = value != false;
  final tones = _tones(part, emphasized: emphasized);
  final mark = part.iconInk(part.colors.gray[25]);
  final (tick, dash) = switch (part.size) {
    SpectrumSize.xs || SpectrumSize.s => (
      (SpectrumMarks.checkmark50, 10.0),
      (SpectrumMarks.dash50, 8.0),
    ),
    SpectrumSize.m => (
      (SpectrumMarks.checkmark75, 10.0),
      (SpectrumMarks.dash75, 8.0),
    ),
    SpectrumSize.l => (
      (SpectrumMarks.checkmark100, 10.0),
      (SpectrumMarks.dash100, 10.0),
    ),
    SpectrumSize.xl => (
      (SpectrumMarks.checkmark200, 12.0),
      (SpectrumMarks.dash200, 12.0),
    ),
  };
  final (sign, wide) = value == null ? dash : tick;
  return part.surface(
    SpectrumFace(
      fill: on ? tones.on : part.colors.gray[25],
      line: on ? tones.on.withValues(alpha: 0) : tones.edge,
      lineWidth: 2,
      radius: SpectrumCorners.at(part.corners.box, part.size),
    ),
    child: SizedBox.square(
      dimension: part.box,
      child: _CheckSign(
        sign: on ? sign : null,
        width: part.px(wide),
        color: mark,
      ),
    ),
  );
}

// The sign in a checkbox. It grows as it comes and shrinks as it goes.
class _CheckSign extends StatefulWidget {
  const _CheckSign({
    required this.sign,
    required this.width,
    required this.color,
  });

  final SpectrumMarkData? sign;
  final double width;
  final Color color;

  @override
  State<_CheckSign> createState() => _CheckSignState();
}

class _CheckSignState extends State<_CheckSign> {
  // The last sign and its width, which stay while it goes.
  late SpectrumMarkData? _sign = widget.sign;
  late double _width = widget.width;

  @override
  void didUpdateWidget(_CheckSign old) {
    super.didUpdateWidget(old);
    if (widget.sign == null) return;
    _sign = widget.sign;
    _width = widget.width;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.sign == null ? 0 : 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 130),
    curve: Curves.easeInOut,
    builder: (context, shown, _) {
      final sign = _sign;
      if (sign == null || shown == 0) return const SizedBox.shrink();
      return Center(
        child: Transform.scale(
          scale: shown,
          child: IconTheme.merge(
            data: const IconThemeData(applyTextScaling: false),
            child: SpectrumMark(
              sign,
              width: _width,
              color: widget.color.withValues(alpha: widget.color.a * shown),
            ),
          ),
        ),
      );
    },
  );
}

/// The circle of a radio button.
Widget spectrumRadioFace(
  SpectrumPart part, {
  required bool on,
  required bool emphasized,
}) {
  final tones = _tones(part, emphasized: emphasized);
  final hole = part.iconInk(part.colors.gray[25]);
  final face = part.face(
    SpectrumFace(
      fill: hole,
      line: on ? part.look.backgroundColor ?? tones.on : tones.edge,
      // What is chosen leaves a hole of 4.
      lineWidth: on ? (part.box - 4) / 2 : 2,
      radius: double.infinity,
    ),
  );
  return SpectrumSink(
    pressed: part.isPressed && !part.isDisabled,
    child: SpectrumSurface(
      // The background of the style is the ring then, not the hole.
      face: on ? face.copyWith(fill: hole) : face,
      child: SizedBox.square(dimension: part.box),
    ),
  );
}

/// A switch without its label.
Widget spectrumSwitchFace(
  BuildContext context,
  SpectrumPart part, {
  required bool value,
  required ValueChanged<bool>? onChanged,
  required bool emphasized,
}) => RawSwitchDrag(
  value: value,
  onChanged: onChanged,
  builder: (context, thumb) =>
      _switchFace(context, part, thumb, emphasized: emphasized),
);

Widget _switchFace(
  BuildContext context,
  SpectrumPart part,
  RawSwitchThumb thumb, {
  required bool emphasized,
}) {
  final value = thumb.isOn;
  final tones = _tones(part, emphasized: emphasized);
  final width = part.em * 26 / 14;
  final height = part.box;
  // The knob is 8 smaller than the track, and 6 once it is on.
  final knob = value ? height - 6 : height - 8;
  final duration = rawReduceMotionOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 150);
  final room = height - 4;
  return part.surface(
    SpectrumFace(
      fill: value ? tones.on : part.colors.gray[25],
      line: value ? tones.on.withValues(alpha: 0) : tones.edge,
      lineWidth: 2,
      radius: double.infinity,
    ),
    sinks: false,
    child: SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AnimatedAlign(
          duration: thumb.isHeld ? Duration.zero : duration,
          curve: spectrumEase,
          alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
          child: SizedBox.square(
            dimension: room,
            child: SpectrumSink(
              pressed: (part.isPressed || thumb.isHeld) && !part.isDisabled,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: spectrumEase,
                  width: knob,
                  height: knob,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: part.iconInk(
                      value ? part.colors.gray[25] : tones.edge,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A checkbox, a radio button or a switch with its [label]. A press on the
/// label counts too.
Widget spectrumLabelled(SpectrumPart part, Widget? label, Widget control) {
  if (label == null) return SpectrumPressable(child: control);
  final style = part.text(part.words, part.ink(part.inkOwn));
  return SpectrumPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        Builder(
          builder: (context) => SizedBox(
            height: MediaQuery.textScalerOf(context).scale(part.line),
            child: OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              minHeight: 0,
              maxHeight: double.infinity,
              child: control,
            ),
          ),
        ),
        SizedBox(width: part.boxGap),
        Flexible(
          child: SpectrumWords(style: style, child: label),
        ),
      ],
    ),
  );
}

/// A checkbox, with a label if you give one.
///
/// ```dart
/// SpectrumCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumCheckbox extends StatelessWidget {
  /// A checkbox.
  const SpectrumCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.size,
    this.emphasized,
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

  /// Whether it has an error, which makes it red. In a [SpectrumField] with an
  /// error it is red too.
  final bool isError;

  /// The label.
  final Widget? label;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its form.
  final bool? emphasized;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.checkboxStyle]. `iconColor` is the
  /// check mark.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final SpectrumStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).checkboxStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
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
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumCheckFace(
            part,
            value: value,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A radio button. For a whole group with a label use a [SpectrumRadioGroup].
///
/// {@category Inputs}
class SpectrumRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const SpectrumRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.size,
    this.emphasized,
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

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its form.
  final bool? emphasized;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.radioStyle]. When it is selected,
  /// `backgroundColor` is the ring and `iconColor` the middle.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).radioStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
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
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumRadioFace(
            part,
            on: on,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
        );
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A question with radio buttons, of which one can be selected.
///
/// {@category Inputs}
class SpectrumRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const SpectrumRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.size,
    this.emphasized,
    this.required = false,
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

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its form.
  final bool? emphasized;

  /// Whether one must be selected. The label then has a mark.
  final bool required;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// The style of the radio buttons, over [SpectrumThemeData.radioStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: RawChipGroup(
          direction: direction,
          spacing: direction == Axis.vertical ? part.height - part.line : 16,
          children: [
            for (final option in options)
              SpectrumGroupChoice<T>(
                value: option,
                isChosen: option == groupValue,
                enabled: change != null && (isEnabled?.call(option) ?? true),
                layers: [style, SpectrumTheme.of(context).radioStyle],
                size: own,
                builder: (context, part) => spectrumLabelled(
                  part,
                  itemBuilder?.call(context, option) ?? Text(labelOf(option)),
                  spectrumRadioFace(
                    part,
                    on: part.isSelected,
                    emphasized: SpectrumFormScope.emphasizedOf(
                      context,
                      emphasized,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return spectrumField(
      size: own,
      group: true,
      required: required,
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

/// An option of a [RadioGroup], with its focus and its states.
class SpectrumGroupChoice<T> extends StatefulWidget {
  /// An option for [value].
  const SpectrumGroupChoice({
    super.key,
    required this.value,
    required this.isChosen,
    required this.enabled,
    required this.layers,
    required this.size,
    required this.builder,
  });

  /// The value it stands for.
  final T value;

  /// Whether it is selected, and whether it can be.
  final bool isChosen, enabled;

  /// The styles; the first one wins.
  final List<SpectrumStyle?> layers;

  /// The size.
  final SpectrumSize size;

  /// Builds the option for its states.
  final Widget Function(BuildContext context, SpectrumPart part) builder;

  @override
  State<SpectrumGroupChoice<T>> createState() => _SpectrumGroupChoiceState<T>();
}

class _SpectrumGroupChoiceState<T> extends State<SpectrumGroupChoice<T>> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) => SpectrumPart.cursor(widget.layers, enabled: widget.enabled),
        ),
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio, radioStates) => Semantics(
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          // All of it takes the press, the room between its pieces too.
          child: MouseRegion(
            onEnter: (_) => setState(() => _over = true),
            onExit: (_) => setState(() => _over = false),
            hitTestBehavior: HitTestBehavior.opaque,
            child: widget.builder(
              context,
              SpectrumPart(context, widget.layers, {
                // A pointer's look at once, also before the first click.
                ...radioStates.difference(const {WidgetState.hovered}),
                if (_over && widget.enabled) WidgetState.hovered,
                if (radio.downPosition != null) WidgetState.pressed,
                if (widget.isChosen) WidgetState.selected,
                if (wrong) WidgetState.error,
              }, size: widget.size),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch, with a label if you give one, for a setting that changes at once.
///
/// {@category Inputs}
class SpectrumSwitch extends StatelessWidget {
  /// A switch.
  const SpectrumSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.size,
    this.emphasized,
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

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its form.
  final bool? emphasized;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.switchStyle]. `iconColor` is the
  /// handle.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).switchStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumSwitchFace(
            context,
            part,
            value: value,
            onChanged: change,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
