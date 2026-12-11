/// Studio's choices: [StudioCheckbox] (a latching square key whose check
/// lights), [StudioCheckRow] (a checkbox and its text as one target),
/// [StudioRadio] (a round latching key with a lamp), [StudioRadioGroup]
/// (radios and their text, one choice, one Tab stop), [StudioSwitch]
/// (a slide toggle whose slot lights behind its cap) and
/// [StudioSegmentedButton] (a bank of latching keys in a recess).
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/control_light.dart';
import 'parts/corners.dart';
import 'parts/field_frame.dart';

import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'pointer_light.dart';

/// A checkbox: a small square key that latches in when checked, its check
/// lit in the indicator light. A press sinks it; letting go latches it in or
/// lets it out.
///
/// A null [onChanged] disables it. [isError] lights its edge in the danger
/// colour. Its tap target is the platform's minimum round its 24 px key; with
/// text beside it, use a [StudioCheckRow], whose whole row is the target.
///
/// Reads [style]'s `fill` and `foreground` (the check's light), then
/// [StudioComponentThemes.checkbox].
///
/// ```dart
/// StudioCheckbox(value: explicit, onChanged: (v) => setState(() => explicit = v), semanticLabel: 'Explicit')
/// ```
class StudioCheckbox extends StatelessWidget {
  /// A checkbox showing [value].
  const StudioCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.isError = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mixed = false,
  });

  /// Whether it is checked.
  final bool value;

  /// Whether it shows mixed instead of [value]: the key latched in with a
  /// lit dash, heard as mixed. A "Select all" over a set some of whose boxes
  /// are checked shows it; a press then hands [onChanged] `!value`.
  final bool mixed;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether what it answers is wrong.
  final bool isError;

  /// What a screen reader calls it, when no row names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.checkbox].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The key's side.
  static const double size = 24;

  @override
  Widget build(BuildContext context) {
    // Its own error, or the field's round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      // A checkbox, not a button, as Flutter's Checkbox reads.
      role: RawButtonRole.checkbox,
      checked: value && !mixed,
      mixed: mixed,
      isError: wrong,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => RawTapTargetPadding(
        minSize: studioMinTapTargetSize(
          context,
          RawStyleOf([
            style,
            StudioTheme.of(context).components.checkbox,
          ], states).tapTargetSize,
        ),
        child: _CheckKey(
          value: value,
          mixed: mixed,
          isError: wrong,
          style: style,
          states: states,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'checked'))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// A checkbox's key in [states]: [StudioCheckbox]'s, and [StudioCheckRow]'s,
// whose whole row is the one target.
class _CheckKey extends StatelessWidget {
  const _CheckKey({
    required bool value,
    this.mixed = false,
    required this.isError,
    required this.style,
    required this.states,
  }) : value = value || mixed;

  // Latched: checked, or mixed (a dash in the check's place).
  final bool value;
  final bool mixed;
  final bool isError;
  final StudioStyle? style;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    const size = StudioCheckbox.size;
    final layered = RawStyleOf(
      [style, theme.components.checkbox],
      {
        ...states,
        if (value) WidgetState.selected,
        if (isError) WidgetState.error,
      },
    );
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final cue = studioControlLight(states);
    final face = layered.on(
      c.keyDecoration
          .copyWith(
            radius: theme.radiusSmall,
            travel: value || pressed ? 1 : 0,
            fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
            presence: disabled ? studioUnpowered : 1,
            edge: isError ? c.danger : c.indicator.withValues(alpha: cue),
            focus: isError && states.contains(WidgetState.focused)
                ? c.focusRing
                : c.focusRing.withValues(alpha: 0),
          )
          .backlitIf(
            c,
            value && !disabled,
            focused: states.contains(WidgetState.focused),
          )
          // Checked by day its edge is backlit; in error it stays the danger
          // light.
          .copyWith(edge: isError ? c.danger : null),
    );
    final light = layered.foregroundColor ?? c.litLegend;
    // A style's size is the key's; the check scales with it.
    return SizedBox.fromSize(
      size: layered.box(Size.zero).constrain(const Size.square(size)),
      child: AnimatedStudioSurface(
        style: layered,
        states: states,
        decoration: face,
        child: _Glyph(
          on: value,
          painter: (t) => _CheckPainter(
            t: t,
            mixed: mixed,
            lit: disabled
                ? c.disabled
                : Color.lerp(
                    light,
                    Color.lerp(c.indicator, const Color(0xFFFFFFFF), 0.5),
                    cue,
                  )!,
            unlit: c.onKey.withValues(alpha: 0),
          ),
        ),
      ),
    );
  }
}

/// A checkbox and its text as one target and one spoken control: a press
/// anywhere on the row latches the key in or out, and keyboard focus lights
/// the key's own edge. [note] stands under the text. A null [onChanged]
/// disables it; [isError] lights the key's edge in the danger colour.
///
/// Reads [style] as [StudioCheckbox] does.
///
/// ```dart
/// StudioCheckRow(label: Text('Done'), value: done, onChanged: (v) => setState(() => done = v))
/// ```
class StudioCheckRow extends StatelessWidget {
  /// A row checking [label].
  const StudioCheckRow({
    super.key,
    required this.label,
    this.note,
    required this.value,
    required this.onChanged,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mixed = false,
  });

  /// What it checks.
  final Widget label;

