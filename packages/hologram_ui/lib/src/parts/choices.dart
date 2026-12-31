import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/tick.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A control with a label beside it, which is part of the tap target. Not exported.
Widget _beside(
  BuildContext context,
  Set<WidgetState> states,
  Widget control,
  Widget? label,
  TextStyle? own,
) {
  if (label == null) {
    return RawTapTargetPadding(
      alignment: HologramControlPlace.of(context),
      child: control,
    );
  }
  final theme = HologramTheme.of(context);
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: theme.density.height(40)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: theme.density.height(40),
          child: Center(child: control),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: DefaultTextStyle(
            style: theme.textTheme.body
                .copyWith(color: hologramWords(theme, states, theme.colors.ink))
                .merge(own),
            child: label,
          ),
        ),
      ],
    ),
  );
}

/// A checkbox: filled with a tick, empty, or with a dash when [value] is null and [tristate] is on.
///
/// A tap on the [label] changes it too.
///
/// ```dart
/// HologramCheckbox(value: done, onChanged: (v) => setState(() => done = v!), label: const Text('Done'))
/// ```
///
/// {@category Parts}
class HologramCheckbox extends StatelessWidget {
  /// A checkbox with this [value].
  const HologramCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
    this.isError = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether it is ticked; null shows a dash, only with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether null is one of its values. A tap goes from empty to ticked, to the dash and back to empty.
  final bool tristate;

  /// The label beside it.
  final Widget? label;

  /// Whether it shows an error, in the danger colour.
  final bool isError;

  /// The name for a screen reader, when there is no [label].
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.checkboxStyle].
  ///
  /// Uses `sideColor` for the box, `iconColor` for the tick, `textStyle` for the label, and `mouseCursor`.
  final RawStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.checkboxStyle];
    final change = onChanged;
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: change == null ? null : () => change(_next),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: tristate && value == null,
      isError: isError || RawInputDecorator.isErrorOf(context),
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        return _beside(
          context,
          states,
          HologramCheckIndicator(
            value: value,
            states: states,
            color: look.sideColor,
            effects: look.effects,
            markColor: look.iconColor,
          ),
          label,
          look.textStyle,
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

/// The box of a checkbox alone, for a component of your own.
///
/// {@category Parts}
class HologramCheckIndicator extends StatelessWidget {
  /// The box for [value] in these [states].
  const HologramCheckIndicator({
    super.key,
    required this.value,
    required this.states,
    this.color,
    this.effects,
    this.markColor,
    this.size = 20,
  });

  /// Whether it is ticked; null shows a dash.
  final bool? value;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// The colour of the box; null uses the accent colour.
  final Color? color;

  /// Its effects, instead of the theme's.
  final HologramEffects? effects;

  /// The colour of the tick.
  final Color? markColor;

  /// The width and height of the box.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final on = value ?? true;
    final lit = {...states, if (value != false) WidgetState.selected};
    final mark =
        markColor ??
        (states.contains(WidgetState.disabled)
            ? c.inkFaint
            : (c.isDark ? c.ink : c.onSolid));
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      states: lit,
      color: color,
      effects: effects,
      // No rounder than its own, however round the controls are: a round box
      // would read as a radio.
      radius: math.min(size * 0.26, hologramCorner(theme, size * 0.26)),
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: on ? 1 : 0),
          duration: _markTime(context),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => CustomPaint(
            painter: _MarkPainter(t: t, mixed: value == null, color: mark),
          ),
        ),
      ),
    );
  }
}

// How long a tick is drawn, and a radio's point grows. With less motion the
// mark is there at once: the box or the ring lights up under it.
Duration _markTime(BuildContext context) =>
    RawMotionScope.of(context) == RawMotionMode.full
    ? RawMotion.durationOf(HologramTheme.of(context).motion.toggle)
    : Duration.zero;

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.t, required this.mixed, required this.color});

  final double t;
  final bool mixed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final s = size.width;
    final paint = hologramTickPaint(s, color);
    if (mixed) {
      final w = s * 0.28 * t;
      canvas.drawLine(
        Offset(s / 2 - w, s / 2),
        Offset(s / 2 + w, s / 2),
        paint,
      );
      return;
    }
    // The tick, drawn along its length as it checks.
    canvas.drawPath(hologramTickPath(s, t), paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.t != t || old.mixed != mixed || old.color != color;
}

