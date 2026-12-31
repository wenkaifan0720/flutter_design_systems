/// [BrutalCheckbox], [BrutalCheckboxGroup], [BrutalRadio], [BrutalSwitch],
/// [BrutalSegmentedButton] and [BrutalStepper].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/group_clip.dart';
import 'shared/keyed_row.dart';
import 'shared/pointer_rule.dart';
import 'shared/ruled_cells.dart';
import 'shared/state_rule.dart';
import 'shared/field_frame.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

import 'shared/glyph_slot.dart';
import 'shared/field_text.dart';
import 'entry.dart';
import 'text_selection.dart';

/// Whether a control has its colours turned over: while it is pressed, it
/// already shows what letting go will choose.
class _TurnedOver extends StatefulWidget {
  const _TurnedOver({
    required this.value,
    required this.held,
    required this.builder,
  });

  final bool value;
  final bool held;
  final Widget Function(BuildContext context, bool inked) builder;

  @override
  State<_TurnedOver> createState() => _TurnedOverState();
}

class _TurnedOverState extends State<_TurnedOver> {
  // The value the press began on; null while nothing holds the box.
  late bool? _from = widget.held ? widget.value : null;

  @override
  void didUpdateWidget(_TurnedOver old) {
    super.didUpdateWidget(old);
    if (!widget.held) {
      _from = null;
    } else if (!old.held) {
      _from = old.value;
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _from == null ? widget.value : !_from!);
}

class _Spring extends StatefulWidget {
  const _Spring({
    required this.value,
    required this.motion,
    required this.builder,
  });

  final double value;
  final RawMotion motion;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<_Spring> createState() => _SpringState();
}

class _SpringState extends State<_Spring> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = widget.value;

  @override
  void didUpdateWidget(_Spring old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      widget.motion.drive(_t, widget.value, mode: RawMotionScope.of(context));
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
    builder: (context, _) => widget.builder(context, _t.value),
  );
}

/// A checkbox.
///
/// When it is checked it is filled, and the tick is drawn on it. A press
/// already turns its colours over.
///
/// ```dart
/// BrutalCheckbox(value: agreed, onChanged: (value) => setState(() => agreed = value!))
/// ```
class BrutalCheckbox extends StatelessWidget {
  /// A checkbox.
  const BrutalCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// The name for a screen reader, when no label beside it says it.
  final String? semanticLabel;

  /// Whether it shows an error: with a red border, or with a small red square
  /// beside it while it is disabled.
  final bool isError;