  /// Whether the key shows mixed instead of [value], as
  /// [StudioCheckbox.mixed].
  final bool mixed;

  /// A line under [label]; none when null.
  final Widget? note;

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether what it answers is wrong.
  final bool isError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The key's style, over [StudioComponentThemes.checkbox].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final off = onChanged == null;
    // Its own error, or the field's round it.
    final isError = this.isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: off ? null : () => onChanged!(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.checkbox,
      checked: value && !mixed,
      mixed: mixed,
      isError: isError,
      semanticLabel: note == null
          ? studioPlainText(label)
          : '${studioPlainText(label) ?? ''}, ${studioPlainText(note) ?? ''}',
      excludeSemantics: true,
      builder: (context, states, _) {
        // The row's padding and words take the checkbox's style.
        final layered = RawStyleOf(
          [style, theme.components.checkbox],
          {
            ...states,
            if (value) WidgetState.selected,
            if (isError) WidgetState.error,
          },
        );
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.controlHeight),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(vertical: StudioSpacing.small),
            child: Row(
              children: [
                _CheckKey(
                  value: value,
                  mixed: mixed,
                  isError: isError,
                  style: style,
                  states: states,
                ),
                const SizedBox(width: StudioSpacing.medium),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StudioSlotText(
                        label,
                        style: layered.text(
                          theme.textTheme.label.copyWith(
                            color: off ? c.disabled : c.legend,
                          ),
                        ),
                      ),
                      if (note != null)
                        StudioSlotText(
                          note!,
                          style: theme.textTheme.secondary.copyWith(
                            color: off ? c.disabled : c.legendMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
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
      ..add(StringProperty('label', studioPlainText(label)))
      ..add(FlagProperty('value', value: value, ifTrue: 'checked'))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// A glyph that lights up and goes dark on the lamp's spring.
class _Glyph extends StatefulWidget {
  const _Glyph({required this.on, required this.painter});

  final bool on;
  final CustomPainter Function(double t) painter;

  @override
  State<_Glyph> createState() => _GlyphState();
}

class _GlyphState extends State<_Glyph> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: widget.on ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Glyph old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) {
      _t.springTo(
        widget.on ? 1 : 0,
        RawMotionPolicy.of(context).effects(
          dampingRatio: StudioTheme.of(context).motion.lamp.dampingRatio,
          stiffness: StudioTheme.of(context).motion.lamp.stiffness,
        ),
      );
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, _) => CustomPaint(
      size: Size.infinite,
      painter: widget.painter(_t.value.clamp(0.0, 1.0)),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.t,
    required this.lit,
    required this.unlit,
    this.mixed = false,
  });

  final double t;
  final Color lit;
  final Color unlit;

  // A dash across the middle in the check's place.
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final o = Offset((size.width - s) / 2, (size.height - s) / 2);
    final path = mixed
        ? (Path()
            ..moveTo(o.dx + s * 0.3, o.dy + s * 0.5)
            ..lineTo(o.dx + s * 0.7, o.dy + s * 0.5))
        : (Path()
            ..moveTo(o.dx + s * 0.27, o.dy + s * 0.52)
            ..lineTo(o.dx + s * 0.43, o.dy + s * 0.67)
            ..lineTo(o.dx + s * 0.74, o.dy + s * 0.35));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Unlit, the cap is blank; lit, the check glows.
    canvas.drawPath(path, stroke..color = Color.lerp(unlit, lit, t)!);
    if (t > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = lit.withValues(alpha: 0.28 * t)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.t != t || old.lit != lit || old.unlit != unlit || old.mixed != mixed;
}

/// A radio button: a round key that latches in when chosen, its lamp lit.
/// Choosing another in the group lets it out.
///
/// [groupValue] is the group's choice; it is chosen when that is [value].
/// A null [onChanged] disables it.
///
/// Reads [style]'s `fill` and `foreground` (the lamp's light), then
/// [StudioComponentThemes.radio].
///
/// ```dart
/// StudioRadio<String>(value: 'mp3', groupValue: format, onChanged: (v) => setState(() => format = v), semanticLabel: 'MP3')
/// ```
class StudioRadio<T> extends StatelessWidget {
  /// A radio for [value] in a group showing [groupValue].
  const StudioRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isError = false,
  });

  /// What choosing it sets.
  final T value;

  /// The group's choice.
  final T? groupValue;

  /// Called with [value] when it is chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls it, when no row names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.radio].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// Whether the choice is wrong: the key takes the danger light on its edge, as a checkbox's `isError` lights its
  /// box, and a screen reader hears it as invalid. A radio inside a [StudioFormField] in error shows it too.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final chosen = value == groupValue;
    // Its own error, or the error of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged!(value),
      focusNode: focusNode,
      autofocus: autofocus,
      // A radio, not a button, as Flutter's Radio reads.
      role: RawButtonRole.radio,
      checked: chosen,
      isError: wrong,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => RawTapTargetPadding(
        minSize: studioMinTapTargetSize(
          context,
          RawStyleOf([
            style,
            StudioTheme.of(context).components.radio,
          ], states).tapTargetSize,
        ),
        child: _RadioKey(
          chosen: chosen,
          style: style,
          states: states,
          error: wrong,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('isError', value: isError, ifTrue: 'isError'));
  }
}

// A radio's round key in [states]: [StudioRadio]'s, and each of
// [StudioRadioGroup]'s rows'.
class _RadioKey extends StatelessWidget {
  const _RadioKey({
    required this.chosen,
    required this.style,
    required this.states,
    this.error = false,
  });

  final bool chosen;
  final bool error;
  final StudioStyle? style;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.components.radio],
      {...states, if (chosen) WidgetState.selected},
    );
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    // A style's size is the key's, round at any size.
    final drawn = layered
        .box(Size.zero)
        .constrain(const Size.square(StudioCheckbox.size));
    final face = layered.on(
      c.keyDecoration
          .copyWith(
            radius: drawn.shortestSide / 2,
            travel: chosen || pressed ? 1 : 0,
            fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
            presence: disabled ? studioUnpowered : 1,
            // Its edge warms under a pointer and lights with the keyboard on it, as a checkbox's does; in
            // error it is the danger light, the keyboard's lying inside it.
            edge: error
                ? c.danger
                : chosen && !disabled
                ? studioLitFocus(c, states, lit: true)
                : c.indicator.withValues(alpha: studioControlLight(states)),
            focus: error && states.contains(WidgetState.focused)
                ? c.focusRing
                : c.focusRing.withValues(alpha: 0),
          )
          .backlitIf(
            c,
            chosen && !disabled,
            focused: states.contains(WidgetState.focused),
          )
          // Chosen by day its edge is backlit; in error it stays the danger light.
          .copyWith(edge: error ? c.danger : null),
    );
    return SizedBox.fromSize(
      size: drawn,
      child: AnimatedStudioSurface(
        style: layered,
        states: states,
        decoration: face,
        child: Center(
          child: StudioControlLamp(
            on: chosen && !disabled,
            color: layered.foregroundColor,
            states: states,
          ),
        ),
      ),
    );
  }
}

