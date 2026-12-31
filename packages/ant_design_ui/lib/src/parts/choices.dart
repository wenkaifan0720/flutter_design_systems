import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../surface/wave.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'spin.dart';

// The box of a check box, 14 or 16 wide with the words beside it.
double _box(AntPart part) => part.type.base.fontSize! >= 14 ? 16 : 14;

// The words of a control, not heard where it has a [name] in place of them.
Widget? _unsaid(Widget? words, String? name) =>
    words == null || name == null ? words : ExcludeSemantics(child: words);

/// The box of a checkbox with [value]; null is partly checked.
Widget antCheckFace(AntPart part, {required bool? value, AntWaveState? wave}) {
  final c = part.colors;
  final on = value ?? false;
  final tone = part.isError ? c.error : c.primary;
  if (part.isMobile) {
    return _phoneChoice(part, on: on, mixed: value == null);
  }
  final side = _box(part);
  final off = part.isDisabled;
  final face = AntFace(
    fill: off
        ? c.fillTertiary
        : on
        ? (part.isHovered ? tone.hover : tone.base)
        : c.container,
    line: off
        ? c.border
        : on
        ? null
        : part.isHovered || part.isError
        ? tone.base
        : c.border,
    radius: part.corners.sm,
  );
  final mark = part.iconInk(
    off
        ? c.textQuaternary
        : on
        ? c.onSolid
        : tone.base,
  );
  final box = part.surface(
    face,
    duration: antSlow,
    child: SizedBox.square(
      dimension: side,
      child: value == null
          ? Center(
              child: SizedBox.square(
                dimension: side / 2,
                child: ColoredBox(color: mark),
              ),
            )
          : _Growing(
              grown: on,
              builder: (scale) => CustomPaint(
                painter: _Tick(
                  scale: scale,
                  color: mark,
                  mirrored: part.direction == TextDirection.rtl,
                ),
              ),
            ),
    ),
  );
  return wave == null
      ? box
      : wave.round(color: tone.base, corners: part.cornersOf(face), child: box);
}

