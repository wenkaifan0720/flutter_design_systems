/// Checkboxes, radio buttons, switches and segmented buttons.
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

/// A checkbox. It stays down when checked, with its check mark lit. For a
/// checkbox with a label, use [StudioCheckRow].
///
/// ```dart
/// StudioCheckbox(value: explicit, onChanged: (v) => setState(() => explicit = v), semanticLabel: 'Explicit')
/// ```
class StudioCheckbox extends StatelessWidget {
  /// A checkbox with [value].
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

  /// Whether it shows a dash instead of [value], as for "Select all" when only
  /// some are. A press then calls [onChanged] with the opposite of [value].
  final bool mixed;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it shows an error.
  final bool isError;

  /// The name for a screen reader, when nothing beside it names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.checkbox].
  ///
  /// Doesn't use `padding`, `textStyle` and `iconSize`. Also uses
  /// `tapTargetSize` and `motion`.
  final StudioStyle? style;

  /// The width and height of the box.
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

// An empty box's cap has no legend and stands on a panel of its own tone: in
// dark mode it is a step paler than a button's, or nothing shows where it is.
Color _emptyKey(StudioColors c, Color cap, {required bool empty}) =>
    empty && c.brightness == Brightness.dark
    ? Color.lerp(cap, c.onKey, 0.2)!
    : cap;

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
    var face = layered.on(
      c.keyDecoration
          .copyWith(
            // The theme's corner, to 5: rounder, a box reads as a radio.
            radius: math.min(theme.radiusSmall, 5),
            travel: value || pressed ? 1 : 0,
            fill: disabled
                ? Color.lerp(c.key, c.panelLow, 0.5)
                : _emptyKey(c, c.key, empty: !value),
            fillLow: disabled ? null : _emptyKey(c, c.keyLow, empty: !value),
            presence: disabled ? studioUnpowered : 1,
            focus: studioEdgeLight(c, states),
          )
          .backlitIf(
            c,
            value && !disabled,
            focused: states.contains(WidgetState.focused),
          ),
    );
    // In error the key is warmed by the danger light.
    if (isError) face = studioFaultFace(face, c);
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
                    // On a pale key the check is ink and stays ink: only a
                    // check that glows on a dark key burns brighter.
                    c.brightness == Brightness.dark ? cue : 0,
                  )!,
            unlit: c.onKey.withValues(alpha: 0),
          ),
        ),
      ),
    );
  }
}

/// A checkbox with a label, which can be pressed too, and an optional [note]
/// below the label.
///
/// ```dart
/// StudioCheckRow(label: Text('Done'), value: done, onChanged: (v) => setState(() => done = v))
/// ```
class StudioCheckRow extends StatelessWidget {
  /// A checkbox with [label].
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

  /// The label.
  final Widget label;

  /// Whether it shows a dash instead of [value], as [StudioCheckbox.mixed].
  final bool mixed;

  /// A line below [label]; null has none.
  final Widget? note;

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it shows an error.
  final bool isError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The style of the button, over [StudioComponentThemes.checkbox].
  ///
  /// Doesn't use `iconSize`. Also uses `motion`.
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

// The marks of a checkbox, in shares of its cap.
const _check = [Offset(0.27, 0.52), Offset(0.43, 0.67), Offset(0.74, 0.35)];
const _dash = [Offset(0.3, 0.5), Offset(0.7, 0.5)];

// A mark's line, 3 wide and round at its ends, as an outline: what glows.
class _CheckLine extends ShapeBorder {
  const _CheckLine({required this.mixed});

  final bool mixed;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const half = 1.5;
    final path = Path();
    final points = [
      for (final p in mixed ? _dash : _check)
        rect.topLeft + p * rect.shortestSide,
    ];
    for (final (i, p) in points.indexed) {
      path.addOval(Rect.fromCircle(center: p, radius: half));
      if (i == 0) continue;
      final from = points[i - 1], along = p - from;
      final side = Offset(-along.dy, along.dx) * (half / along.distance);
      path.addPolygon([from - side, p - side, p + side, from + side], true);
    }
    return path;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is _CheckLine && other.mixed == mixed;