/// Radios and their text, one choice of [options]: each row a round key
/// that latches in when chosen, its lamp lit, beside its text, the whole
/// row one target. Tab reaches the group once, at its choice (the first
/// choice that can be made, while none is or the chosen one is turned off);
/// the arrows choose the next or the previous (mirrored right to left) and
/// wrap, as Flutter's RadioGroup does, and Home and End choose its ends; a
/// screen reader hears a radio group of radios. A null [onChanged] disables
/// it.
///
/// Built on Flutter's RadioGroup, each row a RawRadio, with ui_core's
/// RawRadioGroupTraversal inside the group. Reads [style] as [StudioRadio]
/// does.
///
/// ```dart
/// StudioRadioGroup<String>(options: const ['mp3', 'aac', 'wav'], value: format, labelOf: (f) => f.toUpperCase(), onChanged: (f) => setState(() => format = f))
/// ```
class StudioRadioGroup<T> extends StatelessWidget {
  /// A group of [options], [value] chosen.
  const StudioRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.secondaryOf,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.errorText,
    this.error,
    this.style,
  });

  /// The choices, in order.
  final List<T> options;

  /// The one chosen; none when null.
  final T? value;

  /// The text beside a choice's key, which a screen reader says too.
  final String Function(T value) labelOf;

  /// What shows after a choice's text, as `RadioListTile.secondary` does
  /// (a palette's swatches); null or a null return shows nothing. It only
  /// shows: a screen reader hears the text.
  final Widget? Function(T value)? secondaryOf;

  /// Called with the choice the reader makes; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be made; null: all can.
  final bool Function(T value)? isEnabled;

  /// Which way the rows run, and which arrows move along them: a column
  /// by default.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// What is wrong, under the group beside a lit lamp, as under a text
  /// field; every key's edge lights in the danger colour and each radio is
  /// heard as invalid. Empty marks the group invalid with the lamp alone.
  final String? errorText;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it
  /// marks the group invalid.
  final Widget? error;

  /// The keys' style, over [StudioComponentThemes.radio].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => _StudioRadioGroupBody<T>(group: this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// StudioRadioGroup's radios, with a focus node of its own for each option so
// that Home and End can choose and focus the first or the last choice that
// can be made. Flutter's RadioGroup moves only with the arrows.
class _StudioRadioGroupBody<T> extends StatefulWidget {
  const _StudioRadioGroupBody({required this.group});

  final StudioRadioGroup<T> group;

  @override
  State<_StudioRadioGroupBody<T>> createState() =>
      _StudioRadioGroupBodyState<T>();
}

class _StudioRadioGroupBodyState<T> extends State<_StudioRadioGroupBody<T>> {
  final _nodes = <T, FocusNode>{};

  FocusNode _nodeFor(T option) => _nodes.putIfAbsent(
    option,
    () => FocusNode(debugLabel: 'StudioRadioGroup $option'),
  );

