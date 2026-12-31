import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/lights.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// The surface of a checkbox or a radio button.
AuroraFace auroraMarkFace(
  AuroraPart part, {
  required bool on,
  required double radius,
}) {
  final c = part.colors;
  final lights = part.isError ? AuroraLights.danger : null;
  if (part.isPlain) {
    final fill = on && !part.isDisabled ? c.ink : c.well;
    return AuroraFace(
      fill: part.isOver ? Color.lerp(fill, on ? c.ground : c.ink, 0.12)! : fill,
      hairline: on && !part.isDisabled ? 0 : 0.26,
      radius: radius,
      edge: part.isError ? c.danger : null,
    );
  }
  return AuroraFace(
    fill: on ? c.lit : c.well,
    hairline: on ? 0.16 : 0.26,
    radius: radius,
    flare: on ? const AuroraFlare(width: 0.95, height: 16) : null,
    lights: lights,
    // What is wrong has a red line round it: light would read as on.
    edge: part.isError ? c.danger : null,
  );
}

/// The colour of the check mark or the dot on it.
Color auroraMarkInk(AuroraPart part) => part.isDisabled
    ? part.colors.inkOff
    : part.look.iconColor ??
          (part.isPlain ? part.colors.onInk : part.colors.ink);

// A mark that comes and goes with its box.
class _Mark extends StatelessWidget {
  const _Mark({required this.shown, required this.builder});

  final bool shown;
  final Widget Function(double opacity) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: shown ? 1 : 0),
    duration: RawMotionScope.of(context) == RawMotionMode.off
        ? Duration.zero
        : const Duration(milliseconds: 90),
    builder: (context, t, _) => t == 0 ? const SizedBox.shrink() : builder(t),
  );
}

// A radio's ring, with its dot when it is chosen.
Widget _radio(AuroraPart part, {required bool on}) => part.surface(
  auroraMarkFace(part, on: on, radius: 11),
  child: SizedBox.square(
    dimension: 22,
    child: Center(
      child: _Mark(
        shown: on,
        builder: (t) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: auroraMarkInk(part).withValues(alpha: t),
          ),
          child: const SizedBox.square(dimension: 8),
        ),
      ),
    ),
  ),
);