/// An option of a [HologramRadioGroup].
///
/// {@category Parts}
@immutable
class HologramRadioOption<T> {
  /// An option for [value], with a [label].
  const HologramRadioOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value to choose.
  final T value;

  /// The text beside the radio button.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A group of radio buttons, of which one is chosen.
///
/// Tab goes to the group, and the arrow keys choose, as in Flutter's `RadioGroup`.
///
/// ```dart
/// HologramRadioGroup<String>(
///   options: const [HologramRadioOption(value: 'day', label: 'By day'), HologramRadioOption(value: 'week', label: 'By week')],
///   groupValue: span,
///   onChanged: (v) => setState(() => span = v),
/// )
/// ```
///
/// {@category Parts}
class HologramRadioGroup<T> extends StatelessWidget {
  /// A group of [options], with [groupValue] chosen.
  const HologramRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.onChanged,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.isError = false,
    this.style,
  });

  /// The options.
  final List<HologramRadioOption<T>> options;

  /// The chosen value; null for none.
  final T? groupValue;

  /// Called with the new value; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Whether the options are in a column or in a row.
  final Axis direction;

  /// The name of the group for a screen reader.
  final String? semanticLabel;

  /// Whether the group shows an error.
  final bool isError;

  /// The style of the radio buttons, over [HologramThemeData.radioStyle].
  ///
  /// Uses `sideColor` for the ring, `iconColor` for the dot, `textStyle` for the label, and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final rows = [
      for (final o in options)
        _GroupRadio<T>(
          key: ObjectKey(o.value),
          option: o,
          enabled: change != null && o.enabled,
          isError: isError,
          style: style,
        ),
    ];
    Widget group = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rows,
          )
        : Wrap(spacing: 12, children: rows);
    final label = semanticLabel;
    if (label != null) group = Semantics(label: label, child: group);
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (v) {
        if (v != null && v != groupValue) change?.call(v);
      },
      child: RawRadioGroupTraversal<T>(child: group),
    );
  }
}

class _GroupRadio<T> extends StatefulWidget {
  const _GroupRadio({
    super.key,
    required this.option,
    required this.enabled,
    required this.isError,
    required this.style,
  });