  void _toEnd({required bool last}) {
    final group = widget.group;
    final change = group.onChanged;
    if (change == null) return;
    final open = [
      for (final option in group.options)
        if (group.isEnabled?.call(option) ?? true) option,
    ];
    if (open.isEmpty) return;
    final option = last ? open.last : open.first;
    if (option != group.value) change(option);
    _nodeFor(option).requestFocus();
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final options = group.options;
    final value = group.value;
    final labelOf = group.labelOf;
    final direction = group.direction;
    final style = group.style;
    final current = options.toSet();
    final gone = [
      for (final option in _nodes.keys)
        if (!current.contains(option)) option,
    ];
    if (gone.isNotEmpty) {
      final nodes = [for (final option in gone) _nodes.remove(option)!];
      // The radios that held them unmount in this frame; let them go first.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final node in nodes) {
          node.dispose();
        }
      });
    }
    final onChanged = group.onChanged;
    final rows = [
      for (final option in options)
        _StudioRadioRow<T>(
          key: ObjectKey(option),
          value: option,
          label: labelOf(option),
          secondary: group.secondaryOf?.call(option),
          focusNode: _nodeFor(option),
          enabled: onChanged != null && (group.isEnabled?.call(option) ?? true),
          direction: direction,
          style: style,
        ),
    ];
    final layout = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          )
        : Wrap(spacing: StudioSpacing.large, children: rows);
    final label = group.semanticLabel;
    final Widget body = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.home): () =>
            _toEnd(last: false),
        const SingleActivator(LogicalKeyboardKey.end): () => _toEnd(last: true),
      },
      // Flutter's radio group: one Tab stop, at the choice; the arrows move
      // and choose. ui_core's keyboard fix inside it gives the group its Tab
      // stop when the chosen radio is turned off, and swaps Left and Right
      // right to left, until Flutter's own fixes do. RadioGroup takes no null
      // onChanged: a group that takes no choice turns each radio off.
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (next) {
          if (next != null && next != value) onChanged?.call(next);
        },
        child: RawRadioGroupTraversal<T>(
          child: label == null
              ? layout
              : Semantics(label: label, child: layout),
        ),
      ),
    );
    // In error, the group stands in a field that says what is wrong under it;
    // its radios read the field's error.
    if (group.errorText == null && group.error == null) return body;
    return StudioFieldFrame(
      errorText: group.errorText,
      error: group.error,
      enabled: onChanged != null,
      child: body,
    );
  }
}

// One row of a StudioRadioGroup: a RawRadio on the group, which says it is
// checked and one of a group and takes the tap, the focus and the keys; the
// row draws the key and the words, named by the words.
class _StudioRadioRow<T> extends StatelessWidget {
  const _StudioRadioRow({
    super.key,
    required this.value,
    required this.label,
    required this.secondary,
    required this.focusNode,
    required this.enabled,
    required this.direction,
    required this.style,
  });

  final T value;
  final String label;
  final Widget? secondary;
  final FocusNode focusNode;
  final bool enabled;
  final Axis direction;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    // The group's error, or a field's round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: focusNode,
        autofocus: false,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: enabled,
        builder: (context, radio) {
          // The radio's states, and pressed while a press is down on it.
          final states = {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
          };
          final off = states.contains(WidgetState.disabled);
          // The row's padding and words take the radio's style.
          final layered = RawStyleOf([style, theme.components.radio], states);
          return Semantics(
            label: label,
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // All of the row takes a press, its gaps too: RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: theme.controlHeight),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          vertical: StudioSpacing.small,
                        ),
                    child: Row(
                      mainAxisSize: direction == Axis.vertical
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      children: [
                        _RadioKey(
                          chosen: states.contains(WidgetState.selected),
                          error: wrong,
                          style: style,
                          states: states,
                        ),
                        const SizedBox(width: StudioSpacing.medium),
                        Flexible(
                          child: Text(
                            label,
                            style: layered.text(
                              theme.textTheme.label.copyWith(
                                color: off ? c.disabled : c.legend,
                              ),
                            ),
                          ),
                        ),
                        if (secondary case final secondary?) ...[
                          const SizedBox(width: StudioSpacing.small),
                          secondary,
                        ],
                      ],
                    ),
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

/// A switch: a metal cap in a dark slot, thrown from one end to the other.
/// On, the slot behind the cap lights in the indicator light. The cap can be
/// dragged; let go, it snaps to the nearer end (or the way it was flung).
///
/// A null [onChanged] disables it.
///
/// Reads [style]'s `fill` (the lit slot), its sizes (the slot's, the cap standing in it a lip in), its `side`,
/// `shape`, `borderRadius`, `corners`, `depth` and `shadows` (the slot's, the window and the cap concentric
/// in it) and `tapTargetSize`, then [StudioComponentThemes.switchTheme].
///
/// ```dart
/// StudioSwitch(value: notify, onChanged: (v) => setState(() => notify = v), semanticLabel: 'New episodes')
/// ```
class StudioSwitch extends StatefulWidget {
  /// A switch showing [value].
  const StudioSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it, when no row names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.switchTheme].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final StudioStyle? style;

  /// The slot's size.
  static const Size size = Size(52, 28);

  /// The cap's size.
  static const Size capSize = Size(24, 22);

  /// The lip between the slot and the cap.
  static const double lip = 3;

  @override
  State<StudioSwitch> createState() => _StudioSwitchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _StudioSwitchState extends State<StudioSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  bool _dragging = false;

  // The slot as last laid out: Studio's, or the size a style gives it.
  Size _drawn = StudioSwitch.size;

  double get _throw =>
      _drawn.width - 2 * StudioSwitch.lip - _capOf(_drawn).width;

  @override
  void didUpdateWidget(StudioSwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !_dragging) _go(widget.value);
  }