/// The ring of a radio button.
Widget antRadioFace(AntPart part, {required bool on, AntWaveState? wave}) {
  final c = part.colors;
  if (part.isMobile) return _phoneChoice(part, on: on, mixed: false);
  final tone = part.isError ? c.error : c.primary;
  final off = part.isDisabled;
  final face = AntFace(
    fill: off
        ? c.fillTertiary
        : on
        ? (part.isHovered ? tone.hover : tone.base)
        : c.container,
    line: off
        ? c.border
        : on
        ? null
        : part.isHovered || part.isError
        ? tone.base
        : c.border,
    radius: double.infinity,
  );
  final side = _box(part);
  final ring = part.surface(
    face,
    child: SizedBox.square(
      dimension: side,
      child: _Growing(
        grown: on,
        duration: antSlow,
        curve: antEaseInOutCirc,
        builder: (scale) => Center(
          child: Transform.scale(
            scale: scale,
            child: SizedBox.square(
              dimension: side - 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: part.iconInk(off ? c.textQuaternary : c.onSolid),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return wave == null
      ? ring
      : wave.round(
          color: tone.base,
          corners: part.cornersOf(face),
          child: ring,
        );
}

// A phone's box and ring are one thing: a circle of 22 with a tick.
Widget _phoneChoice(AntPart part, {required bool on, required bool mixed}) {
  final c = part.colors;
  final off = part.isDisabled;
  final tone = part.isError ? c.error : c.primary;
  return part.surface(
    AntFace(
      fill: off
          ? c.fillTertiary
          : on
          ? tone.base
          : c.container.withValues(alpha: mixed ? null : 0),
      line: off || !on ? (part.isError ? tone.base : c.textQuaternary) : null,
      radius: double.infinity,
    ),
    child: SizedBox.square(
      dimension: 22,
      child: Center(
        child: mixed
            ? SizedBox.square(
                dimension: 11,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: part.iconInk(off ? c.textQuaternary : tone.base),
                  ),
                ),
              )
            : on
            ? AntIcon(
                AntMarks.tick,
                size: 20,
                applyTextScaling: false,
                color: part.iconInk(off ? c.textQuaternary : c.onSolid),
              )
            : null,
      ),
    ),
  );
}

// A mark that comes past its size and back, and goes at once.
class _Growing extends StatelessWidget {
  const _Growing({
    required this.grown,
    required this.builder,
    this.duration,
    this.curve,
  });

  final bool grown;
  final Duration? duration;
  final Curve? curve;
  final Widget Function(double scale) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: grown ? 1 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : duration ?? (grown ? antSlow : antFast),
    // The box fills for a third of the time before its tick comes.
    curve:
        curve ??
        (grown
            ? const Interval(1 / 3, 1, curve: antEaseOutBack)
            : Curves.linear),
    builder: (context, scale, _) => builder(scale),
  );
}

// Two edges of a box 5 by 8, turned by an eighth.
class _Tick extends CustomPainter {
  const _Tick({
    required this.scale,
    required this.color,
    required this.mirrored,
  });

  final double scale;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (scale <= 0) return;
    final k = size.width / 14;
    final w = 5 * k, h = 8 * k;
    // Where a browser's transform leaves the middle of that box.
    final middle = Offset(
      size.width / 4 + w / 2 + (h - w) / 2 * math.sqrt1_2,
      size.width / 2 + h / 2 - (h + w) / 2 * math.sqrt1_2,
    );
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(math.pi / 4)
      ..scale(scale);
    final edges = Path()
      ..addPolygon([
        Offset(w / 2 - 2, -h / 2),
        Offset(w / 2, -h / 2),
        Offset(w / 2, h / 2),
        Offset(-w / 2, h / 2),
        Offset(-w / 2, h / 2 - 2),
        Offset(w / 2 - 2, h / 2 - 2),
      ], true);
    canvas
      ..drawPath(
        edges,
        Paint()..color = color.withValues(alpha: color.a * scale.clamp(0, 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Tick old) =>
      old.scale != scale || old.color != color || old.mirrored != mirrored;
}

/// [control] with its [label] beside it; a press on the label works too.
Widget antLabelled(AntPart part, Widget? label, Widget control) {
  if (label == null) return AntPressable(child: control);
  final phone = part.isMobile;
  final own = phone
      ? part.type.large.copyWith(height: 22 / 17)
      : part.type.base;
  final style = part.text(
    own,
    part.ink(phone ? part.colors.text : part.inkOwn),
  );
  final words = AntWords(style: style, child: label);
  return AntPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        SizedBox(
          height: MediaQuery.textScalerOf(part.context)
              .scale(own.fontSize! * own.height!),
          child: OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            minHeight: 0,
            maxHeight: double.infinity,
            child: control,
          ),
        ),
        Flexible(
          child: Padding(
            padding: phone
                ? const EdgeInsetsDirectional.only(start: 8)
                : EdgeInsets.symmetric(horizontal: part.metrics.xs),
            child: phone && part.isDisabled
                ? Opacity(opacity: antOffShare, child: words)
                : words,
          ),
        ),
      ],
    ),
  );
}

/// A checkbox, with a label if you give one.
///
/// With [tristate], null is a third value: partly checked.
///
/// ```dart
/// AntCheckbox(
///   value: billable,
///   label: const Text('Billable'),
///   onChanged: (value) => setState(() => billable = value!),
/// )
/// ```
///
/// {@category Inputs}
class AntCheckbox extends StatelessWidget {
  /// A checkbox.
  const AntCheckbox({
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

  /// Whether it has an error, which makes it red. In an [AntField] with an
  /// error it is red too.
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

  /// Its style, over [AntThemeData.checkboxStyle]. `iconColor` is for the check
  /// mark.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final AntStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).checkboxStyle];
    final change = onChanged;
    return AntWave(
      quick: true,
      builder: (context, wave) => RawButton(
        role: RawButtonRole.checkbox,
        onPressed: change == null
            ? null
            : () {
                if (_next ?? false) wave.play();
                change(_next);
              },
        checked: value ?? false,
        mixed: tristate && value == null,
        selected: value != false,
        isError: isError || RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states);
          return antLabelled(
            part,
            _unsaid(label, semanticLabel),
            antCheckFace(part, value: value, wave: wave),
          );
        },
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
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A radio button, with a label if you give one.
///
/// Usually an [AntRadioGroup] is better: it has the label of the question, and
/// the arrow keys move between its options.
///
/// {@category Inputs}
class AntRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const AntRadio({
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

  /// The value of this radio button.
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

  /// Its style, over [AntThemeData.radioStyle]. `iconColor` is for the dot.
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).radioStyle];
    final change = onChanged;
    final on = value == groupValue;
    return AntWave(
      quick: true,
      builder: (context, wave) => RawButton(
        role: RawButtonRole.radio,
        onPressed: change == null
            ? null
            : () {
                wave.play();
                change(value);
              },
        checked: on,
        selected: on,
        isError: RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states);
          return antLabelled(
            part,
            _unsaid(label, semanticLabel),
            antRadioFace(part, on: on, wave: wave),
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
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A question with radio buttons, of which one can be selected.
///
/// ```dart
/// AntRadioGroup<Repeat>(
///   labelText: 'Repeat',
///   options: Repeat.values,
///   labelOf: (value) => value.name,
///   groupValue: repeat,
///   onChanged: (value) => setState(() => repeat = value),
/// )
/// ```
///
/// {@category Inputs}
class AntRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const AntRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.horizontal,
    this.required = false,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  }) : _buttons = false,
       solid = false,
       size = null;

  /// A group with joined buttons instead of radio buttons. The selected one has
  /// a coloured border, or with [solid] a coloured background.
  const AntRadioGroup.buttons({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.solid = false,
    this.size,
    this.required = false,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  }) : _buttons = true,
       direction = Axis.horizontal;

  final bool _buttons;

  /// Whether the selected button has a coloured background.
  final bool solid;

  /// The size of the buttons; when null, that of the form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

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

  /// Whether the radio buttons are in a row or below each other.
  final Axis direction;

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

  /// The style of the options, over [AntThemeData.radioStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final part = AntPart(context, const [], const {});
    final own = AntFormScope.sizeOf(context, size);
    final choices = [
      for (final option in options)
        _GroupRadio<T>(
          option: option,
          chosen: option == groupValue,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: itemBuilder?.call(context, option) ?? Text(labelOf(option)),
          button: _buttons ? (own, solid) : null,
          style: style,
        ),
    ];
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: _buttons
            ? antJoined(
                [
                  // Where they do not fit, each gives way by its length.
                  for (final (i, choice) in choices.indexed)
                    Flexible(
                      flex: labelOf(options[i]).length + 4,
                      child: choice,
                    ),
                ],
                top: groupValue == null
                    ? null
                    : options.indexOf(groupValue as T),
              )
            : RawChipGroup(
                direction: direction,
                spacing: part.isMobile
                    ? (direction == Axis.vertical ? 8 : 16)
                    : part.metrics.xs,
                children: choices,
              ),
      ),
    );
    return antField(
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

// One radio of the RadioGroup above it: the group moves the focus and the
// choice with the arrow keys.
class _GroupRadio<T> extends StatefulWidget {
  const _GroupRadio({
    required this.option,
    required this.chosen,
    required this.enabled,
    required this.label,
    required this.button,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;

  // Its size and whether it is solid, where it is a button.
  final (AntSize, bool)? button;
  final AntStyle? style;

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
    final layers = [widget.style, AntTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: AntWave(
        quick: true,
        builder: (context, wave) => RawRadio<T>(
          value: widget.option,
          mouseCursor: WidgetStateMouseCursor.resolveWith(
            (_) => AntPart.cursor(layers, enabled: widget.enabled),
          ),
          toggleable: false,
          focusNode: _node,
          autofocus: false,
          groupRegistry: group,
          enabled: widget.enabled && group != null,
          builder: (context, radio) {
            final part = AntPart(context, layers, {
              // A ring for the keyboard alone, and a pointer's look at once,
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
            }, size: widget.button?.$1 ?? AntSize.middle);
            return Semantics(
              validationResult: wrong
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              // The ring, its words and the room between them take the press.
              child: MouseRegion(
                onEnter: (_) => setState(() => _over = true),
                onExit: (_) => setState(() => _over = false),
                hitTestBehavior: HitTestBehavior.opaque,
                child: Listener(
                  onPointerUp: widget.enabled ? (_) => wave.play() : null,
                  child: widget.button != null
                      ? _asButton(part, wave)
                      : antLabelled(
                          part,
                          widget.label,
                          antRadioFace(part, on: widget.chosen, wave: wave),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _asButton(AntPart part, AntWaveState wave) {
    final c = part.colors;
    final on = widget.chosen;
    final solid = on && widget.button!.$2;
    final tone = part.toneOf(c.primary);
    final face = AntJoint.faceOf(
      part,
      part.isDisabled
          ? AntFace(
              fill: on ? c.fill : c.fillTertiary,
              line: c.border,
              radius: part.radius,
            )
          : AntFace(
              fill: solid ? tone : c.container,
              line: on ? tone : c.border,
              radius: part.radius,
            ),
    );
    final Color ink;
    if (part.isDisabled) {
      ink = c.textQuaternary;
    } else if (solid) {
      ink = c.onSolid;
    } else {
      ink = on || part.isHovered || part.isPressed ? tone : c.text;
    }
    final line = part.em * part.words.height!;
    return AntPressable(
      child: wave.round(
        color: tone,
        corners: part.cornersOf(face),
        child: part.surface(
          face,
          curve: antEaseInOut,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: AntJoint.leastOf(context),
              minHeight: part.height,
            ),
            child: Padding(
              padding: part.padding(
                EdgeInsets.symmetric(
                  horizontal: switch (part.size) {
                    AntSize.small => part.metrics.xs,
                    _ => part.metrics.base,
                  },
                  vertical: (part.height - line).clamp(0, 99) / 2,
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: AntWords(
                  style: part.text(part.words, part.ink(ink)),
                  curve: antEaseInOut,
                  maxLines: 1,
                  child: widget.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch, for a setting that changes at once.
///
/// ```dart
/// AntSwitch(
///   value: reminds,
///   semanticLabel: 'Reminders',
///   onChanged: (value) => setState(() => reminds = value),
/// )
/// ```
///
/// {@category Inputs}
class AntSwitch extends StatelessWidget {
  /// A switch.
  const AntSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.checkedChild,
    this.uncheckedChild,
    this.size = AntSize.middle,
    this.loading = false,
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

  /// A short text or an icon in the switch while it is on.
  final Widget? checkedChild;

  /// A short text or an icon in the switch while it is off.
  final Widget? uncheckedChild;

  /// The size on a desktop: [AntSize.small], or the same for the other two.
  final AntSize size;

  /// Whether the change is still being saved. It then shows a spinner and can't
  /// be pressed.
  final bool loading;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.switchStyle]. `iconColor` is for the knob,
  /// `foregroundColor` for the text in it.
  ///
  /// Doesn't use `textStyle`, `iconSize`, `padding` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).switchStyle];
    final change = loading ? null : onChanged;
    return AntWave(
      builder: (context, wave) => RawButton(
        role: RawButtonRole.toggleSwitch,
        onPressed: change == null
            ? null
            : () {
                wave.play();
                change(!value);
              },
        checked: value,
        selected: value,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        semanticValue: loading
            ? RawWidgetsLocalizations.of(context).loadingLabel
            : null,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states, size: size);
          return AntPressable(
            child: RawSwitchDrag(
              value: value,
              onChanged: change == null
                  ? null
                  : (value) {
                      wave.play();
                      change(value);
                    },
              builder: (context, thumb) => part.isMobile
                  ? _phone(part, thumb)
                  : _track(part, wave, thumb),
            ),
          );
        },
      ),
    );
  }

  Widget _track(AntPart part, AntWaveState wave, RawSwitchThumb thumb) {
    final c = part.colors;
    final value = thumb.isOn;
    final small = size == AntSize.small;
    const pad = 2.0;
    final own = small
        ? part.metrics.controlHeight / 2
        : (part.type.base.fontSize! * part.type.base.height!).roundToDouble();
    final words = part.type.small.copyWith(color: part.ink(c.onSolid));
    // As high as its words where a reader has them large.
    final height = checkedChild == null && uncheckedChild == null
        ? own
        : math.max(
            own,
            MediaQuery.textScalerOf(part.context).scale(words.fontSize!) * 1.2,
          );
    final knob = height - pad * 2;
    final width = knob * 2 + pad * (small ? 2 : 4);
    Color ground({required bool on}) => on
        ? (part.isHovered ? c.primary.hover : c.primary.base)
        : (part.isHovered ? c.textTertiary : c.textQuaternary);
    final face = AntFace(
      fill: ground(on: value),
      radius: double.infinity,
    );
    final still = rawReduceMotionOf(part.context);
    // Both words take their room, so that it is as wide on as off.
    Widget inside(Widget words, {required bool shows}) => ExcludeSemantics(
      excluding: !shows,
      child: AnimatedOpacity(
        opacity: shows ? 1 : 0,
        duration: still ? Duration.zero : antMid,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: value ? knob / 2 : knob + pad * 3,
            end: value ? knob + pad * 3 : knob / 2,
          ),
          child: SizedBox(
            height: height,
            child: Center(widthFactor: 1, child: words),
          ),
        ),
      ),
    );
    final track = part.surface(
      face,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: width),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              // Without words an empty box: a Stack without one is as wide as the
              // page.
              if (checkedChild == null && uncheckedChild == null)
                const SizedBox()
              else
                DefaultTextStyle(
                  style: words,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: words.color,
                      size: words.fontSize,
                    ),
                    child: Stack(
                      children: [
                        if (checkedChild case final on?)
                          inside(on, shows: value),
                        if (uncheckedChild case final off?)
                          inside(off, shows: !value),
                      ],
                    ),
                  ),
                ),
              Positioned.fill(
                child: AnimatedPadding(
                  duration: still ? Duration.zero : antMid,
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(pad),
                  child: AnimatedAlign(
                    duration: still || thumb.isHeld ? Duration.zero : antMid,
                    curve: Curves.easeInOut,
                    alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
                    child: AnimatedContainer(
                      duration: still ? Duration.zero : antMid,
                      curve: Curves.easeInOut,
                      width:
                          (part.isPressed || thumb.isHeld) && !part.isDisabled
                          ? knob * 1.3
                          : knob,
                      height: knob,
                      decoration: RawBoxDecoration(
                        color: part.iconInk(const Color(0xFFFFFFFF)),
                        borderRadius: BorderRadius.circular(knob / 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 35, 11, 0.2),
                            offset: Offset(0, 2),
                            blurRadius: 2.6,
                          ),
                        ],
                      ),
                      child: loading
                          ? Center(
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: small ? 9 : 12,
                                  applyTextScaling: false,
                                  color: value
                                      ? c.primary.base
                                      : c.textTertiary,
                                ),
                                child: const AntLoadingIcon(),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // The wave has the colour the switch had when it was pressed.
    final whole = wave.round(
      color: ground(on: !value),
      corners: part.cornersOf(face),
      child: track,
    );
    return part.isDisabled ? Opacity(opacity: 0.65, child: whole) : whole;
  }

  // The phone's: white in a grey edge, which grows inwards until all is blue.
  Widget _phone(AntPart part, RawSwitchThumb thumb) {
    final c = part.colors;
    final value = thumb.isOn;
    final still = rawReduceMotionOf(part.context);
    final duration = still ? Duration.zero : antMid;
    final inside = value ? checkedChild : uncheckedChild;
    final track = part.surface(
      AntFace(fill: value ? c.primary.base : c.border, radius: double.infinity),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 51),
        child: SizedBox(
          height: 31,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedScale(
                    scale: value ? 0 : 1,
                    duration: duration,
                    curve: Curves.ease,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: c.container,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: value ? 8 : 34,
                  end: value ? 34 : 8,
                ),
                child: SizedBox(
                  height: 31,
                  child: inside == null
                      ? null
                      : Center(
                          widthFactor: 1,
                          child: DefaultTextStyle(
                            style: part.type.base.copyWith(
                              color: part.ink(
                                value ? c.onSolid : c.textTertiary,
                              ),
                            ),
                            child: inside,
                          ),
                        ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedAlign(
                    duration: thumb.isHeld ? Duration.zero : duration,
                    curve: Curves.ease,
                    alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
                    child: SizedBox.square(
                      dimension: 27,
                      child: DecoratedBox(
                        decoration: RawBoxDecoration(
                          shape: BoxShape.circle,
                          color: part.iconInk(const Color(0xFFFFFFFF)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.2),
                              blurRadius: 0.87,
                            ),
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.08),
                              offset: Offset(0, 2),
                              blurRadius: 9.1,
                            ),
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.1),
                              offset: Offset(-1, 2),
                              blurRadius: 0.87,
                            ),
                          ],
                        ),
                        child: loading
                            ? Center(
                                child: AntRing(
                                  size: 14,
                                  color: value
                                      ? c.primary.base
                                      : c.textTertiary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return antPale(part, track);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