  final HologramRadioOption<T> option;
  final bool enabled;
  final bool isError;
  final RawStyle? style;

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
    final theme = HologramTheme.of(context);
    final registry = RadioGroup.maybeOf<T>(context);
    final wrong = widget.isError || RawInputDecorator.isErrorOf(context);
    final layers = [widget.style, theme.radioStyle];
    // Flutter's radio takes hover from its highlight mode, which a click
    // through the web's semantics leaves off: the pointer is read here.
    return HologramPointed(
      builder: (context, pointed) => MergeSemantics(
        child: RawRadio<T>(
          value: widget.option.value,
          mouseCursor: hologramCursor(layers),
          toggleable: false,
          focusNode: _node,
          autofocus: false,
          groupRegistry: registry,
          enabled: widget.enabled && registry != null,
          builder: (context, radio) {
            final states = {
              ...radio.states,
              if (pointed && widget.enabled && registry != null)
                WidgetState.hovered,
              if (radio.downPosition != null) WidgetState.pressed,
              if (wrong) WidgetState.error,
            };
            final look = RawStyleOf(layers, states);
            return Semantics(
              label: widget.option.label,
              validationResult: wrong
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: ExcludeSemantics(
                child: MetaData(
                  behavior: HitTestBehavior.opaque,
                  child: _beside(
                    context,
                    states,
                    HologramRadioIndicator(
                      states: states,
                      color: look.sideColor,
                      effects: look.effects,
                      markColor: look.iconColor,
                    ),
                    Text(widget.option.label),
                    look.textStyle,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The ring of a radio button alone, for a component of your own.
///
/// {@category Parts}
class HologramRadioIndicator extends StatelessWidget {
  /// The ring in these [states].
  const HologramRadioIndicator({
    super.key,
    required this.states,
    this.color,
    this.effects,
    this.markColor,
    this.size = 20,
  });

  /// The states it is drawn in; with [WidgetState.selected] it has a dot.
  final Set<WidgetState> states;

  /// The colour of the ring; null uses the accent colour.
  final Color? color;

  /// Its effects, instead of the theme's.
  final HologramEffects? effects;

  /// The colour of the dot.
  final Color? markColor;

  /// The width of the ring.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final on = states.contains(WidgetState.selected);
    final mark =
        markColor ??
        (states.contains(WidgetState.disabled)
            ? c.inkFaint
            : (c.isDark ? c.ink : c.onSolid));
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      states: states,
      color: color,
      effects: effects,
      radius: size / 2,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: AnimatedScale(
            scale: on ? 1 : 0,
            duration: _markTime(context),
            curve: Curves.easeOutCubic,
            child: Container(
              width: size * 0.4,
              height: size * 0.4,
              decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch, whose track lights up while it is on.
///
/// A tap on the [label] switches it too.
///
/// ```dart
/// HologramSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), label: const Text('Reminders'))
/// ```
///
/// {@category Parts}
class HologramSwitch extends StatelessWidget {
  /// A switch with this [value].
  const HologramSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label beside it.
  final Widget? label;

  /// The name for a screen reader, when there is no [label].
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.switchStyle].
  ///
  /// Uses `sideColor` for the track and the knob, `textStyle` for the label, and `mouseCursor`.
  final RawStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.switchStyle];
    final change = onChanged;
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        final indicator = HologramSwitchIndicator(
          value: value,
          states: states,
          color: look.sideColor,
          effects: look.effects,
          onChanged: change,
        );
        if (label == null) {
          return RawTapTargetPadding(
            alignment: HologramControlPlace.of(context),
            child: indicator,
          );
        }
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.density.height(40)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              const SizedBox(width: 12),
              Flexible(
                child: DefaultTextStyle(
                  style: theme.textTheme.body
                      .copyWith(
                        color: hologramWords(theme, states, theme.colors.ink),
                      )
                      .merge(look.textStyle),
                  child: label!,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'on'));
  }
}

/// The track and the knob of a switch alone, for a component of your own.
///
/// {@category Parts}
class HologramSwitchIndicator extends StatelessWidget {
  /// The switch for [value] in these [states].
  const HologramSwitchIndicator({
    super.key,
    required this.value,
    required this.states,
    this.color,
    this.effects,
    this.onChanged,
  });

  /// Whether it is on.
  final bool value;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// Its effects, instead of the theme's.
  final HologramEffects? effects;

  /// Called with the new value when a finger or a mouse pushes the knob to the
  /// other side. Null when it can't be pushed.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) =>
      RawSwitchDrag(value: value, onChanged: onChanged, builder: _build);

  Widget _build(BuildContext context, RawSwitchThumb thumb) {
    final value = thumb.isOn;
    final theme = HologramTheme.of(context);
    final lit = {...states, if (value) WidgetState.selected};
    // The knob takes the press; the track the rest.
    final trackStates = {...lit}..remove(WidgetState.pressed);
    final duration = RawMotion.durationOf(
      theme.motion.toggle,
      mode: RawMotionScope.of(context),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.track,
      states: trackStates,
      color: color,
      effects: effects,
      radius: 13,
      child: SizedBox(
        width: 46,
        height: 26,
        child: AnimatedAlign(
          alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
          duration: thumb.isHeld ? Duration.zero : duration,
          curve: Curves.easeOutCubic,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: HologramSurface(
              kind: HologramSurfaceKind.knob,
              states: {
                if (value) WidgetState.selected,
                if (states.contains(WidgetState.pressed)) WidgetState.pressed,
                if (states.contains(WidgetState.disabled)) WidgetState.disabled,
              },
              color: color,
              effects: effects,
              radius: 9,
              child: const SizedBox.square(dimension: 18),
            ),
          ),
        ),
      ),
    );
  }
}