  /// Its style, over [BrutalThemeData.checkboxStyle].
  ///
  /// Uses `backgroundColor` for the box, `sideColor` for its border,
  /// `foregroundColor` for the tick and `minimumSize` for the size of the box.
  /// Also uses `mouseCursor` and `tapTargetSize`. Doesn't use `padding` and
  /// `textStyle`.
  final BrutalStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    // Its own error, or that of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      mouseCursor: brutalCursor([style, theme.checkboxStyle]),
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      checked: value,
      isError: wrong,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => _CheckFace(
        value: value,
        states: states,
        wrong: wrong,
        style: style,
        target: true,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'checked'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// The theme's corners [radius] on a checkbox's box: [scale] of them, none
// rounder than [most].
BorderRadius _boxCorners(
  BuildContext context,
  BorderRadiusGeometry radius,
  double scale,
  double most,
) {
  final r = radius.resolve(Directionality.of(context)) * scale;
  Radius held(Radius corner) => corner.clamp(maximum: Radius.circular(most));
  return BorderRadius.only(
    topLeft: held(r.topLeft),
    topRight: held(r.topRight),
    bottomLeft: held(r.bottomLeft),
    bottomRight: held(r.bottomRight),
  );
}

// A checkbox's box in its states: text colour with a paper check while
// checked (a paper bar, mixed), turning over under a press; its rule red in
// error; the inset focus rule under the keyboard. [target] gives it the
// box's own tap target; a row that holds it is the target instead.
class _CheckFace extends StatelessWidget {
  const _CheckFace({
    required this.value,
    required this.states,
    required this.wrong,
    required this.style,
    required this.target,
  });

  final bool? value;
  final Set<WidgetState> states;
  final bool wrong;
  final BrutalStyle? style;
  final bool target;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return _TurnedOver(
      value: value != false,
      held:
          states.contains(WidgetState.pressed) &&
          !states.contains(WidgetState.disabled),
      builder: (context, inked) {
        final layered = RawStyleOf(
          [style, theme.checkboxStyle],
          {
            ...states,
            if (value != false) WidgetState.selected,
            if (wrong) WidgetState.error,
          },
        );
        final disabled = states.contains(WidgetState.disabled);
        final rule =
            layered.ruleColor(c) ??
            (disabled
                ? c.disabled
                : wrong
                ? c.danger
                : c.foreground);
        final mark =
            layered.foregroundColor ??
            (layered.backgroundColor != null && !disabled
                ? c.onColor(layered.backgroundColor!)
                : disabled
                ? c.surface
                : inked
                ? c.paper
                : rule);
        final side = layered.squareOf(layered.minimumSize?.height ?? 24);
        final box = SizedBox.square(
          dimension: side,
          child: BrutalRuledSurface(
            states: states,
            motion: BrutalTheme.of(context).motion.color,
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: layered.backgroundColor ?? (inked ? rule : c.surface),
                border: rule,
                foreground: mark,
                focus: states.contains(WidgetState.focused)
                    ? theme.focusColorOn(
                        layered.backgroundColor ?? (inked ? rule : c.surface),
                      )
                    : c.foreground.withValues(alpha: 0),
                // A box never reads as a radio: it takes the theme's corners
                // at its own size against a control's, to 5 in a box of 24,
                // and a fully round theme shape rounds its corners only. Its
                // own style's shape or corners still win.
                shape: layered.corners != null
                    ? null
                    : switch (theme.shape) {
                        StadiumBorder() ||
                        CircleBorder() => RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5 * side / 24),
                        ),
                        final RoundedRectangleBorder s => s.copyWith(
                          borderRadius: _boxCorners(
                            context,
                            s.borderRadius,
                            side / theme.controlHeight,
                            5 * side / 24,
                          ),
                        ),
                        final RoundedSuperellipseBorder s => s.copyWith(
                          borderRadius: _boxCorners(
                            context,
                            s.borderRadius,
                            side / theme.controlHeight,
                            5 * side / 24,
                          ),
                        ),
                        final BeveledRectangleBorder s => s.copyWith(
                          borderRadius: _boxCorners(
                            context,
                            s.borderRadius,
                            side / theme.controlHeight,
                            5 * side / 24,
                          ),
                        ),
                        _ => null,
                      },
              ),
            ),
            child: _Spring(
              value: value != false ? 1 : 0,
              motion: BrutalTheme.of(context).motion.move,
              builder: (context, t) => CustomPaint(
                painter: _CheckPainter(t, mark, mixed: value == null),
              ),
            ),
          ),
        );
        final face = disabled && wrong
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  box,
                  const SizedBox(width: BrutalSpacing.tight),
                  SizedBox.square(
                    dimension: 4,
                    child: ColoredBox(color: c.danger),
                  ),
                ],
              )
            : box;
        return target ? brutalTapTarget(context, layered, child: face) : face;
      },
    );
  }
}

/// Several checkboxes with one label, a help text and an error. A tap on a text
/// checks its box.
///
/// With [selectAllLabel] there is a further checkbox above them that checks or
/// clears all; it shows a line while only some are checked.
///
/// The Tab key goes to each box, and Space checks it.
///
/// ```dart
/// BrutalCheckboxGroup<String>(labelText: 'Seats', options: const ['Aisle', 'Front row'], labelOf: (v) => v, value: wants, onChanged: (next) => setState(() => wants = next))
/// ```
class BrutalCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const BrutalCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The values, in their order.
  final List<T> options;

  /// The text beside the checkbox of a value.
  final String Function(T value) labelOf;

  /// The checked values. When null, the group keeps its own, starting with
  /// [initialValue].
  final Set<T>? value;

  /// The values that are checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked values after each change; null disables the group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether a value can be changed; null allows all. The checkbox for all
  /// leaves it as it is too.
  final bool Function(T value)? isEnabled;

  /// The label above the group.
  final String? labelText;

  /// The help text below the group.
  final String? helperText;

  /// The error text below the group, in red; null for none.
  final String? errorText;

  /// Whether an answer is needed, which the label says.
  final bool required;

  /// The text of the checkbox for all; null for none.
  final String? selectAllLabel;

  /// Whether the checkboxes are one below the other or in a row.
  final Axis direction;

  /// The style of the checkboxes, over [BrutalThemeData.checkboxStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => BrutalFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      builder: (context, group) {
        final rows = [
          for (final item in group.items)
            _CheckRow(
              key: ObjectKey(item.value),
              label: labelOf(item.value),
              value: item.checked,
              onChanged: item.onChanged,
              style: style,
            ),
        ];
        final list = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              )
            : Wrap(spacing: BrutalSpacing.large, children: rows);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CheckRow(
              label: all,
              value: group.allChecked,
              onChanged: group.onAllChanged,
              style: style,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: BrutalSpacing.large,
              ),
              child: list,
            ),
          ],
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)?>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// One row of a BrutalCheckboxGroup: the box beside its words, the whole row
// one checkbox that takes the tap, the focus and Space.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final wrong = RawInputDecorator.isErrorOf(context);
    final change = onChanged;
    return RawButton(
      mouseCursor: brutalCursor([style, theme.checkboxStyle]),
      // Mixed goes to checked.
      onPressed: change == null ? null : () => change(value != true),
      isError: wrong,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: theme.controlHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BrutalSpacing.tight),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CheckFace(
                value: value,
                states: states,
                wrong: wrong,
                style: style,
                target: false,
              ),
              const SizedBox(width: BrutalSpacing.small),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.body.copyWith(
                    color: states.contains(WidgetState.disabled)
                        ? c.disabled
                        : c.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color, {this.mixed = false});

  final double t;
  final Color color;

  // A bar across the box, drawn from the start, instead of the check.
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    if (mixed) {
      final y = size.height / 2;
      canvas.drawLine(
        Offset(size.width * 0.24, y),
        Offset(size.width * (0.24 + 0.52 * t), y),
        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.square
          ..color = color,
      );
      return;
    }
    // A check of two straight strokes, square-capped, drawn in order.
    final a = Offset(size.width * 0.18, size.height * 0.52);
    final b = Offset(size.width * 0.42, size.height * 0.76);
    final d = Offset(size.width * 0.84, size.height * 0.26);
    final first = (b - a).distance;
    final total = first + (d - b).distance;
    final drawn = total * t;
    final path = Path()..moveTo(a.dx, a.dy);
    if (drawn <= first) {
      final p = Offset.lerp(a, b, drawn / first)!;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(b.dx, b.dy);
      final p = Offset.lerp(b, d, (drawn - first) / (total - first))!;
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.t != t || old.color != color || old.mixed != mixed;
}