  @override
  int get hashCode => mixed.hashCode;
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
    final path = Path()
      ..addPolygon([for (final p in mixed ? _dash : _check) o + p * s], false);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Unlit, the cap is blank; lit, the check glows.
    canvas.drawPath(path, stroke..color = Color.lerp(unlit, lit, t)!);
    if (t > 0) {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(o & Size.square(s), 0, 0),
        color: lit.withValues(alpha: 0.28 * t),
        sigma: 2,
        shape: _CheckLine(mixed: mixed),
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.t != t || old.lit != lit || old.unlit != unlit || old.mixed != mixed;
}

/// A radio button. The chosen one stays down, with its light on. For several
/// with labels, use [StudioRadioGroup].
///
/// ```dart
/// StudioRadio<String>(value: 'mp3', groupValue: format, onChanged: (v) => setState(() => format = v), semanticLabel: 'MP3')
/// ```
class StudioRadio<T> extends StatelessWidget {
  /// A radio button for [value], chosen when that is [groupValue].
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

  /// The value it stands for.
  final T value;

  /// The chosen value.
  final T? groupValue;

  /// Called with [value] when it is chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader, when nothing beside it names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.radio].
  ///
  /// Doesn't use `padding`, `textStyle` and `iconSize`. Also uses
  /// `tapTargetSize` and `motion`.
  final StudioStyle? style;

  /// Whether it shows an error. In a [StudioFormField] with an error it does
  /// too.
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
    var face = layered.on(
      c.keyDecoration
          .copyWith(
            radius: drawn.shortestSide / 2,
            travel: chosen || pressed ? 1 : 0,
            fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
            presence: disabled ? studioUnpowered : 1,
            // Light spills from the gap round it with the keyboard on it,
            // faintly under a pointer, as a checkbox's does.
            focus: studioEdgeLight(c, states),
          )
          .backlitIf(
            c,
            chosen && !disabled,
            focused: states.contains(WidgetState.focused),
          ),
    );
    // In error the key is warmed by the danger light.
    if (error) face = studioFaultFace(face, c);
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

/// Radio buttons with labels, of which one can be chosen.
///
/// Tab goes to the chosen one. The arrow keys choose the next or the previous,
/// Home and End the first or the last.
///
/// ```dart
/// StudioRadioGroup<String>(options: const ['mp3', 'aac', 'wav'], value: format, labelOf: (f) => f.toUpperCase(), onChanged: (f) => setState(() => format = f))
/// ```
class StudioRadioGroup<T> extends StatelessWidget {
  /// Radio buttons for [options], of which [value] is chosen.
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

  /// The options, in order.
  final List<T> options;

  /// The chosen option; null when none is.
  final T? value;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// A widget after the label of an option, as a [StudioPaletteSwatch]; null
  /// for none. A screen reader doesn't read it.
  final Widget? Function(T value)? secondaryOf;

  /// Called with the option the user chose; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T value)? isEnabled;