  void _go(bool on) {
    _at.springTo(
      on ? 1 : 0,
      RawMotionPolicy.of(context).spatial(
        dampingRatio: StudioTheme.of(context).motion.toggle.dampingRatio,
        stiffness: StudioTheme.of(context).motion.toggle.stiffness,
      ),
    );
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final light = StudioLight.of(context);
    // Its own size wherever it stands, as Material's switch keeps it: in a
    // form's column (a StudioFormField that names it) it stands at the
    // line's start, and only the switch turns it.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawButton(
        onPressed: enabled ? () => widget.onChanged!(!widget.value) : null,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        role: RawButtonRole.toggleSwitch,
        checked: widget.value,
        semanticLabel: widget.semanticLabel,
        builder: (context, states, _) {
          final layered = RawStyleOf(
            [widget.style, theme.components.switchTheme],
            {...states, if (widget.value) WidgetState.selected},
          );
          final cue = studioControlLight(states);
          final pressed = states.contains(WidgetState.pressed);
          // A style's size is the slot's; the cap stands in it a lip in.
          final drawn = layered.box(Size.zero).constrain(StudioSwitch.size);
          _drawn = drawn;
          final slotRadius = StudioTheme.of(context).radiusSmall + 1;
          // An app's outline, rim, relief and shadows on the slot.
          final framed = layered
              .frameOn(
                StudioDecoration(
                  fill: const Color(0x00000000),
                  fillLow: const Color(0x00000000),
                  depth: StudioDepth.sunk,
                  radius: slotRadius,
                ),
              )
              .resolveCorners(theme);
          return RawTapTargetPadding(
            minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
            child: GestureDetector(
              onHorizontalDragStart: enabled
                  ? (_) => setState(() => _dragging = true)
                  : null,
              onHorizontalDragUpdate: enabled
                  ? (d) {
                      final dx = (rtl ? -1 : 1) * d.delta.dx / _throw;
                      _at.value = (_at.value + dx).clamp(0.0, 1.0);
                    }
                  : null,
              onHorizontalDragEnd: enabled
                  ? (d) {
                      final v = (rtl ? -1 : 1) * d.velocity.pixelsPerSecond.dx;
                      final on = v.abs() > 200 ? v > 0 : _at.value > 0.5;
                      setState(() => _dragging = false);
                      _go(on);
                      if (on != widget.value) widget.onChanged!(on);
                    }
                  : null,
              dragStartBehavior: DragStartBehavior.down,
              child: SizedBox.fromSize(
                size: drawn,
                child: AnimatedBuilder(
                  animation: _at,
                  builder: (context, _) => CustomPaint(
                    painter: _SwitchPainter(
                      slotRadius: slotRadius,
                      slotRadii: framed.borderRadius?.resolve(
                        Directionality.of(context),
                      ),
                      slotShape: framed.shape,
                      slotRim: framed.edge,
                      relief: framed.relief,
                      shadows: framed.shadows,
                      capRadius: StudioTheme.of(context).radiusCap,
                      at: _at.value.clamp(0.0, 1.0),
                      rtl: rtl,
                      light: light,
                      lit: layered.backgroundColor ?? c.lightInDark,
                      enabled: enabled,
                      pressed: pressed,
                      cue: cue,
                      capFocus: studioLitFocus(
                        c,
                        states,
                        lit: widget.value && enabled,
                      ),
                      ratio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
                    ),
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

// The cap in a slot of [slot]'s size: a lip short of it top and bottom, in Studio's proportions.
Size _capOf(Size slot) {
  final height = math.max(0.0, slot.height - 2 * StudioSwitch.lip);
  return Size(
    StudioSwitch.capSize.width * height / StudioSwitch.capSize.height,
    height,
  );
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter({
    required this.at,
    required this.rtl,
    required this.light,
    required this.lit,
    required this.enabled,
    required this.pressed,
    required this.cue,
    required this.capFocus,
    required this.ratio,
    required this.slotRadius,
    required this.capRadius,
    this.slotRadii,
    this.slotShape,
    this.slotRim = const Color(0x00000000),
    this.relief,
    this.shadows,
  });

  final double at;
  final bool rtl;
  final StudioLight light;
  final Color lit;
  final bool enabled;
  final bool pressed;
  final double cue;
  // An on switch's window is lit already: focus lights the cap's rim.
  final Color capFocus;
  final double ratio;
  // The slot's corners and the cap's, the theme's.
  final double slotRadius;
  final double capRadius;
  // An app's outline for the slot (its corners, else a shape), its rim, its relief and its shadows. With corners of
  // its own, the window and the cap stand concentric in them, a lip in.
  final BorderRadius? slotRadii;
  final ShapeBorder? slotShape;
  final Color slotRim;
  final double? relief;
  final List<BoxShadow>? shadows;

  // A corner [lip] in from [r], square at the least.
  static Radius _in(Radius r) => Radius.elliptical(
    math.max(0, r.x - StudioSwitch.lip),
    math.max(0, r.y - StudioSwitch.lip),
  );

  // The window's corners and the cap's: the slot's own, a lip in.
  BorderRadius? get _windowRadii {
    final radii = slotRadii;
    if (radii == null) return null;
    return BorderRadius.only(
      topLeft: _in(radii.topLeft),
      topRight: _in(radii.topRight),
      bottomLeft: _in(radii.bottomLeft),
      bottomRight: _in(radii.bottomRight),
    );
  }

  RRect _window(Rect rect) =>
      _windowRadii?.toRRect(rect) ??
      RRect.fromRectAndRadius(rect, Radius.circular(capRadius));

  @override
  void paint(Canvas canvas, Size size) {
    final c = light.colors;
    const lip = StudioSwitch.lip;
    final slot = Offset.zero & size;
    paintStudioDecoration(
      canvas,
      slot,
      StudioDecoration(
        fill: c.slot,
        fillLow: Color.lerp(c.slot, c.shadow, 0.3)!,
        depth: StudioDepth.sunk,
        radius: slotRadius,
        borderRadius: slotRadii,
        shape: slotShape,
        edge: slotRim,
        relief: relief,
        shadows: shadows,
      ),
      light,
      ratio: ratio,
      textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
    );
    // The slot is a lamp window: unlit glass when off, so an off switch
    // still shows where it stands on dark glass; at night its lip catches
    // the light as well.
    final window = _window(slot.deflate(lip));
    // By night the unlit lens is fainter, so it never reads half lit.
    final night = c.brightness == ui.Brightness.dark;
    canvas.drawRRect(
      window,
      Paint()
        ..color = c.lampOff.withValues(
          alpha: enabled ? (night ? 0.3 : 0.55) : (night ? 0.18 : 0.3),
        ),
    );
    if (c.brightness == ui.Brightness.dark) {
      canvas.drawRRect(
        slotRadii == null
            ? RRect.fromRectAndRadius(
                slot.deflate(0.5),
                Radius.circular(slotRadius),
              )
            : slotRadii!.toRRect(slot).deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = c.edgeLight.withValues(alpha: c.edgeLight.a * 1.6),
      );
    }
    final cap = _capOf(size);
    final travel = size.width - 2 * lip - cap.width;
    final x0 = rtl
        ? size.width - lip - cap.width - travel * at
        : lip + travel * at;
    final capRect = Rect.fromLTWH(x0, lip, cap.width, cap.height);
    // The slot uncovered behind the thrown cap lights up.
    final strength = enabled ? at : at * 0.35;
    if (strength > 0) {
      final litRect = rtl
          ? Rect.fromLTRB(
              capRect.center.dx,
              lip,
              size.width - lip,
              size.height - lip,
            )
          : Rect.fromLTRB(lip, lip, capRect.center.dx, size.height - lip);
      final rr = _window(litRect);
      canvas.drawRRect(
        rr,
        Paint()
          ..color = lit.withValues(alpha: 0.45 * strength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawRRect(
        rr.deflate(1),
        Paint()
          ..shader = ui.Gradient.linear(
            litRect.topCenter,
            litRect.bottomCenter,
            [
              Color.lerp(
                lit,
                const Color(0xFFFFFFFF),
                0.35,
              )!.withValues(alpha: strength),
              lit.withValues(alpha: strength),
            ],
          ),
      );
    }
    if (cue > 0) {
      final light = Color.lerp(lit, const Color(0xFFFFFFFF), 0.45)!;
      canvas.drawRRect(
        window,
        Paint()..color = light.withValues(alpha: cue * 0.32),
      );
    }
    // The metal cap, standing in the slot, with grip lines across it.
    paintStudioDecoration(
      canvas,
      capRect,
      StudioDecoration(
        fill: enabled ? c.cap : Color.lerp(c.cap, c.slot, 0.35)!,
        fillLow: enabled ? c.capLow : Color.lerp(c.capLow, c.slot, 0.35)!,
        depth: StudioDepth.raised,
        radius: capRadius,
        borderRadius: _windowRadii,
        travel: pressed ? 0.6 : 0,
        brushed: true,
        edge: capFocus,
        relief: relief,
      ),
      light,
      ratio: ratio,
    );
    final sink = pressed ? 0.6 * StudioMetrics.pressTravel : 0.0;
    final grip = Paint()..strokeWidth = 1;
    for (var i = -1; i <= 1; i++) {
      final x = capRect.center.dx + i * 4;
      canvas
        ..drawLine(
          Offset(x, capRect.top + 6 + sink),
          Offset(x, capRect.bottom - 6 + sink),
          grip..color = c.shadow.withValues(alpha: 0.35),
        )
        ..drawLine(
          Offset(x + 1, capRect.top + 6 + sink),
          Offset(x + 1, capRect.bottom - 6 + sink),
          grip..color = c.edgeLight,
        );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.at != at ||
      old.rtl != rtl ||
      old.light != light ||
      old.lit != lit ||
      old.enabled != enabled ||
      old.pressed != pressed ||
      old.cue != cue ||
      old.capFocus != capFocus ||
      old.ratio != ratio ||
      old.slotRadius != slotRadius ||
      old.capRadius != capRadius ||
      old.slotRadii != slotRadii ||
      old.slotShape != slotShape ||
      old.slotRim != slotRim ||
      old.relief != relief ||
      !listEquals(old.shadows, shadows);
}

/// One key of a [StudioSegmentedButton].
@immutable
class StudioSegment<T> {
  /// A key for [value], legend [label].
  const StudioSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// What choosing it sets.
  final T value;

  /// Its legend.
  final Widget label;

  /// A glyph before the legend.
  final Widget? icon;

  /// What a screen reader calls it, when not its [label].
  final String? semanticLabel;
}

/// A segmented button: a bank of latching keys set in a recess, one latched
/// in at a time with its lamp lit. The keys are inset 4 px from the recess,
/// their corners concentric with its own. A screen reader hears a group of
/// radios, the latched key checked. Tab reaches the bank once, at its latched
/// key; the arrows latch the next or the previous key and wrap, as Flutter's
/// RadioGroup does, and Home and End latch its ends.
///
/// Below 600 logical pixels, the bank spans its column unless [expand]
/// overrides this. Keys make space for the system text size and wrap onto
/// additional rows when their legends no longer fit side by side.
///
/// Reads [style]'s `fill`, `foreground`, `padding`, `minimumSize` and
/// `textStyle`, then [StudioComponentThemes.segmentedButton].
///
/// ```dart
/// StudioSegmentedButton<double>(segments: const [StudioSegment(value: 1, label: Text('1×')), StudioSegment(value: 1.5, label: Text('1.5×'))], value: speed, onChanged: (v) => setState(() => speed = v))
/// ```
class StudioSegmentedButton<T> extends StatefulWidget {
  /// A bank over [segments], [value] latched in.
  const StudioSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  });

  /// The keys, in order.
  final List<StudioSegment<T>> segments;

  /// The latched key's value.
  final T value;

  /// Called with the value chosen; null disables the bank.
  final ValueChanged<T>? onChanged;

  /// Whether it spans its column; null: below 600 px wide it does.
  final bool? expand;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.segmentedButton].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  State<StudioSegmentedButton<T>> createState() =>
      _StudioSegmentedButtonState<T>();
}

class _StudioSegmentedButtonState<T> extends State<StudioSegmentedButton<T>> {
  final List<FocusNode> _nodes = [];

  void _fit() {
    while (_nodes.length < widget.segments.length) {
      _nodes.add(FocusNode(debugLabel: 'StudioSegment ${_nodes.length}'));
    }
    while (_nodes.length > widget.segments.length) {
      _nodes.removeLast().dispose();
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.segments.length >= 2,
      'A segmented button has two segments or more.',
    );
    _fit();
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final segments = widget.segments;
    final layers = [widget.style, theme.components.segmentedButton];
    final frame = RawStyleOf(layers, {
      if (widget.onChanged == null) WidgetState.disabled,
    });
    final words = frame.text(theme.textTheme.label);
    final height = frame.heightOf(theme.controlHeight);
    final scale = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final widths = <double>[];
    final horizontalPadding =
        frame.padding(direction)?.horizontal ?? 2 * StudioSpacing.small;
    for (final segment in segments) {
      final painter = TextPainter(
        text: TextSpan(
          text: studioPlainText(segment.label),
          style: words.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: direction,
        textScaler: scale,
        maxLines: 1,
      )..layout();
      widths.add(
        painter.width.ceilToDouble() +
            horizontalPadding +
            6 +
            StudioSpacing.small +
            2 * StudioSpacing.hair +
            (segment.icon == null
                ? 0
                : (frame.iconSize ?? 18) + StudioSpacing.tight),
      );
      painter.dispose();
    }
    final preferred = widths.reduce(math.max) + StudioSpacing.regular;
    final hugged = segments.length * preferred + 2 * StudioSpacing.hair;
    final index = segments.indexWhere((s) => s.value == widget.value);

    void move(int by) {
      final onChanged = widget.onChanged;
      if (onChanged == null) return;
      final next = (index + by).clamp(0, segments.length - 1);
      if (next == index) return;
      onChanged(segments[next].value);
      _nodes[next].requestFocus();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            (widget.expand ??
                MediaQuery.widthOf(context) < StudioMetrics.tablet) ||
            hugged > constraints.maxWidth;
        final available = wide && constraints.hasBoundedWidth
            ? constraints.maxWidth - 2 * StudioSpacing.hair
            : hugged - 2 * StudioSpacing.hair;
        final equal = available / segments.length;
        final total = widths.fold(0.0, (sum, width) => sum + width);
        final extra = math.max(0.0, available - total) / segments.length;
        final equalFits = widths.every((width) => width <= equal);
        // An app's corners take the bank's outer corners; the keys at its
        // ends follow them, concentric, and the joins between keys stay.
        final outer = studioOuterCorners(
          theme,
          RawStyleOf(layers, const {}),
          theme.radiusBank,
          Directionality.of(context),
        );
        final bank = Semantics(
          label: widget.semanticLabel,
          container: true,
          child: SizedBox(
            width: available + 2 * StudioSpacing.hair,
            child: StudioSurface(
              decoration: c.recessDecoration.copyWith(
                radius: theme.radiusBank,
                borderRadius: outer,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StudioSpacing.hair,
                ),
                // The bank's keys are one group's radios: Flutter's radio
                // group, with ui_core's keyboard fix inside it (as in
                // StudioRadioGroup). The arrows choose the next key and
                // wrap; Home and End latch the first and the last.
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.home): () =>
                        move(-segments.length),
                    const SingleActivator(LogicalKeyboardKey.end): () =>
                        move(segments.length),
                  },
                  child: RadioGroup<int>(
                    groupValue: index < 0 ? null : index,
                    onChanged: (i) {
                      if (i != null && i != index) {
                        widget.onChanged?.call(segments[i].value);
                      }
                    },
                    child: RawRadioGroupTraversal<int>(
                      child: Wrap(
                        children: [
                          for (var i = 0; i < segments.length; i++)
                            _key(
                              theme,
                              i,
                              segments[i],
                              layers,
                              words,
                              equalFits
                                  ? equal
                                  : math.min(available, widths[i] + extra),
                              height,
                              outer,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return wide
            ? bank
            : Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: bank,
              );
      },
    );
  }

  Widget _key(
    StudioThemeData theme,
    int i,
    StudioSegment<T> s,
    List<StudioStyle?> layers,
    TextStyle words,
    double width,
    double height,
    BorderRadiusDirectional? outer,
  ) {
    final c = theme.colors;
    final chosen = s.value == widget.value;
    const inset = StudioMetrics.recessInset;
    // Half the gap each side (the recess's inset is two hairs); the bank
    // adds the other half at its ends.
    const start = StudioSpacing.hair, end = StudioSpacing.hair;
    Widget drawKey(BuildContext context, Set<WidgetState> states) {
      final layered = RawStyleOf(layers, {
        ...states,
        if (chosen) WidgetState.selected,
      });
      final disabled = states.contains(WidgetState.disabled);
      final pressed = states.contains(WidgetState.pressed);
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.disabled
              : chosen
              ? c.litLegend
              : c.onKey);
      final keyed = layered.on(
        c.keyDecoration
            .copyWith(
              radius: theme.radiusBank - StudioMetrics.recessInset,
              travel: chosen || pressed ? 1 : 0,
              fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
              presence: disabled ? studioUnpowered : 1,
              foreground: ink,
              focus: studioEdgeLight(c, states),
            )
            .backlitIf(
              c,
              chosen && !disabled,
              focused: states.contains(WidgetState.focused),
            ),
      );
      final face = outer == null
          ? keyed
          : keyed.copyWith(
              borderRadius: studioKeyCorners(
                outer,
                theme.radiusBank - inset,
                inset: inset,
                starts: i == 0,
                ends: i == widget.segments.length - 1,
              ),
            );
      return Padding(
        padding: const EdgeInsetsDirectional.only(
          start: start,
          end: end,
          top: inset,
          bottom: inset,
        ),
        child: AnimatedStudioSurface.inBank(
          style: layered,
          states: states,
          decoration: face,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: StudioSpacing.small),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StudioLamp(on: chosen && !disabled, size: 6),
                const SizedBox(width: StudioSpacing.small),
                if (s.icon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 18,
                      color: ink,
                    ),
                    child: s.icon!,
                  ),
                  const SizedBox(width: StudioSpacing.tight),
                ],
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: StudioSlotText(
                      s.label,
                      textAlign: TextAlign.center,
                      style: words.copyWith(
                        color: ink,
                        fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final label = s.semanticLabel ?? studioPlainText(s.label);
    // A radio of the bank's group: checked when latched, not a button.
    final child = Builder(
      builder: (context) => MergeSemantics(
        child: RawRadio<int>(
          value: i,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: false,
          focusNode: _nodes[i],
          autofocus: false,
          groupRegistry: RadioGroup.maybeOf<int>(context),
          enabled: widget.onChanged != null,
          builder: (context, radio) => Semantics(
            label: label,
            child: ExcludeSemantics(
              // All of the key takes a press, as the face's box: RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: drawKey(context, {
                  ...radio.states,
                  if (radio.downPosition != null) WidgetState.pressed,
                }),
              ),
            ),
          ),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: height,
      ),
      child: child,
    );
  }
}

/// A palette as a settings choice shows it: a small plate of the palette's
/// metal, raised under Studio's light and edged in the groove, with its lamp
/// lit on it, in light or dark mode. The relief and the groove edge it on any
/// panel, a metal as pale or as dark as the panel included. Sized for a
/// radio group's [StudioRadioGroup.secondaryOf], a menu row or a segment
/// ([size], 36 by 20). Silent to a screen reader: the row names the palette.
///
/// It reads a [RawNamedPalette]'s swatches as Studio's own give them: the
/// first the lamp, the last the metal (one swatch is a lamp on the theme's
/// own panel).
///
/// ```dart
/// StudioRadioGroup<RawNamedPalette>(options: palettes, value: palette, labelOf: (p) => p.label, secondaryOf: (p) => StudioPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
class StudioPaletteSwatch extends StatelessWidget {
  /// A swatch of [palette]'s lamp and metal.
  const StudioPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.paletteSwatch].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The palette shown.
  final RawNamedPalette palette;

  /// Which surface of [palette] to show; null for the theme's (the one the app
  /// shows now).
  final Brightness? brightness;

  /// The plate's size: 36 by 20.
  static const Size size = Size(36, 20);

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.paletteSwatch,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final swatches = palette.swatchesFor(brightness ?? c.brightness);
    final lamp = swatches.isEmpty ? c.indicator : swatches.first;
    final metal = swatches.length > 1 ? swatches.last : c.panel;
    final corner = BorderRadius.circular(theme.radiusCap);
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: corner,
            border: Border.all(color: c.groove),
          ),
          child: StudioSurface(
            decoration:
                RawStyleOf([
                  style,
                  StudioTheme.of(context).components.paletteSwatch,
                ], const {}).reliefOn(
                  StudioDecoration(
                    fill: metal,
                    fillLow: Color.lerp(metal, const Color(0xFF000000), 0.12)!,
                    depth: StudioDepth.raised,
                    radius: theme.radiusCap,
                    brushed: true,
                  ),
                ),
            child: Center(child: StudioLamp(on: true, size: 8, color: lamp)),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}