// A box, a ring or a switch with its [label] beside it: a press on the words
// reaches it, and lights it where the pointer is.
Widget _labelled(
  AuroraPart part,
  Widget? label,
  Widget control, {
  required double size,
}) {
  if (label == null) return AuroraPressable(child: control);
  final style = part.text(part.theme.textTheme.body, part.ink(part.colors.ink));
  return AuroraPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        Builder(
          builder: (context) {
            final line =
                MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                style.height!;
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: line),
              child: Center(widthFactor: 1, heightFactor: 1, child: control),
            );
          },
        ),
        const SizedBox(width: 11),
        Flexible(
          child: Builder(
            builder: (context) {
              final line =
                  MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                  style.height!;
              return Padding(
                padding: EdgeInsets.only(
                  top: line < size ? (size - line) / 2 : 0,
                ),
                child: auroraWords(label, style: style),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// A checkbox. With [tristate] it has a third value, null, for "some of them".
///
/// ```dart
/// AuroraCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class AuroraCheckbox extends StatelessWidget {
  /// A checkbox with the value [value].
  const AuroraCheckbox({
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

  /// Whether it is on; null is the third value of [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it can be null.
  final bool tristate;

  /// Whether it is marked as an error.
  final bool isError;

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [AuroraThemeData.checkboxStyle]: the light, the box, the
  /// check mark ([AuroraStyle.iconColor]), the text, the corners and the mouse
  /// cursor.
  final AuroraStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).checkboxStyle];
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
      mouseCursor: AuroraPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        return _labelled(
          part,
          label,
          size: 22,
          part.surface(
            auroraMarkFace(part, on: on, radius: 7),
            child: SizedBox.square(
              dimension: 22,
              child: Center(
                child: _Mark(
                  shown: on,
                  builder: (t) => AuroraIcon(
                    value == null ? AuroraIcons.remove : AuroraIcons.check,
                    size: 14,
                    weight: 2.4,
                    applyTextScaling: false,
                    color: auroraMarkInk(part).withValues(alpha: t),
                  ),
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
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A radio button, for one option of several. For a whole group with a label
/// and the arrow keys, use an [AuroraRadioGroup].
///
/// {@category Inputs}
class AuroraRadio<T> extends StatelessWidget {
  /// A radio button for [value], in a group whose value is [groupValue].
  const AuroraRadio({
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

  /// The option it stands for.
  final T value;

  /// The chosen option of the group.
  final T? groupValue;

  /// Called with [value] when pressed; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [AuroraThemeData.radioStyle]: the light, the circle, the
  /// dot ([AuroraStyle.iconColor]), the text and the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).radioStyle];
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
      mouseCursor: AuroraPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        return _labelled(part, label, size: 22, _radio(part, on: on));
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Several radio buttons with their labels, of which one is chosen. With a
/// keyboard, the arrow keys change it.
///
/// {@category Inputs}
class AuroraRadioGroup<T> extends StatelessWidget {
  /// Radio buttons for [options], with [groupValue] chosen.
  const AuroraRadioGroup({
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

  /// The options in their order.
  final List<T> options;

  /// The chosen option.
  final T? groupValue;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Called with the new option; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Builds an option in place of the text of [labelOf].
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T value)? isEnabled;

  /// Whether they are below each other or beside each other.
  final Axis direction;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader; null reads the [labelText].
  final String? semanticLabel;

  /// The style of the radio buttons, over [AuroraThemeData.radioStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: RawChipGroup(
          direction: direction,
          spacing: direction == Axis.vertical ? 12 : 22,
          children: [
            for (final option in options)
              _GroupRadio<T>(
                option: option,
                chosen: option == groupValue,
                enabled: change != null && (isEnabled?.call(option) ?? true),
                label:
                    itemBuilder?.call(context, option) ?? Text(labelOf(option)),
                style: style,
              ),
          ],
        ),
      ),
    );
    return auroraField(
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
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final AuroraStyle? style;

  @override
  State<_GroupRadio<T>> createState() => _GroupRadioState<T>();
}

class _GroupRadioState<T> extends State<_GroupRadio<T>> {
  final FocusNode _node = FocusNode();
  late final RawFocusShown _ring;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _node.addListener(_moved);
  }

  void _moved() => _ring.onFocusChange(_node.hasFocus);

  @override
  void dispose() {
    _node.removeListener(_moved);
    _ring.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, AuroraTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              AuroraPart.cursor(layers, enabled: widget.enabled) ??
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
          final part = AuroraPart(context, layers, {
            // The line for the keyboard alone, and a pointer's light at once,
            // also before the first click.
            ...radio.states.difference(const {
              WidgetState.hovered,
              WidgetState.focused,
            }),
            if (_over && widget.enabled) WidgetState.hovered,
            if (_ring.value) WidgetState.focused,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          });
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The ring, its words and the room between them take the press.
            child: MouseRegion(
              onEnter: (_) => setState(() => _over = true),
              onExit: (_) => setState(() => _over = false),
              hitTestBehavior: HitTestBehavior.opaque,
              child: _labelled(
                part,
                widget.label,
                size: 22,
                _radio(part, on: widget.chosen),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch, for a setting that changes at once.
///
/// {@category Inputs}
class AuroraSwitch extends StatelessWidget {
  /// A switch with the value [value].
  const AuroraSwitch({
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

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [AuroraThemeData.switchStyle]: the light, the track, the
  /// knob ([AuroraStyle.iconColor]), the text and the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).switchStyle];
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
      mouseCursor: AuroraPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        return _labelled(
          part,
          label,
          RawSwitchDrag(
            value: value,
            onChanged: change,
            builder: (context, thumb) => _track(context, part, thumb),
          ),
          size: 28,
        );
      },
    );
  }

  Widget _track(BuildContext context, AuroraPart part, RawSwitchThumb thumb) {
    final c = part.colors;
    final value = thumb.isOn;
    final solid = value && part.isPlain && !part.isDisabled;
    final AuroraFace face;
    if (solid) {
      face = AuroraFace(
        fill: part.isOver ? Color.lerp(c.ink, c.ground, 0.12)! : c.ink,
        hairline: 0,
        radius: 14,
      );
    } else {
      face = AuroraFace(
        fill: value
            ? (part.isPlain ? c.chosen : c.lit)
            : part.isPlain && part.isOver
            ? c.chosen
            : c.track,
        hairline: 0.10,
        radius: 14,
        flare: value && !part.isPlain
            ? const AuroraFlare(width: 0.95, height: 20)
            : null,
      );
    }
    final knob =
        part.look.iconColor ??
        (solid
            ? c.onInk
            : value
            ? c.ink
            : c.knob);
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    return part.surface(
      face,
      child: SizedBox(
        width: 46,
        height: 28,
        child: AnimatedAlign(
          duration: moves && !thumb.isHeld
              ? const Duration(milliseconds: 170)
              : Duration.zero,
          curve: Curves.easeOutCubic,
          alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AuroraSurface(
              face: AuroraFace(
                fill: knob,
                hairline: 0,
                radius: 10,
                reach: 0,
                opacity: part.isDisabled ? 0.5 : 1,
              ),
              child: const SizedBox.square(dimension: 20),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
