import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A row's words beside a control: the whole row one target. Not exported.
Widget _beside(
  BuildContext context,
  Set<WidgetState> states,
  Widget control,
  Widget? label,
  TextStyle? own,
) {
  if (label == null) return RawTapTargetPadding(child: control);
  final theme = HologramTheme.of(context);
  return ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 40),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(dimension: 40, child: Center(child: control)),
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

/// A checkbox: a small box of light, lit solid while checked, a dash while
/// mixed ([tristate] and a null [value]).
///
/// With a [label] the words stand beside it and the whole row is one target.
///
/// ```dart
/// HologramCheckbox(value: done, onChanged: (v) => setState(() => done = v!), label: const Text('Done'))
/// ```
///
/// {@category Parts}
class HologramCheckbox extends StatelessWidget {
  /// A checkbox of [value].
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

  /// Checked, unchecked, or (when [tristate]) null for mixed.
  final bool? value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether null (mixed) is one of its values.
  final bool tristate;

  /// Words beside it.
  final Widget? label;

  /// Whether it is in error: its light speaks in danger.
  final bool isError;

  /// What a screen reader says, when there are no [label] words.
  final String? semanticLabel;

  /// Its style over the theme's: `sideColor` (the light), `iconColor` (the
  /// tick), `textStyle` (the label's words).
  final RawStyle? style;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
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

/// A checkbox's box, drawn alone: for a part of an app's own that checks.
///
/// {@category Parts}
class HologramCheckIndicator extends StatelessWidget {
  /// The box for [value] in [states].
  const HologramCheckIndicator({
    super.key,
    required this.value,
    required this.states,
    this.color,
    this.markColor,
    this.size = 20,
  });

  /// Checked, unchecked, or null for mixed.
  final bool? value;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// The light's colour.
  final Color? color;

  /// The tick's colour.
  final Color? markColor;

  /// The box's side.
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
            : (c.isNight ? c.ink : c.onSolid));
    final motion = RawMotion.durationOf(
      theme.motion.toggle,
      mode: RawMotionScope.of(context),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      states: lit,
      color: color,
      radius: size * 0.26,
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: on ? 1 : 0),
          duration: motion,
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => CustomPaint(
            painter: _MarkPainter(t: t, mixed: value == null, color: mark),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.t, required this.mixed, required this.color});

  final double t;
  final bool mixed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final s = size.width;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.1 + 0.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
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
    final a = Offset(s * 0.27, s * 0.52);
    final b = Offset(s * 0.43, s * 0.68);
    final e = Offset(s * 0.74, s * 0.34);
    final first = (a - b).distance;
    final second = (e - b).distance;
    final along = (first + second) * t;
    final path = Path()..moveTo(a.dx, a.dy);
    if (along <= first) {
      final p = Offset.lerp(a, b, along / first)!;
      path.lineTo(p.dx, p.dy);
    } else {
      final p = Offset.lerp(b, e, (along - first) / second)!;
      path
        ..lineTo(b.dx, b.dy)
        ..lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.t != t || old.mixed != mixed || old.color != color;
}

/// One option of a [HologramRadioGroup].
///
/// {@category Parts}
@immutable
class HologramRadioOption<T> {
  /// An option of [value], said as [label].
  const HologramRadioOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it chooses.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Radios for one question: one Tab stop, arrows move the choice, as
/// Flutter's `RadioGroup` keeps them. A chosen radio is a ring of light with
/// a bright point at its centre.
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
  /// Radios of [options], [groupValue] chosen.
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

  /// The chosen value.
  final T? groupValue;

  /// Called with the value chosen; null disables them all.
  final ValueChanged<T>? onChanged;

  /// Down a column or along a row.
  final Axis direction;

  /// The question, for a screen reader.
  final String? semanticLabel;

  /// Whether the group is in error.
  final bool isError;

  /// The radios' style over the theme's.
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
    return MergeSemantics(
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
    );
  }
}

/// A radio's ring, drawn alone: lit with a bright centre while [states]
/// holds selected.
///
/// {@category Parts}
class HologramRadioIndicator extends StatelessWidget {
  /// The ring in [states].
  const HologramRadioIndicator({
    super.key,
    required this.states,
    this.color,
    this.markColor,
    this.size = 20,
  });

  /// The states it is drawn in; selected is chosen.
  final Set<WidgetState> states;

  /// The light's colour.
  final Color? color;

  /// The centre's colour.
  final Color? markColor;

  /// The ring's diameter.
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
            : (c.isNight ? c.ink : c.onSolid));
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      states: states,
      color: color,
      radius: size / 2,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: AnimatedScale(
            scale: on ? 1 : 0,
            duration: RawMotion.durationOf(
              theme.motion.toggle,
              mode: RawMotionScope.of(context),
            ),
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

/// A switch: a capsule of light with a knob that slides to the end and
/// lights the track while on.
///
/// ```dart
/// HologramSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), label: const Text('Reminders'))
/// ```
///
/// {@category Parts}
class HologramSwitch extends StatelessWidget {
  /// A switch of [value].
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

  /// On or off.
  final bool value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Words beside it.
  final Widget? label;

  /// What a screen reader says, when there are no [label] words.
  final String? semanticLabel;

  /// Its style over the theme's: `sideColor` (the light), `textStyle`.
  final RawStyle? style;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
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
        );
        if (label == null) return RawTapTargetPadding(child: indicator);
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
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

/// A switch's track and knob, drawn alone.
///
/// {@category Parts}
class HologramSwitchIndicator extends StatelessWidget {
  /// The switch for [value] in [states].
  const HologramSwitchIndicator({
    super.key,
    required this.value,
    required this.states,
    this.color,
  });

  /// On or off.
  final bool value;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// The light's colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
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
      radius: 13,
      child: SizedBox(
        width: 46,
        height: 26,
        child: AnimatedAlign(
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          duration: duration,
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
              radius: 9,
              child: const SizedBox.square(dimension: 18),
            ),
          ),
        ),
      ),
    );
  }
}