/// A radio button.
///
/// Put those of one question into Flutter's [RadioGroup], with a
/// [RawRadioGroupTraversal] in it: the group holds the value, and the arrow
/// keys change it. Outside of a group it uses [groupValue] and [onChanged], as
/// Flutter's `Radio`.
///
/// ```dart
/// RadioGroup<String>(groupValue: method, onChanged: (value) => setState(() => method = value!), child: RawRadioGroupTraversal<String>(child: Column(children: [BrutalRadio<String>(value: 'card', semanticLabel: 'Card'), BrutalRadio<String>(value: 'cash', semanticLabel: 'Cash')])))
/// ```
class BrutalRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const BrutalRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value it stands for.
  final T value;

  /// The selected value, outside of a [RadioGroup].
  final T? groupValue;

  /// Called with [value] when it is selected, outside of a [RadioGroup], where
  /// null disables it. In a group, the group's `onChanged` is called.
  final ValueChanged<T?>? onChanged;

  /// Whether it can be selected; null means yes in a [RadioGroup], and outside
  /// of one when [onChanged] is set.
  final bool? enabled;

  /// Its style, over [BrutalThemeData.radioStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` for the ring and the dot, `side`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `tapTargetSize`.
  final BrutalStyle? style;

  /// The name for a screen reader, when no label beside it says it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => _BrutalRadio<T>(radio: this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled ?? onChanged != null,
          ifFalse: 'disabled',
        ),
      );
  }
}

/// A [RawRadio] with its focus node, and the registry of a radio button outside
/// of a group.
class _BrutalRadio<T> extends StatefulWidget {
  const _BrutalRadio({required this.radio});

  final BrutalRadio<T> radio;

  @override
  State<_BrutalRadio<T>> createState() => _BrutalRadioState<T>();
}

class _BrutalRadioState<T> extends State<_BrutalRadio<T>> {
  FocusNode? _ownNode;
  late final _LoneRadioRegistry<T> _lone = _LoneRadioRegistry<T>(this);

