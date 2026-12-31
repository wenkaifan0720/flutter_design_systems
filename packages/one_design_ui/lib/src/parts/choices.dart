import 'dart:math' as math;
import 'dart:ui' show PathMetric, SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show oneAccentFace;
import 'common.dart';
import 'field.dart';

/// The surface of a checkbox.
OneFace oneMarkFace(OnePart part, {required bool on}) {
  final c = part.colors;
  if (on) {
    return oneAccentFace(
      part,
      radius: 10,
      color: part.isError ? c.danger : null,
    );
  }
  final edge = part.isError ? c.danger : c.off;
  return OneFace(
    fill: c.card.withValues(alpha: 0),
    radius: 10,
    edge: part.isDisabled ? edge.withValues(alpha: 0.4) : edge,
    edgeWidth: part.isError ? 2 : 1.6,
  );
}

/// The box of a checkbox, with its check mark.
class OneMarkBox extends StatelessWidget {
  /// The box of [part].
  const OneMarkBox({
    super.key,
    required this.part,
    required this.on,
    this.mixed = false,
  });

  /// The checkbox.
  final OnePart part;

  /// Whether it is on, or [mixed].
  final bool on;

  /// Whether it has the third value, with a line in place of the check mark.
  final bool mixed;

  @override
  Widget build(BuildContext context) => OneHalo(
    part: part,
    shows: part.isPressed,
    child: _Turned(
      on: on,
      child: part.surface(
        oneMarkFace(part, on: on),
        washes: !part.isPressed,
        child: SizedBox.square(
          dimension: 20,
          child: Center(
            child: OneTick(
              shown: on,
              mixed: mixed,
              color: part.look.iconColor ?? part.onAccent,
            ),
          ),
        ),
      ),
    ),
  );
}