  /// Whether it is a column or a row.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The error text below the group; all radio buttons show the error too. An
  /// empty text shows the error without a text.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The style of each button, over [StudioComponentThemes.radio].
  ///
  /// Doesn't use `iconSize`. Also uses `motion`.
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
      child: RawRadioButton<T>(
        value: value,
        focusNode: focusNode,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: enabled,
        builder: (context, radio, radioStates) {
          // The radio's states, and pressed while a press is down on it.
          final states = {
            ...radioStates,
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

/// A switch. The slot behind the knob is lit when it is on. It can be dragged
/// too.
///
/// ```dart
/// StudioSwitch(value: notify, onChanged: (v) => setState(() => notify = v), semanticLabel: 'New episodes')
/// ```
class StudioSwitch extends StatefulWidget {
  /// A switch with [value].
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

  /// The name for a screen reader, when nothing beside it names it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.switchTheme].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `padding`, `alignment`,
  /// `textStyle`, `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`. Also uses `tapTargetSize`.
  final StudioStyle? style;

  /// The size of the slot.
  static const Size size = Size(52, 28);

  /// The size of the knob.
  static const Size capSize = Size(24, 22);

  /// The space between the slot and the knob.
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
                      capFocus: studioLitFocus(c, states, lit: enabled),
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
  // Focus lights the cap's rim, on or off: an on switch's window is lit
  // already, and an off one's lit any brighter would read as on.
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
    // still shows where it stands on dark glass; in dark mode its lip catches
    // the light as well.
    final window = _window(slot.deflate(lip));
    // In dark mode the unlit lens is fainter, so it never reads half lit.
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
      paintSoftShadow(
        canvas,
        rr,
        color: lit.withValues(alpha: 0.45 * strength),
        sigma: 3,
      );
      canvas.drawRRect(
        rr.deflate(1),
        Paint()
          ..shader = RawGradient.linear(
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
        focus: capFocus,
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

/// One button of a [StudioSegmentedButton].
@immutable
class StudioSegment<T> {
  /// A button for [value] with [label].
  const StudioSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// The value it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;
}

/// A segmented button: buttons side by side, of which one is chosen and has its
/// light on. A screen reader reads them as radio buttons.
///
/// Tab goes to the chosen one. The arrow keys choose the next or the previous,
/// Home and End the first or the last. When the labels don't fit side by side,
/// the buttons go on in another row.
///
/// ```dart
/// StudioSegmentedButton<double>(segments: const [StudioSegment(value: 1, label: Text('1×')), StudioSegment(value: 1.5, label: Text('1.5×'))], value: speed, onChanged: (v) => setState(() => speed = v))
/// ```
class StudioSegmentedButton<T> extends StatefulWidget {
  /// Buttons for [segments], of which the one for [value] is chosen.
  const StudioSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, in order.
  final List<StudioSegment<T>> segments;

  /// The chosen value.
  final T value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the available width; null does so in a window under 600
  /// wide.
  final bool? expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.segmentedButton].
  ///
  /// Also uses `motion`.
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
    final height = frame.grownHeightOf(context, theme.controlHeight);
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
        final keys = widths.every((width) => width <= equal)
            ? List.filled(segments.length, equal)
            : _filledLines(widths, available);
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
                              keys[i],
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

  // The widths of keys that are not all equal: each line of them fills the bank.
  static List<double> _filledLines(List<double> widths, double available) {
    final filled = <double>[];
    while (filled.length < widths.length) {
      final rest = widths.skip(filled.length);
      var count = 1;
      var taken = math.min(available, rest.first);
      for (final width in rest.skip(1)) {
        if (taken + width > available) break;
        taken += width;
        count++;
      }
      final extra = (available - taken) / count;
      for (final width in rest.take(count)) {
        filled.add(math.min(available, width) + extra);
      }
    }
    return filled;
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
              // A mouse lays no light round a name; the keyboard does.
              focus: studioEdgeLight(
                c,
                states.difference(const {WidgetState.hovered}),
              ),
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
        child: RawRadioButton<int>(
          value: i,
          focusNode: _nodes[i],
          groupRegistry: RadioGroup.maybeOf<int>(context),
          enabled: widget.onChanged != null,
          builder: (context, radio, radioStates) => Semantics(
            label: label,
            child: ExcludeSemantics(
              // All of the key takes a press, as the face's box: RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: drawKey(context, {
                  ...radioStates,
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

/// A small preview of a colour palette: its metal with its light, for a list of
/// palettes to choose from. It fits a menu row, a segment or
/// [StudioRadioGroup.secondaryOf]. A screen reader doesn't read it.
///
/// The first of the palette's colours is the light and the second the metal; a
/// single one is the light on the theme's own panel.
///
/// ```dart
/// StudioRadioGroup<RawNamedPalette>(options: palettes, value: palette, labelOf: (p) => p.label, secondaryOf: (p) => StudioPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
class StudioPaletteSwatch extends StatelessWidget {
  /// A preview of [palette].
  const StudioPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.paletteSwatch].
  final StudioStyle? style;

  /// The palette.
  final RawNamedPalette palette;

  /// Whether it shows the palette in light or dark mode; null uses the theme's.
  final Brightness? brightness;

  /// The size.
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
    final metal = swatches.length > 1 ? swatches[1] : c.panel;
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