  FocusNode get _node =>
      widget.radio.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'BrutalRadio'));

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radio = widget.radio;
    final group = RadioGroup.maybeOf<T>(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    // A radio of a set in a field in error.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: radio.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _node,
        autofocus: radio.autofocus,
        groupRegistry: group ?? _lone,
        enabled: radio.enabled ?? (group != null || radio.onChanged != null),
        builder: (context, state) {
          final states = {
            ...state.states,
            if (state.downPosition != null) WidgetState.pressed,
            if (wrong) WidgetState.error,
          };
          final chosen = states.contains(WidgetState.selected);
          final layered = RawStyleOf([radio.style, theme.radioStyle], states);
          final disabled = states.contains(WidgetState.disabled);
          final focused = states.contains(WidgetState.focused);
          final pressed = states.contains(WidgetState.pressed) && !disabled;
          final rule =
              layered.ruleColor(c) ??
              (disabled
                  ? c.disabled
                  : wrong
                  ? c.danger
                  : c.foreground);
          final face = layered.backgroundColor ?? c.surface;
          return Semantics(
            label: radio.semanticLabel,
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // All of it takes a press, its gaps too, as RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: brutalTapTarget(
                  context,
                  layered,
                  child: SizedBox.square(
                    dimension: layered.squareOf(
                      layered.minimumSize?.height ?? 24,
                    ),
                    child: _Spring(
                      value: chosen ? 1 : 0,
                      motion: BrutalTheme.of(context).motion.move,
                      builder: (context, t) => CustomPaint(
                        painter: _RadioPainter(
                          t: t,
                          rule: rule,
                          // Held down, it turns over: an ink face, a paper dot.
                          face: pressed ? rule : face,
                          dot: pressed ? face : rule,
                          width: layered.ruleWidth(theme.borderWidth),
                          // Under a pointer its rule goes heavy.
                          heavy: brutalPointed(states),
                          focus: focused ? theme.focusColorOn(c.paper) : null,
                        ),
                      ),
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

/// Gives a radio button outside of a group its [BrutalRadio.groupValue] and
/// [BrutalRadio.onChanged], as Flutter's `Radio` has them.
class _LoneRadioRegistry<T> extends RadioGroupRegistry<T> {
  _LoneRadioRegistry(this.state);

  final _BrutalRadioState<T> state;

  @override
  T? get groupValue => state.widget.radio.groupValue;

  @override
  ValueChanged<T?> get onChanged => state.widget.radio.onChanged ?? (_) {};

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}

class _RadioPainter extends CustomPainter {
  _RadioPainter({
    required this.t,
    required this.rule,
    required this.face,
    required this.dot,
    required this.width,
    this.heavy = false,
    this.focus,
  });

  final double t;
  final Color rule;
  final Color face;
  final Color dot;
  final double width;

  // A second rule's width round it, outside its edge.
  final bool heavy;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    if (focus != null) {
      canvas.drawCircle(
        centre + const Offset(0, BrutalMetrics.focusWidth),
        r,
        Paint()..color = focus!,
      );
    }
    canvas.drawCircle(centre, r, Paint()..color = face);
    final heft = heavy ? 2 * width : width;
    canvas.drawCircle(
      centre,
      r + (heavy ? width : 0) - heft / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = heft
        ..color = rule,
    );
    if (t > 0) canvas.drawCircle(centre, r / 2 * t, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.t != t ||
      old.rule != rule ||
      old.face != face ||
      old.dot != dot ||
      old.width != width ||
      old.heavy != heavy ||
      old.focus != focus;
}

/// A switch for on and off, with a square knob.
///
/// When it is on, the track is filled. A press already turns its colours over.
///
/// ```dart
/// BrutalSwitch(value: reminders, onChanged: (value) => setState(() => reminders = value))
/// ```
class BrutalSwitch extends StatelessWidget {
  /// A switch.
  const BrutalSwitch({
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

  /// Its style, over [BrutalThemeData.switchStyle].
  ///
  /// Uses `backgroundColor` for the track, `sideColor` for its border,
  /// `foregroundColor` for the knob and `padding` for the space round it. Also
  /// uses `mouseCursor` and `tapTargetSize`. Doesn't use `textStyle`.
  final BrutalStyle? style;

  /// The name for a screen reader, when no label beside it says it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The width of the track.
  static const double trackWidth = 48;

  /// The height of the track.
  static const double trackHeight = 28;

  // The rule the track's size is drawn for.
  static const double _ownRule = 2;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return RawButton(
      mouseCursor: brutalCursor([style, theme.switchStyle]),
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => _TurnedOver(
        value: value,
        held:
            states.contains(WidgetState.pressed) &&
            !states.contains(WidgetState.disabled),
        builder: (context, turned) {
          final layered = RawStyleOf(
            [style, theme.switchStyle],
            {...states, if (value) WidgetState.selected},
          );
          final disabled = states.contains(WidgetState.disabled);
          final rule =
              layered.ruleColor(c) ?? (disabled ? c.disabled : c.foreground);
          // A heavier rule grows the track round a thumb of one size, so the
          // thumb never closes up.
          final grow = 4 * (theme.borderWidth - _ownRule);
          final size = layered.sizeOf(
            Size(trackWidth + grow, trackHeight + grow),
          );
          final padding =
              layered.padding(Directionality.of(context)) ??
              EdgeInsets.all(theme.borderWidth);
          // The thumb fills the track's height inside its padding, a rule's
          // width clear of it above and below.
          final thumb = math.max(
            0.0,
            size.height - padding.vertical - 2 * theme.borderWidth,
          );
          // The thumb's corners stand concentric with the track's, by its
          // least room from the track's outer edge (family rule 8).
          final room = padding.resolve(Directionality.of(context));
          final nested = brutalNestedOutline(
            layered.outlineIn(theme) ?? theme.shape,
            EdgeInsets.all(
              math.min(
                math.min(room.left, room.right),
                math.min(room.top, room.bottom) + theme.borderWidth,
              ),
            ),
          );
          return brutalTapTarget(
            context,
            layered,
            child: RawSwitchDrag(
              value: value,
              onChanged: onChanged,
              travel: size.width - padding.horizontal - thumb,
              builder: (context, at) {
                final inked = at.isHeld ? at.isOn : turned;
                final thumbInk = inked
                    ? layered.foregroundColor ?? c.paper
                    : rule;
                return SizedBox.fromSize(
                  size: size,
                  // Its two inks cut from one to the other and its thumb moves:
                  // a fade between them would pass through a grey that is
                  // neither.
                  child: BrutalRuledSurface(
                    states: states,
                    motion: RawMotion.none,
                    decoration: layered.form(
                      BrutalSurfaceDecoration(
                        fill:
                            layered.backgroundColor ??
                            (inked ? rule : c.surface),
                        border: rule,
                        foreground: rule,
                        focus: states.contains(WidgetState.focused)
                            ? theme.focusColorOn(
                                layered.backgroundColor ??
                                    (inked ? rule : c.surface),
                              )
                            : c.foreground.withValues(alpha: 0),
                      ),
                    ),
                    child: _Spring(
                      value: at.position,
                      motion: at.isHeld
                          ? RawMotion.none
                          : BrutalTheme.of(context).motion.move,
                      builder: (context, t) => Padding(
                        padding: padding,
                        child: Align(
                          alignment: AlignmentDirectional(t * 2 - 1, 0),
                          child: SizedBox.square(
                            dimension: thumb,
                            child: nested == null
                                ? ColoredBox(color: thumbInk)
                                : DecoratedBox(
                                    decoration: ShapeDecoration(
                                      color: thumbInk,
                                      shape: nested,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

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

/// A choice of a [BrutalSegmentedButton].
@immutable
class BrutalSegment<T> {
  /// A choice for [value] with a [label].
  const BrutalSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// The value.
  final T value;

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader when the label isn't enough, such as "Drive,
  /// 12 min" for "12 min"; null uses [label].
  final String? semanticLabel;
}

/// Two to four choices beside each other, of which one is selected.
///
/// All are equally wide. In a window below 600 they fill the width, and in a
/// wider one each is as wide as the longest label. The arrow keys, Home and End
/// change the choice.
///
/// ```dart
/// BrutalSegmentedButton<String>(segments: const [BrutalSegment(value: 'week', label: Text('This week')), BrutalSegment(value: 'month', label: Text('This month'))], value: range, onChanged: (value) => setState(() => range = value))
/// ```
class BrutalSegmentedButton<T> extends StatelessWidget {
  /// A control with these [segments].
  const BrutalSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  }) : assert(segments.length >= 2);

  /// The choices, in their order.
  final List<BrutalSegment<T>> segments;

  /// The selected value.
  final T value;

  /// Called with the selected value; null disables the control.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width; null does so in a window below 600.
  final bool? expand;

  /// Its style, over [BrutalThemeData.segmentedButtonStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` and the height of `minimumSize` for
  /// the frame, and `foregroundColor`, `padding`, `textStyle` and `iconSize`
  /// for each choice in its state.
  final BrutalStyle? style;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [this.style, theme.segmentedButtonStyle];
    final frame = RawStyleOf(layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final style = frame.text(
      theme.textTheme.label.copyWith(fontSize: 15, height: 20 / 15),
    );
    final rule =
        frame.ruleColor(c) ?? (onChanged == null ? c.disabled : c.foreground);
    final width = frame.ruleWidth(theme.borderWidth);
    final scale = MediaQuery.textScalerOf(context);
    double widest = 0;
    for (final s in segments) {
      final painter = TextPainter(
        text: TextSpan(
          text: brutalTextOf(s.label) ?? s.semanticLabel ?? '',
          style: style,
        ),
        textDirection: TextDirection.ltr,
        textScaler: scale,
        maxLines: 1,
      )..layout();
      widest = math.max(
        widest,
        painter.width + (s.icon == null ? 0 : _iconRoom(context)),
      );
      painter.dispose();
    }
    // Whole pixels: on a fraction the rules between the cells and round them
    // fall between pixels, a grey seam inside a chosen cell's rules.
    final cell = (widest + 2 * BrutalSpacing.regular).ceilToDouble();
    // Hugging its words only while they fit the room it has; else it fills.
    final hugged = segments.length * cell + (segments.length + 1) * width;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            (expand ?? MediaQuery.sizeOf(context).width < 600) ||
            hugged > constraints.maxWidth;
        final row = _SegmentGroup<T>(
          values: [for (final s in segments) s.value],
          value: value,
          onChanged: onChanged,
          cell: (context, i, node, jump) => _cell(
            context,
            theme,
            segments[i],
            style,
            wide ? null : cell,
            widest,
            node,
            jump,
            layers,
          ),
          // The rules between the cells are drawn over them, a chosen cell's
          // ink running on under its rules and the frame's.
          layout: (context, items) => brutalRuledCells(
            cells: items,
            gap: width,
            rule: () => SizedBox(
              width: width,
              child: ColoredBox(color: rule),
            ),
            reach: (_) => EdgeInsets.symmetric(horizontal: width / 2),
            width: wide ? null : cell,
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
          ),
        );
        // The frame's rule is drawn over the cells, so each cell (and the
        // target a finger or a screen reader finds) stands the control's
        // whole height.
        final control = Semantics(
          label: semanticLabel,
          container: true,
          // Its sizes hold its height; its width follows its segments.
          child: SizedBox(
            height: frame
                .sizeOf(
                  Size(
                    0,
                    brutalGrownHeight(
                      context,
                      frame.minimumSize?.height ?? theme.controlHeight,
                    ),
                  ),
                )
                .height,
            child: brutalShapedClip(
              theme,
              shape: frame.outlineIn(theme),
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: brutalFrame(
                  theme,
                  rule,
                  width,
                  shape: frame.outlineIn(theme),
                ),
                child: ColoredBox(
                  color: frame.backgroundColor ?? c.surface,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: width),
                    child: row,
                  ),
                ),
              ),
            ),
          ),
        );
        return wide
            ? control
            : Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: control,
              );
      },
    );
  }

  Widget _cell(
    BuildContext context,
    BrutalThemeData theme,
    BrutalSegment<T> s,
    TextStyle style,
    double? width,
    double widest,
    FocusNode node,
    ValueChanged<bool> jump,
    List<BrutalStyle?> layers,
  ) {
    final chosen = s.value == value;
    // Each cell is a radio of the segments' RadioGroup; Home and End choose
    // the first and the last.
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.home): _EndIntent(last: false),
        SingleActivator(LogicalKeyboardKey.end): _EndIntent(last: true),
      },
      child: Actions(
        actions: {
          _EndIntent: CallbackAction<_EndIntent>(
            onInvoke: (intent) {
              jump(intent.last);
              return null;
            },
          ),
        },
        child: MergeSemantics(
          child: RawRadio<T>(
            value: s.value,
            mouseCursor: WidgetStateMouseCursor.clickable,
            toggleable: false,
            focusNode: node,
            autofocus: false,
            groupRegistry: RadioGroup.maybeOf<T>(context),
            enabled: onChanged != null,
            builder: (context, radio) => Semantics(
              label: s.semanticLabel ?? brutalTextOf(s.label),
              child: ExcludeSemantics(
                // All of it takes a press, its gaps too, as RawRadio's
                // detector finds only what the face paints.
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  child: _segmentFace(
                    context,
                    theme,
                    s,
                    style,
                    widest,
                    chosen,
                    {
                      ...radio.states,
                      if (radio.downPosition != null) WidgetState.pressed,
                    },
                    layers,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The room of a segment's glyph and the gap after it.
  static double _iconRoom(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(20) + BrutalSpacing.small;

  Widget _segmentFace(
    BuildContext context,
    BrutalThemeData theme,
    BrutalSegment<T> s,
    TextStyle style,
    double widest,
    bool chosen,
    Set<WidgetState> states,
    List<BrutalStyle?> layers,
  ) {
    final c = theme.colors;
    final layered = RawStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final lit = chosen || states.contains(WidgetState.pressed);
    final words =
        layered.foregroundColor ??
        (disabled
            ? (chosen ? c.surface : c.disabled)
            : lit
            ? c.paper
            : c.foreground);
    final fill = lit
        ? (disabled ? c.disabled : c.foreground)
        : c.foreground.withValues(alpha: 0);
    // The fill runs on under the rules round the cell, so no light seam
    // shows where the two meet on a fraction of a pixel.
    final reach = BrutalCellReach.of(context);
    // Inside the frame's rule, top and bottom.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.borderWidth),
      child: _reaching(
        reach,
        fill,
        AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: layered.formCell(
            context,
            BrutalSurfaceDecoration(
              fill: reach == EdgeInsets.zero
                  ? fill
                  : c.foreground.withValues(alpha: 0),
              border: c.foreground.withValues(alpha: 0),
              foreground: words,
              borderWidth: 0,
            ),
          ),
          ground: fill,
          builder: (context, words) => BrutalCellMark(
            states,
            focus: theme.focusColorOn(lit ? c.foreground : c.surface),
            ink: words,
            pointer: false,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: BrutalSpacing.small),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (s.icon != null) ...[
                    IconTheme.merge(
                      // The glyph grows with the words beside it.
                      data: IconThemeData(
                        size: MediaQuery.textScalerOf(context)
                            .scale(layered.iconSize ?? 20),
                      ),
                      child: s.icon!,
                    ),
                    const SizedBox(width: BrutalSpacing.small),
                  ],
                  Flexible(
                    // Where the longest has no room in its cell, all of them
                    // are set smaller, each being as wide as that one.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth:
                              widest -
                              (s.icon == null ? 0 : _iconRoom(context)),
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: brutalSlot(
                            s.label,
                            style.copyWith(color: words),
                            (w, s) => RawCapCenter(
                              capHeightFactor: BrutalTheme.of(context)
                                  .capHeightFactor,
                              child: Text(
                                w,
                                maxLines: 1,
                                softWrap: false,
                                style: s,
                              ),
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // [face] over [fill] reaching [reach] past its sides; with no reach, [face]
  // draws its own fill.
  static Widget _reaching(EdgeInsets reach, Color fill, Widget face) =>
      reach == EdgeInsets.zero
      ? face
      : BrutalReachingFill(reach: reach, fill: fill, child: face);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('segments', segments.length))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// Home or End: selects the first or the last choice.
class _EndIntent extends Intent {
  const _EndIntent({required this.last});

  final bool last;
}

/// The choices as a [RadioGroup] with a [RawRadioGroupTraversal]. It has a
/// focus node for each choice, so that Home and End can move the focus.
class _SegmentGroup<T> extends StatefulWidget {
  const _SegmentGroup({
    required this.values,
    required this.value,
    required this.onChanged,
    required this.cell,
    required this.layout,
  });

  final List<T> values;
  final T value;
  final ValueChanged<T>? onChanged;
  final Widget Function(
    BuildContext context,
    int index,
    FocusNode node,
    ValueChanged<bool> jump,
  )
  cell;
  final Widget Function(BuildContext context, List<Widget> items) layout;

  @override
  State<_SegmentGroup<T>> createState() => _SegmentGroupState<T>();
}

class _SegmentGroupState<T> extends State<_SegmentGroup<T>> {
  final _nodes = <T, FocusNode>{};

  @override
  void didUpdateWidget(_SegmentGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gone = _nodes.keys.toSet().difference(widget.values.toSet());
    if (gone.isEmpty) return;
    final nodes = [for (final value in gone) _nodes.remove(value)!];
    // Their cells leave the tree in this frame; dispose the nodes after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in nodes) {
        node.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _node(T value) => _nodes.putIfAbsent(
    value,
    () => FocusNode(debugLabel: 'BrutalSegment $value'),
  );

  void _jump(bool last) {
    if (widget.onChanged == null) return;
    final to = last ? widget.values.last : widget.values.first;
    if (to != widget.value) widget.onChanged?.call(to);
    _nodes[to]?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: widget.value,
      // A segment's value may be null (an "All" segment); its radios are not
      // toggleable, so the group never clears the choice.
      onChanged: (next) {
        if (next != widget.value) widget.onChanged?.call(next as T);
      },
      child: RawRadioGroupTraversal<T>(
        child: Builder(
          builder: (context) => widget.layout(context, [
            for (final (i, value) in widget.values.indexed)
              KeyedSubtree(
                key: ObjectKey(value),
                child: widget.cell(context, i, _node(value), _jump),
              ),
          ]),
        ),
      ),
    );
  }
}

/// A whole number with a minus button and a plus button.
///
/// The number can also be typed; it is read on Enter or when the focus leaves,
/// and stays between [min] and [max]. The up and down arrows change it by one,
/// Page Up and Page Down by ten, and a held button repeats.
///
/// ```dart
/// BrutalStepper(value: tickets, min: 0, max: 8, onChanged: (value) => setState(() => tickets = value), semanticLabel: 'Standing tickets')
/// ```
class BrutalStepper extends StatelessWidget {
  /// A number between [min] and [max].
  const BrutalStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.semanticLabel,
    this.errorText,
    this.style,
  }) : assert(min <= max),
       assert(value >= min && value <= max);

  /// The number.
  final int value;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The least number.
  final int min;

  /// The greatest number.
  final int max;

  /// The name for a screen reader, such as "Standing tickets".
  final String? semanticLabel;

  /// The error text below it, with red borders. An empty one shows only the
  /// borders. In a [BrutalFormField] it also shows the error of that one.
  final String? errorText;

  /// Its style, over [BrutalThemeData.stepperStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` and the height of `minimumSize` for
  /// the frame, `foregroundColor` and `iconSize` for the buttons, and
  /// `textStyle` for the number. Doesn't use `padding`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => brutalErrorField(
    errorText: errorText,
    ownSize: true,
    enabled: onChanged != null,
    child: Builder(builder: _stepper),
  );

  Widget _stepper(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final off = onChanged == null;
    final wrong = RawInputDecorator.isErrorOf(context);
    final layers = [style, theme.stepperStyle];
    final frame = RawStyleOf(layers, {
      if (off) WidgetState.disabled,
      if (wrong) WidgetState.error,
    });
    final ruleColor =
        frame.ruleColor(c) ??
        (off
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground);
    final numberStyle = frame.text(
      theme.textTheme.label.copyWith(
        color: off ? c.disabled : c.foreground,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    // The number's cell is as wide as its widest value at the reader's text
    // size, its figures a small space clear of the rules at either side,
    // and the row grows with the figures' line: the cells stay squares as
    // tall as the number's cell.
    final digits = math.max('${max.abs()}'.length, '${min.abs()}'.length);
    final widest = TextPainter(
      text: TextSpan(
        text:
            '${min < 0 ? '-' : ''}'
            '${RawWidgetsLocalizations.of(context).formatDecimal(0) * digits}',
        style: numberStyle,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final numberWidth = math.max(
      _numberWidth,
      (widest.width + 2 * BrutalSpacing.small).ceilToDouble(),
    );
    // Its sizes hold its height; its width follows its number's.
    final h = frame
        .sizeOf(
          Size(
            0,
            math.max(
              brutalGrownHeight(
                context,
                frame.minimumSize?.height ?? theme.controlHeight,
              ),
              (widest.height + 2 * BrutalSpacing.small).ceilToDouble(),
            ),
          ),
        )
        .height;
    widest.dispose();
    Widget cell(RawNumberFieldButtonDetails button) {
      final states = button.states;
      final layered = RawStyleOf(layers, states);
      final disabled = states.contains(WidgetState.disabled);
      final lit = states.contains(WidgetState.pressed);
      return SizedBox(
        width: h - theme.borderWidth,
        child: AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: layered.formCell(
            context,
            BrutalSurfaceDecoration(
              fill: lit ? c.foreground : c.foreground.withValues(alpha: 0),
              border: c.foreground.withValues(alpha: 0),
              foreground:
                  layered.foregroundColor ??
                  (disabled ? c.disabled : (lit ? c.paper : c.foreground)),
              borderWidth: 0,
            ),
          ),
          child: BrutalKeyedRow(
            color: brutalPointed(states) ? c.foreground : null,
            child: Center(
              child: brutalGlyph(
                context,
                button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                size: layered.iconSize ?? 20,
              ),
            ),
          ),
        ),
      );
    }

    Widget rule() => SizedBox(
      width: theme.borderWidth,
      child: ColoredBox(color: ruleColor),
    );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        height: h,
        child: BrutalSurface(
          clipBehavior: Clip.antiAlias,
          decoration: frame.form(
            BrutalSurfaceDecoration(
              fill: frame.backgroundColor ?? c.surface,
              border: ruleColor,
              foreground: c.foreground,
            ),
          ),
          child: RawNumberField(
            value: value.toDouble(),
            onChanged: off
                ? null
                : (to) {
                    if (to != null && to.round() != value) {
                      onChanged!(to.round());
                    }
                  },
            min: min.toDouble(),
            max: max.toDouble(),
            pageStep: 10,
            fractionDigits: 0,
            semanticLabel: semanticLabel,
            buttonBuilder: (context, button) => cell(button),
            fieldBuilder: (context, field) {
              // The cell's ground: a press anywhere in it (over or under the
              // number) is the number's, as a text field's is.
              return MouseRegion(
                cursor: off
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.text,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: off ? null : field.focusNode.requestFocus,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    // The rules beside the number are its own: a tap on them is
                    // the number's, as a screen reader's outline takes them in.
                    children: [
                      rule(),
                      SizedBox(
                        width: numberWidth,
                        child: BrutalCellMark(
                          // The keys' bar, or under a pointer the rule a cell
                          // of a ruled group takes, as the steppers beside it.

                          off ? const {} : field.states,
                          focus: c.foreground,
                          ink: c.foreground,
                          child: Center(
                            child: RawCapCenter(
                              capHeightFactor: theme.capHeightFactor,
                              child: RawTextField(
                                controller: field.controller,
                                focusNode: field.focusNode,
                                keyboardType: field.keyboardType,
                                inputFormatters: field.inputFormatters,
                                onEditingComplete: field.onEditingComplete,
                                readOnly: off,
                                enableInteractiveSelection: !off,
                                textAlign: TextAlign.center,
                                cursorColor: c.foreground,
                                cursorWidth: 2,
                                style: brutalFieldBaseStyle(theme)
                                    .merge(numberStyle),
                                selectionColor: c.signal.withValues(alpha: 0.4),
                                keyboardAppearance: c.brightness,
                                contextMenuBuilder:
                                    BrutalTextSelectionMenu.editable,
                                selectionControls:
                                    BrutalTextSelectionControls.forPlatform(
                                      defaultTargetPlatform,
                                    ),
                                magnifierConfiguration:
                                    BrutalTextMagnifier.configuration,
                              ),
                            ),
                          ),
                        ),
                      ),
                      rule(),
                    ],
                  ),
                ),
              );
            },
            // The input joins ui_core's node, which takes its value from it: the
            // number is heard once, with its name and its steps.
            layoutBuilder: (context, field, decrement, increment) => Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [decrement, field, increment],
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
      ..add(IntProperty('value', value))
      ..add(IntProperty('min', min))
      ..add(IntProperty('max', max));
  }

  // The number's cell at its narrowest: a square of the control's height.
  static const double _numberWidth = 48;
}