// A box or a ring that was just turned on or off: it begins smaller and grows
// back to its size.
class _Turned extends StatefulWidget {
  const _Turned({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Turned> createState() => _TurnedState();
}

class _TurnedState extends State<_Turned> with SingleTickerProviderStateMixin {
  late final AnimationController _grown = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(_Turned old) {
    super.didUpdateWidget(old);
    if (old.on == widget.on ||
        RawMotionScope.of(context) != RawMotionMode.full) {
      return;
    }
    _grown.value = 0;
    OneMotion.tick.drive(_grown, 1, mode: RawMotionMode.full);
  }

  @override
  void dispose() {
    _grown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: OneShown(_grown, _size), child: widget.child);

  static double _size(double t) => 0.8 + 0.2 * t;
}

/// A check mark that is drawn when it appears.
class OneTick extends StatefulWidget {
  /// A check mark in [color], [size] wide.
  const OneTick({
    super.key,
    required this.shown,
    required this.color,
    this.mixed = false,
    this.size = 20,
    this.weight = 1.75,
  });

  /// Whether it is shown.
  final bool shown;

  /// Whether it is a line.
  final bool mixed;

  /// Its colour.
  final Color color;

  /// Its width.
  final double size;

  /// The width of its line.
  final double weight;

  @override
  State<OneTick> createState() => _OneTickState();
}

class _OneTickState extends State<OneTick> with SingleTickerProviderStateMixin {
  late final AnimationController _drawn = AnimationController(
    vsync: this,
    value: widget.shown ? 1 : 0,
  );

  @override
  void didUpdateWidget(OneTick old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) {
      OneMotion.tick.drive(
        _drawn,
        widget.shown ? 1 : 0,
        mode: RawMotionScope.of(context),
        effects: true,
      );
    }
  }

  @override
  void dispose() {
    _drawn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(widget.size),
    painter: _TickPainter(_drawn, widget),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.drawn, this.tick) : super(repaint: drawn);

  final Animation<double> drawn;
  final OneTick tick;

  // In a box of 24, as the icons are.
  static final PathMetric _check =
      (Path()
            ..moveTo(6.2, 12.4)
            ..lineTo(10.1, 16.3)
            ..lineTo(17.8, 8.1))
          .computeMetrics()
          .first;
  static final PathMetric _bar =
      (Path()
            ..moveTo(7, 12)
            ..lineTo(17, 12))
          .computeMetrics()
          .first;

  @override
  void paint(Canvas canvas, Size size) {
    final t = drawn.value;
    if (t <= 0) return;
    final line = tick.mixed ? _bar : _check;
    final unit = size.width / 24;
    canvas
      ..save()
      ..scale(unit)
      ..drawPath(
        line.extractPath(0, line.length * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = tick.weight / unit
          ..color = tick.color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      tick.color != old.tick.color ||
      tick.mixed != old.tick.mixed ||
      tick.weight != old.tick.weight;
}

// A radio's mark: a ring that takes the accent, and a dot in it, when it is
// chosen.
Widget _ring(OnePart part, {required bool on}) {
  final c = part.colors;
  final ink = part.isError
      ? c.danger
      : on
      ? part.look.iconColor ?? part.accent
      : c.off;
  final own = part.isDisabled ? ink.withValues(alpha: 0.4) : ink;
  return OneHalo(
    part: part,
    shows: part.isPressed,
    child: _Turned(
      on: on,
      child: part.surface(
        OneFace(
          fill: c.card.withValues(alpha: 0),
          radius: 10,
          edge: own,
          edgeWidth: on || part.isError ? 2 : 1.6,
        ),
        washes: !part.isPressed,
        child: SizedBox.square(
          dimension: 20,
          child: Center(
            child: OneSprung(
              value: on ? 1 : 0,
              motion: OneMotion.knob,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: own),
                child: const SizedBox.square(dimension: 10),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// A box, a ring or a switch with its [label] beside it: a press on the words
// reaches it.
Widget _labelled(
  OnePart part,
  Widget? label,
  Widget control, {
  double size = 20,
}) {
  // In a wider place it keeps its own size.
  if (label == null) {
    return OnePressable(
      child: Center(widthFactor: 1, heightFactor: 1, child: control),
    );
  }
  final style = part.text(part.theme.textTheme.body, part.ink(part.colors.ink));
  return OnePressable(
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
        const SizedBox(width: 17),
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
                child: OneWords(style: style, child: label),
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
/// OneCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class OneCheckbox extends StatelessWidget {
  /// A checkbox with the value [value].
  const OneCheckbox({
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

  /// Its style, over [OneThemeData.checkboxStyle]: the box, the check mark
  /// ([OneStyle.iconColor]), the text, the corners and the mouse cursor.
  final OneStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).checkboxStyle];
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
      mouseCursor: OnePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        return _labelled(
          part,
          label,
          OneMarkBox(part: part, on: on, mixed: value == null),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// A radio button, for one option of several. For a whole group with a label
/// and the arrow keys, use a [OneRadioGroup].
///
/// {@category Inputs}
class OneRadio<T> extends StatelessWidget {
  /// A radio button for [value], in a group whose value is [groupValue].
  const OneRadio({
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

  /// Its style, over [OneThemeData.radioStyle]: the ring
  /// ([OneStyle.iconColor]), the text and the mouse cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).radioStyle];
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
      mouseCursor: OnePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        return _labelled(part, label, _ring(part, on: on));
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Several radio buttons with their labels, of which one is chosen. With a
/// keyboard, the arrow keys change it.
///
/// {@category Inputs}
class OneRadioGroup<T> extends StatelessWidget {
  /// Radio buttons for [options], with [groupValue] chosen.
  const OneRadioGroup({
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

  /// The style of the radio buttons, over [OneThemeData.radioStyle].
  final OneStyle? style;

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
          spacing: direction == Axis.vertical ? 16 : 24,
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
    return oneField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      isGroup: true,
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
  final OneStyle? style;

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
    final layers = [widget.style, OneTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              OnePart.cursor(layers, enabled: widget.enabled) ??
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
          final part = OnePart(context, layers, {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          });
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The mark, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: _labelled(
                part,
                widget.label,
                _ring(part, on: widget.chosen),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch. It can be pressed or dragged.
///
/// {@category Inputs}
class OneSwitch extends StatelessWidget {
  /// A switch with the value [value].
  const OneSwitch({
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

  /// Its style, over [OneThemeData.switchStyle]: the track, the knob
  /// ([OneStyle.iconColor]), the text and the mouse cursor.
  final OneStyle? style;

  // How far the knob goes.
  static const double _way = 12;

  // Let go, it is smaller at once, and has its size back as it lands.
  static double _size(double far) =>
      1 - 0.22 * math.min(1, far / 0.03) * math.min(1, (1 - far) / 0.4);

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).switchStyle];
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
      mouseCursor: OnePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        return _labelled(part, label, _track(part));
      },
    );
  }

  Widget _track(OnePart part) {
    final c = part.colors;
    final toEnd = part.direction == TextDirection.ltr ? 1.0 : -1.0;
    final off = part.isDisabled ? c.off.withValues(alpha: 0.4) : c.off;
    final knob = part.look.iconColor ?? c.knob;
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      builder: (context, thumb) => part.surface(
        value ? oneAccentFace(part) : OneFace(fill: off, radius: 100),
        washes: !part.isPressed,
        child: SizedBox(
          width: 32,
          height: 20,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 2),
              child: OneSprung(
                value: thumb.position,
                motion: thumb.isHeld ? RawMotion.none : OneMotion.knob,
                builder: (context, t, child) => Transform.translate(
                  offset: Offset(_way * t * toEnd, 0),
                  child: Transform.scale(
                    scale: thumb.isHeld
                        ? 1
                        : _size((value ? t : 1 - t).clamp(0.0, 1.0)),
                    child: child,
                  ),
                ),
                child: OneHalo(
                  part: part,
                  shows: thumb.isHeld,
                  // On the grey track of the dark look the knob has a ring.
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: knob,
                      border: c.isDark && !value
                          ? Border.all(
                              color: Color.lerp(c.off, knob, 0.28)!,
                              width: 2,
                              strokeAlign: BorderSide.strokeAlignOutside,
                            )
                          : null,
                    ),
                    child: const SizedBox.square(dimension: 16),
                  ),
                ),
              ),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
