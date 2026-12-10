/// Clay's choices: a checkbox and a radio pressed into the background that puff
/// up in the accent when chosen, a switch's clay ball rolling in its groove,
/// a segmented groove whose choice rises out of it, and chips.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart' show ClayPressDepth;
import 'entry.dart' show ClayFormField;
import 'fonts.dart';
import 'shared/menu.dart';
import 'shared/radio.dart';
import 'shared/spring.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/corners.dart';
import 'shared/error_rims.dart';
import 'shared/mound.dart';

/// A Clay checkbox: a small square well pressed into the background; checked, it
/// puffs up into a coral volume with a dark check drawn across it. Mixed
/// shows a dash. [isError] borders it in the danger colour.
///
/// ```dart
/// ClayCheckbox(value: true, onChanged: (value) {}, semanticLabel: 'Done')
/// ```
class ClayCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const ClayCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null is mixed, with [tristate].
  final bool? value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press steps through mixed as well.
  final bool tristate;

  /// Whether its value is wrong: a danger border.
  final bool isError;

  /// What a screen reader calls it, when no words beside it say.
  final String? semanticLabel;

  /// This checkbox's own style, over [ClayThemeData.checkboxStyle]: `fill`
  /// the checked clay, `foreground` the check, `minimumSize` its side.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  void _next() {
    onChanged?.call(switch (value) {
      false => true,
      true => tristate ? null : false,
      null => false,
    });
  }

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    final theme = ClayTheme.of(context);
    return RawButton(
      onPressed: onChanged == null ? null : _next,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      isError: wrong,
      semanticLabel: semanticLabel,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.checkboxStyle], states);
        return clayTapTarget(
          context,
          layered,
          child: ClayCheckMark(
            value: value,
            states: states,
            isError: wrong,
            style: layered,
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
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

/// Checkboxes for one question, under one label: a [ClayFormField]'s
/// [labelText] over a box per one of [options], each beside its words with
/// the whole row one target, and the help or the error under them. The
/// set's value is one [Set]. [selectAllLabel] adds a box over the options,
/// mixed (a dash) while only some are checked, the options set in under it.
/// [direction] [Axis.horizontal] lays them along a row, wrapping.
///
/// Each box is its own Tab stop and Space checks it. The label names the
/// group to a screen reader and the error (else the help) is its hint; in
/// error each box takes the danger rim and says it is invalid. A null
/// [onChanged] disables them.
///
/// Reads [style] as [ClayCheckbox] does, over [ClayThemeData.checkboxStyle].
///
/// ```dart
/// ClayCheckboxGroup<String>(labelText: 'Remind me', options: const ['Morning', 'Evening'], labelOf: (v) => v, value: when, onChanged: (next) => setState(() => when = next))
/// ```
class ClayCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per one of [options], under one label.
  const ClayCheckboxGroup({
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
    this.isRequired = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.inset = true,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its box, which a screen reader says too.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null disables the
  /// group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the select-all box's press.
  final bool Function(T value)? isEnabled;

  /// The question the boxes answer, over them.
  final String? labelText;

  /// Help under the boxes.
  final String? helperText;

  /// What is wrong, under the boxes in the danger colour; null while the
  /// answer is fine.
  final String? errorText;

  /// Whether it must be answered: the label says so.
  final bool isRequired;

  /// The words of a box over the options that checks or clears them all;
  /// null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along a row.
  final Axis direction;

  /// Whether its label, help and error start where a text field's words do,
  /// as [ClayFormField.inset] says.
  final bool inset;

  /// The boxes' style, over [ClayThemeData.checkboxStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`
  /// and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => ClayFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    isRequired: isRequired,
    enabled: onChanged != null,
    inset: inset,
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
            : Wrap(spacing: ClaySpacing.large, children: rows);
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
                start: ClaySpacing.large,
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
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(FlagProperty('inset', value: inset, ifFalse: 'at the edge'))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

// One row of a ClayCheckboxGroup: the box beside its words, the whole row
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
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final wrong = RawInputDecorator.isErrorOf(context);
    final change = onChanged;
    return RawButton(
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClayCheckMark(
              value: value,
              states: states,
              isError: wrong,
              style: RawStyleOf([style, theme.checkboxStyle], states),
            ),
            const SizedBox(width: ClaySpacing.medium),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.body.copyWith(
                  color: states.contains(WidgetState.disabled)
                      ? c.textDisabled
                      : c.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The checkbox's surface alone, in [states] at [value], for a row or a cell
/// that is itself the control.
///
/// ```dart
/// const ClayCheckMark(value: true, states: {})
/// ```
class ClayCheckMark extends StatelessWidget {
  /// A check surface at [value].
  const ClayCheckMark({
    super.key,
    required this.value,
    required this.states,
    this.isError = false,
    this.style,
  });

  /// Checked, unchecked, or mixed (null).
  final bool? value;

  /// The control's states.
  final Set<WidgetState> states;

  /// Whether its value is wrong.
  final bool isError;

  /// Its resolved style.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final on = value != false;
    final layered = style ?? const RawStyleOf(<RawStyle?>[], <WidgetState>{});
    final side = layered.squareOf(24);
    final fill = layered.backgroundColor ?? c.accent;
    final radius = clayCornerRadius(
      theme,
      layered,
      RawCorner.small,
      own: math.min(theme.shapeScheme.corners.small - 1, side / 3),
    );
    var face = on
        ? (disabled
              ? ClaySurfaceDecoration.flat(c, color: c.well, radius: radius)
              : ClaySurfaceDecoration.raised(c, color: fill, radius: radius))
        : ClaySurfaceDecoration.well(
            c,
            color: disabled ? c.trackOff : c.track,
            radius: radius,
          );
    face = clayErrorRims(
      face.copyWith(
        press: states.contains(WidgetState.pressed) ? 1 : 0,
        lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
        shadeOpacity: !on && disabled ? face.shadeOpacity * 0.4 : null,
      ),
      c,
      error: isError,
      focused: states.contains(WidgetState.focused),
    );
    face = clayStyledDecoration(
      face,
      theme,
      layered,
      RawCorner.small,
      own: radius,
    );
    final mark =
        layered.foregroundColor ??
        (disabled ? c.textDisabled : c.onColor(fill));
    return SizedBox.square(
      dimension: side,
      child: AnimatedClaySurface(
        decoration: face,
        child: ClaySpring(
          target: on ? 1 : 0,
          damping: ClayTheme.of(context).motion.colorSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.colorSpring.stiffness,
          builder: (context, t) => _Cup(
            show: disabled ? 0 : 1 - t,
            states: states,
            inset:
                layered.padding(Directionality.of(context)) ??
                EdgeInsets.all(side * 0.13),
            outer: face,
            child: CustomPaint(
              painter: value == null
                  ? _DashPainter(mark.withValues(alpha: t.clamp(0.0, 1.0)))
                  : ClayCheckPainter(
                      mark,
                      progress: t.clamp(0.0, 1.0),
                      stroke: side / 10,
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
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

// An empty control's pale well inside its deep rim of track: the rim shows
// its edge, the well keeps it from reading as a filled block. [show]
// fades it as the control fills. Under the pointer its clay comes up as a
// low mound; a press pushes it down into the track, out of sight.
class _Cup extends StatelessWidget {
  const _Cup({
    required this.show,
    required this.states,
    required this.inset,
    required this.outer,
    required this.child,
  });

  // In error with the keys on it, the mark's edge holds the danger colour
  // and its rim is too thin for the focus ring inside it: the cup takes the
  // focus ring instead, just inside the danger one.
  bool get _ringed =>
      states.contains(WidgetState.error) &&
      states.contains(WidgetState.focused);

  final double show;

  // The control's states.
  final Set<WidgetState> states;

  // How far in from the mark's edge the cup sits, and the mark it sits in:
  // its corners are the mark's less the inset (family rule 8).
  final EdgeInsets inset;
  final ClaySurfaceDecoration outer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pressed = states.contains(WidgetState.pressed);
    final opacity = pressed ? 0.0 : show.clamp(0.0, 1.0);
    if (opacity < 0.01) return child;
    final c = ClayTheme.of(context).colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: inset,
          child: Opacity(
            opacity: opacity,
            child: AnimatedClaySurface(
              decoration: clayNestedIn(
                states.contains(WidgetState.hovered)
                    ? ClaySurfaceDecoration.flat(c).copyWith(lift: 0.6)
                    : ClaySurfaceDecoration.well(c),
                outer,
                inset,
              ).copyWith(focus: _ringed ? 1 : 0, focusColor: c.focus),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(size.width * 0.28, size.height / 2),
      Offset(size.width * 0.72, size.height / 2),
      Paint()
        ..strokeWidth = size.width / 10
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// A Clay radio: a round cup pressed into the background; the chosen one holds a
/// coral ball that swells into it.
///
/// It is Flutter's [RawRadio]. Inside a [RadioGroup] (with ui_core's
/// [RawRadioGroupTraversal] round the radios), the group holds the choice:
/// one Tab stop, the arrows choosing as they move. On its own, [groupValue]
/// holds it and [onChanged] hears it. A screen reader hears a radio, checked
/// or not, one of a group.
///
/// ```dart
/// RadioGroup<String>(groupValue: 'morning', onChanged: (v) {}, child: const Row(children: [ClayRadio<String>(value: 'morning', semanticLabel: 'Morning'), ClayRadio<String>(value: 'evening', semanticLabel: 'Evening')]))
/// ```
class ClayRadio<T> extends StatefulWidget {
  /// The radio for [value], in the [RadioGroup] round it or in a group
  /// whose choice is [groupValue].
  const ClayRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio stands for.
  final T value;

  /// The group's choice, outside a [RadioGroup]; this radio is chosen when
  /// it equals [value]. Inside one, the group's.
  final T? groupValue;

  /// Called with [value] when chosen, outside a [RadioGroup]; inside one,
  /// the group hears it.
  final ValueChanged<T>? onChanged;

  /// Whether it can be chosen; null: when [onChanged] is set or a
  /// [RadioGroup] is round it.
  final bool? enabled;

  /// What a screen reader calls it, when no words beside it say.
  final String? semanticLabel;

  /// This radio's own style, over [ClayThemeData.radioStyle]: `fill` the
  /// ball, `minimumSize` the cup.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<ClayRadio<T>> createState() => _ClayRadioState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ClayRadioState<T> extends State<ClayRadio<T>> {
  FocusNode? _own;
  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  // Its own registry, outside a RadioGroup: [ClayRadio.groupValue] and
  // [ClayRadio.onChanged].
  late final _OwnRegistry<T> _ownRegistry = _OwnRegistry<T>(this);

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    final enabled =
        widget.enabled ?? (group != null || widget.onChanged != null);
    // A radio of a set in a field in error.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: group ?? _ownRegistry,
        enabled: enabled && (group != null || widget.onChanged != null),
        // Hit all over, the tap target's margin too: RawRadio takes a press
        // only where its face is hit.
        builder: (context, radio) => Semantics(
          label: widget.semanticLabel,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              child: clayTapTarget(
                context,
                RawStyleOf([
                  widget.style,
                  ClayTheme.of(context).radioStyle,
                ], radio.states),
                child: ClayRadioMark(
                  chosen: radio.value ?? false,
                  states: {
                    ...radio.states,
                    if (radio.downPosition != null) WidgetState.pressed,
                    if (wrong) WidgetState.error,
                  },
                  style: widget.style,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OwnRegistry<T> extends RadioGroupRegistry<T> {
  _OwnRegistry(this.state);

  final _ClayRadioState<T> state;

  @override
  T? get groupValue => state.widget.groupValue;

  @override
  ValueChanged<T?> get onChanged => (value) {
    if (value != null) state.widget.onChanged?.call(value);
  };

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}

/// A radio's cup and ball alone, for a row that is itself the control.
///
/// ```dart
/// const ClayRadioMark(chosen: true, states: {})
/// ```
class ClayRadioMark extends StatelessWidget {
  /// A cup, its ball in when [chosen].
  const ClayRadioMark({
    super.key,
    required this.chosen,
    required this.states,
    this.style,
  });

  /// Whether the ball is in.
  final bool chosen;

  /// The control's states.
  final Set<WidgetState> states;

  /// The radio's own style, over [ClayThemeData.radioStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.radioStyle], states);
    final side = layered.squareOf(24);
    final disabled = states.contains(WidgetState.disabled);
    final fill = layered.backgroundColor ?? c.accent;
    final pad = layered.padding(Directionality.of(context));
    final well = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: chosen
            ? null
            : disabled
            ? c.trackOff
            : c.track,
        radius: side / 2,
      ),
      theme,
      layered,
      RawCorner.full,
      own: side / 2,
    );
    final rimmed = clayErrorRims(
      well.copyWith(shadeOpacity: disabled ? 0.1 : null),
      c,
      error: states.contains(WidgetState.error),
      focused: states.contains(WidgetState.focused),
    );
    // The ball fills the well but for its padding, when the style gives one.
    final most = pad == null
        ? side * 0.58
        : math.max(0.0, side - math.max(pad.horizontal, pad.vertical));
    return SizedBox.square(
      dimension: side,
      child: AnimatedClaySurface(
        decoration: rimmed,
        child: ClaySpring(
          target: chosen ? 1 : 0,
          damping: ClayTheme.of(context).motion.colorSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.colorSpring.stiffness,
          builder: (context, t) {
            final ball = most * t.clamp(0.0, 1.0);
            if (ball < 1) {
              return _Cup(
                show: disabled ? 0 : 1 - t,
                states: states,
                inset: pad ?? EdgeInsets.all(side * 0.13),
                outer: well,
                child: const SizedBox.expand(),
              );
            }
            // Concentric with the well (family rule 8).
            final nested = clayNestedIn(
              disabled
                  ? ClaySurfaceDecoration.flat(c, color: c.textDisabled)
                  : ClaySurfaceDecoration.raised(c, color: fill).copyWith(
                      press: states.contains(WidgetState.pressed) ? 1 : 0,
                      lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
                    ),
              well,
              EdgeInsets.all((side - ball) / 2),
            );
            return Center(
              child: SizedBox.square(
                dimension: ball,
                child: ClaySurface(decoration: nested),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'));
  }
}

/// Radios and their words, one choice of [options]: each row a cup beside
/// its text, the whole row one target. It is Flutter's [RadioGroup], each
/// row a [RawRadio], with ui_core's [RawRadioGroupTraversal]: Tab reaches the
/// group once, at its choice (or its first that can be chosen, also when the
/// choice is turned off); the arrows choose as they move, round its ends and
/// past a choice turned off, Down and Right onward (Left right to left);
/// Space chooses. A screen reader hears each row as a radio, checked or not.
/// A null [onChanged] disables it.
///
/// A row can show a swatch or a glyph between its cup and its text
/// ([leadingOf]): a palette picker is a group of these, each palette by its
/// colour and its name, so a screen reader hears one choice of six.
///
/// ```dart
/// ClayRadioGroup<String>(options: const ['morning', 'evening'], groupValue: 'morning', labelOf: (v) => v == 'morning' ? 'Morning' : 'Evening', onChanged: (v) {})
/// ```
class ClayRadioGroup<T> extends StatelessWidget {
  /// A group of [options], [groupValue] chosen.
  const ClayRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.leadingOf,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The choices, in order.
  final List<T> options;

  /// The one chosen; none when null.
  final T? groupValue;

  /// The text beside a choice's cup, which a screen reader says too.
  final String Function(T value) labelOf;

  /// A swatch or a glyph between a choice's cup and its text, as a list
  /// row's leading part: decoration, which a screen reader does not hear;
  /// null for a choice (or the group) with none.
  ///
  /// ```dart
  /// ClayRadioGroup<RawNamedPalette>(options: const [ClayThemeData.defaultPalette], groupValue: ClayThemeData.defaultPalette, labelOf: (p) => p.label, leadingOf: ClayPaletteSwatch.new, onChanged: (p) {})
  /// ```
  final Widget? Function(T value)? leadingOf;

  /// Called with the choice made; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be made; null: all can.
  final bool Function(T value)? isEnabled;

  /// Which way the rows run.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// The cups' style, over [ClayThemeData.radioStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    // Each row one radio: the cup and its words read as one, checked or not.
    final rows = [
      for (final option in options)
        ClayGroupRadio<T>(
          value: option,
          label: labelOf(option),
          enabled: change != null && (isEnabled?.call(option) ?? true),
          builder: (context, states) {
            final off = states.contains(WidgetState.disabled);
            final leading = leadingOf?.call(option);
            final layered = RawStyleOf([style, theme.radioStyle], states);
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: theme.controlHeight),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  ClayRadioMark(
                    chosen: states.contains(WidgetState.selected),
                    states: states,
                    style: style,
                  ),
                  const SizedBox(width: ClaySpacing.medium),
                  if (leading != null) ...[
                    // Decoration: the row's words name the choice.
                    ExcludeSemantics(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: off ? c.textDisabled : c.textSecondary,
                        ),
                        child: leading,
                      ),
                    ),
                    const SizedBox(width: ClaySpacing.medium),
                  ],
                  Flexible(
                    child: Text(
                      labelOf(option),
                      style: theme.textTheme.body
                          .copyWith(color: off ? c.textDisabled : c.text)
                          .merge(layered.textStyle),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
    ];
    final Widget layout = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          )
        : Wrap(spacing: ClaySpacing.large, children: rows);
    final label = semanticLabel;
    return RadioGroup<T>(
      groupValue: groupValue,
      // A group that takes no choice turns each radio off.
      onChanged: (v) {
        if (v != null) change?.call(v);
      },
      child: RawRadioGroupTraversal<T>(
        child: label == null ? layout : Semantics(label: label, child: layout),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A Clay switch: a ball of white clay in a groove pressed into the background.
/// On, the groove fills with the accent and the ball rolls to its end; it
/// can be dragged. A press squashes the ball a little.
///
/// ```dart
/// ClaySwitch(value: true, onChanged: (value) {}, semanticLabel: 'Reminders')
/// ```
class ClaySwitch extends StatefulWidget {
  /// A switch at [value].
  const ClaySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it, when no words beside it say.
  final String? semanticLabel;

  /// This switch's own style, over [ClayThemeData.switchStyle]: `fill` the
  /// groove when on, `foreground` the ball.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<ClaySwitch> createState() => _ClaySwitchState();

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

class _ClaySwitchState extends State<ClaySwitch>
    with SingleTickerProviderStateMixin {
  static const double _width = 56;
  static const double _height = 32;
  static const double _inset = 3;
  static const double _ball = _height - 2 * _inset;
  static const double _travel = _width - _ball - 2 * _inset;

  // How far the ball rolls in the track the style sizes; [_travel] untouched.
  double _rolls = _travel;

  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  bool _dragging = false;

  @override
  void didUpdateWidget(ClaySwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !_dragging) _settle(widget.value);
  }

  void _settle(bool on) {
    _position.springTo(
      on ? 1 : 0,
      RawMotionPolicy.of(context).spatial(
        dampingRatio: ClayTheme.of(context).motion.slideSpring.dampingRatio,
        stiffness: ClayTheme.of(context).motion.slideSpring.stiffness,
      ),
    );
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _dragUpdate(DragUpdateDetails details) {
    final dx = details.primaryDelta ?? 0;
    _position.value = (_position.value + (_rtl ? -dx : dx) / _rolls).clamp(
      0.0,
      1.0,
    );
  }

  void _dragEnd(DragEndDetails details) {
    setState(() => _dragging = false);
    final v = details.primaryVelocity ?? 0;
    final next = v.abs() > 300 ? ((v > 0) != _rtl) : _position.value > 0.5;
    if (next != widget.value) widget.onChanged?.call(next);
    _settle(next);
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    return RawButton(
      onPressed: enabled ? () => widget.onChanged!(!widget.value) : null,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      role: RawButtonRole.toggleSwitch,
      checked: widget.value,
      semanticLabel: widget.semanticLabel,
      builder: (context, states, _) {
        final layered = RawStyleOf([widget.style, theme.switchStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed) || _dragging;
        final focused = states.contains(WidgetState.focused);
        final onFill = layered.backgroundColor ?? c.accent;
        final size = layered.sizeOf(const Size(_width, _height));
        final pad =
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(_inset);
        final across = math.max(0.0, size.height - pad.vertical);
        _rolls = math.max(1.0, size.width - across - pad.horizontal);
        return clayTapTarget(
          context,
          layered,
          child: GestureDetector(
            excludeFromSemantics: true,
            onHorizontalDragStart: enabled
                ? (_) => setState(() => _dragging = true)
                : null,
            onHorizontalDragUpdate: enabled ? _dragUpdate : null,
            onHorizontalDragEnd: enabled ? _dragEnd : null,
            child: MouseRegion(
              cursor: enabled
                  ? (_dragging
                        ? SystemMouseCursors.grabbing
                        : SystemMouseCursors.click)
                  : SystemMouseCursors.basic,
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: AnimatedBuilder(
                  animation: _position,
                  builder: (context, _) {
                    final t = _position.value.clamp(0.0, 1.0);
                    final off = ClaySurfaceDecoration.well(
                      c,
                      color: disabled ? c.trackOff : c.track,
                      radius: size.height / 2,
                    );
                    final on = ClaySurfaceDecoration.well(
                      c,
                      color: disabled ? c.well : onFill,
                      radius: size.height / 2,
                    );
                    final groove =
                        clayStyledDecoration(
                          ClaySurfaceDecoration.lerp(off, on, t),
                          theme,
                          layered,
                          RawCorner.full,
                          own: size.height / 2,
                        ).copyWith(
                          focus: focused ? 1 : 0,
                          focusColor: t > 0.5 ? c.onColor(onFill) : c.focus,
                          shadeOpacity: disabled ? 0.1 : null,
                        );
                    final ballFill = layered.foregroundColor ?? c.knob;
                    final rolled = disabled
                        ? ClaySurfaceDecoration.flat(
                            c,
                            color: c.knobDisabled,
                            radius: _ball,
                          )
                        : ClaySurfaceDecoration.raised(
                            c,
                            color: ballFill,
                            radius: _ball,
                          ).copyWith(
                            press: pressed ? 1 : 0,
                            lift:
                                states.contains(WidgetState.hovered) && !pressed
                                ? 0.6
                                : 0,
                            // The ball's shadow takes the groove's hue as it
                            // rolls into colour.
                            shade: Color.lerp(
                              c.shadeOf(ballFill),
                              c.shadeOf(onFill),
                              t,
                            ),
                          );
                    // Concentric with the track (family rule 8).
                    final ball = clayNestedIn(rolled, groove, pad);
                    final x = pad.left + _rolls * (_rtl ? 1 - t : t);
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: ClaySurface(decoration: groove)),
                        Positioned(
                          left: x,
                          top: pad.top,
                          width: across,
                          height: across,
                          child: AnimatedClaySurface(decoration: ball),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Whether a glyph stands beside a part's words: not under large text
/// (150% and up), where the text alone carry it and keep their space.
bool _glyphsBesideWords(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) < 15;

/// One segment of a [ClaySegmentedButton].
@immutable
class ClaySegment<T> {
  /// A segment for [value], reading [label].
  const ClaySegment({required this.value, required this.label, this.icon});

  /// The value it stands for.
  final T value;

  /// Its text.
  final Widget label;

  /// A glyph before its text; under large text the text stands alone.
  final Widget? icon;
}

/// A Clay segmented button: a groove pressed into the background holding its
/// segments; the chosen one rises out of it as a white clay thumb that
/// slides from segment to segment. Every segment is as wide as the widest.
/// It fills its row below 600 px; above, it hugs its segments. One choice of
/// several, it is a radio group: one Tab stop, on the choice; the arrows
/// choose as they move, round its ends; a screen reader hears each segment
/// as a radio, checked or not.
///
/// ```dart
/// ClaySegmentedButton<String>(segments: const [ClaySegment(value: 'week', label: Text('Week')), ClaySegment(value: 'month', label: Text('Month'))], selected: 'week', onChanged: (value) {})
/// ```
class ClaySegmentedButton<T> extends StatelessWidget {
  /// A segmented button over [segments], [selected] chosen.
  const ClaySegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expanded,
    this.semanticLabel,
    this.style,
  });

  /// The segments, two or more.
  final List<ClaySegment<T>> segments;

  /// The chosen segment's value.
  final T selected;

  /// Called with the value chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it fills its row; null: below 600 px of window.
  final bool? expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// This button's own style, over [ClayThemeData.segmentedButtonStyle]:
  /// `fill` the thumb, `foreground` the chosen words.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(segments.length >= 2, 'A segmented button has two segments.');
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    // The groove: the style's outline, line, depth and shadows, its sizes.
    final frame = RawStyleOf(
      [style, theme.segmentedButtonStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final height = frame.sizeOf(Size(0, theme.controlHeight)).height;
    final fill = expanded ?? MediaQuery.sizeOf(context).width < 600;
    final index = math.max(0, segments.indexWhere((s) => s.value == selected));
    final label = theme.textTheme.label;
    final painter = TextPainter(textDirection: TextDirection.ltr);
    final glyphs = _glyphsBesideWords(context);
    var widest = 0.0;
    for (final s in segments) {
      painter.text = TextSpan(
        text: clayTextOf(s.label) ?? '',
        style: label
            .copyWith(
              fontWeight: FontWeight.w600,
              fontVariations: clayWeight(FontWeight.w600),
            )
            .merge(frame.textStyle),
      );
      painter.layout();
      final glyph = s.icon != null && glyphs ? (frame.iconSize ?? 18) + 10 : 0;
      widest = math.max(widest, painter.width + glyph);
    }
    painter.dispose();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final slot = widest * scale + 2 * ClaySpacing.roomy;
    const inset = 4.0;
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        radius: theme.shapeScheme.corners.medium,
      ).copyWith(shadeOpacity: enabled ? null : 0.1),
      theme,
      frame,
      RawCorner.medium,
    );
    final body = LayoutBuilder(
      builder: (context, box) {
        final natural = fill && box.hasBoundedWidth
            ? box.maxWidth
            : math.min(
                slot * segments.length + 2 * inset,
                box.hasBoundedWidth ? box.maxWidth : double.infinity,
              );
        final width = frame.sizeOf(Size(natural, height)).width;
        final each = (width - 2 * inset) / segments.length;
        // Where side by side the widest segment's words would be cut (large
        // text, a narrow column), the segments stand one under another, the
        // thumb sliding down the groove.
        final stacked =
            segments.length > 1 &&
            each < widest * scale + 2 * ClaySpacing.small + 2;
        // Stacked, each row still takes a finger's tap: the touch floor
        // on every input, as the thumb is drawn at the row's height.
        final row = stacked
            ? math.max(
                height - inset * 2,
                RawTapTargets.of(context).touch.height,
              )
            : height - inset * 2;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final thumbStates = <WidgetState>{
          WidgetState.selected,
          if (!enabled) WidgetState.disabled,
        };
        final layered = RawStyleOf([
          style,
          theme.segmentedButtonStyle,
        ], thumbStates);
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: stacked && box.hasBoundedWidth ? box.maxWidth : width,
            height: stacked ? row * segments.length + inset * 2 : height,
            child: Stack(
              children: [
                Positioned.fill(child: ClaySurface(decoration: groove)),
                ClaySpring(
                  target: index.toDouble(),
                  builder: (context, t) {
                    final at = rtl ? segments.length - 1 - t : t;
                    return Positioned(
                      left: stacked ? inset : inset + at * each,
                      right: stacked ? inset : null,
                      top: stacked ? inset + t * row : inset,
                      width: stacked ? null : each,
                      height: row,
                      // Concentric with the groove (family rule 8).
                      child: ClaySurface(
                        decoration: clayNestedIn(
                          clayReliefOf(
                            enabled
                                ? ClaySurfaceDecoration.raised(
                                    c,
                                    color: layered.backgroundColor ?? c.risen,
                                  )
                                : ClaySurfaceDecoration.flat(c),
                            layered,
                          ),
                          groove,
                          const EdgeInsets.all(inset),
                        ),
                      ),
                    );
                  },
                ),
                // The segments reach the groove's whole height (a finger's
                // tap and more); each draws its words and rim inset like the
                // thumb.
                Positioned.fill(
                  left: inset,
                  right: inset,
                  top: stacked ? inset : 0,
                  bottom: stacked ? inset : 0,
                  // Flutter's radio group, each segment a radio in it.
                  child: RadioGroup<T>(
                    groupValue: selected,
                    onChanged: (v) {
                      if (v != null) onChanged?.call(v);
                    },
                    child: RawRadioGroupTraversal<T>(
                      child: Flex(
                        direction: stacked ? Axis.vertical : Axis.horizontal,
                        children: [
                          for (final (i, s) in segments.indexed)
                            Expanded(
                              child: ClayGroupRadio<T>(
                                value: s.value,
                                label: clayTextOf(s.label) ?? '',
                                enabled: enabled,
                                builder: (context, states) => _Segment<T>(
                                  segment: s,
                                  chosen: i == index,
                                  states: states,
                                  style: style,
                                  groove: groove,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    return Semantics(container: true, label: semanticLabel, child: body);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String?>(
          'segments',
          segments.map((s) => clayTextOf(s.label)),
        ),
      )
      ..add(DiagnosticsProperty<T>('selected', selected))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// A segment's face: its words and, focused, its rim; the radio round it
// takes the press and the focus.
class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.chosen,
    required this.states,
    required this.style,
    required this.groove,
  });

  final ClaySegment<T> segment;
  final bool chosen;
  final Set<WidgetState> states;
  final ClayStyle? style;

  // The groove the segment sits in; its focus rim keeps to the thumb's
  // corners, the groove's less the inset.
  final ClaySurfaceDecoration groove;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.segmentedButtonStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final words = disabled
        ? c.textDisabled
        : chosen
        ? (layered.foregroundColor ?? c.text)
        : c.textSecondary;
    final weight = chosen ? FontWeight.w600 : FontWeight.w500;
    final focused = states.contains(WidgetState.focused);
    final thumb = clayNestedIn(
      ClaySurfaceDecoration.well(c),
      groove,
      const EdgeInsets.all(4),
    );
    return clayTapTarget(
      context,
      layered,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ClaySpacing.tight),
        child: ClayPressDepth(
          pressed: states.contains(WidgetState.pressed),
          builder: (depth) => CustomPaint(
            foregroundPainter: focused
                ? _SegmentRim(
                    c.focus,
                    thumb.radius,
                    theme.shapeScheme.corners.style,
                    thumb.shape,
                  )
                : null,
            // The chosen segment's words ride its thumb; another's clay
            // comes up in the groove under the pointer and sinks under a
            // press, its words with it.
            child: AnimatedClaySurface(
              decoration: clayMound(
                c,
                chosen || disabled ? const {} : states,
                // Between the groove's clay and the thumb's: the white thumb
                // stays the choice.
                color: Color.lerp(groove.color, c.risen, 0.5),
                ground: groove.color,
                edge: theme.edge,
                radius: thumb.radius,
                shape: thumb.shape,
              ),
              child: Transform.translate(
                offset: Offset(0, chosen ? depth : 0),
                child: Center(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ClaySpacing.small,
                        ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (segment.icon != null &&
                            _glyphsBesideWords(context)) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 18,
                              color: words,
                            ),
                            child: segment.icon!,
                          ),
                          const SizedBox(width: ClaySpacing.small),
                        ],
                        Flexible(
                          child: claySlot(
                            segment.label,
                            theme.textTheme.label
                                .copyWith(
                                  color: words,
                                  fontWeight: weight,
                                  fontVariations: clayWeight(weight),
                                )
                                .merge(layered.textStyle),
                            (w, s) => RawCapCenter(
                              capHeightFactor: ClayTheme.of(context)
                                  .capHeightFactor,
                              child: Text(
                                w,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: s,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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
}

// A focused segment's 2 px rim, inside its slot, concentric with the thumb.
class _SegmentRim extends CustomPainter {
  _SegmentRim(this.color, this.radius, this.corners, this.shape);

  final Color color;
  final double radius;
  final RawCornerStyle corners;
  final OutlinedBorder? shape;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final r = math.max(0.0, radius - 1);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    final own = shape;
    if (own != null) {
      final cut = RawCornerBorder.maybeFrom(own)
          ?.inset(const EdgeInsets.all(1));
      canvas.drawPath((cut ?? own).getOuterPath(rect.inflate(1)), rim);
      return;
    }
    if (clayStyleOutline(corners, r, rect.size) case final outline?) {
      canvas.drawPath(outline.getOuterPath(rect), rim);
      return;
    }
    canvas.drawRSuperellipse(
      RSuperellipse.fromRectAndRadius(rect, Radius.circular(r)),
      rim,
    );
  }

  @override
  bool shouldRepaint(_SegmentRim old) =>
      old.color != color ||
      old.radius != radius ||
      old.corners != corners ||
      old.shape != shape;
}

/// A Clay chip: a small pill of white clay; on, it warms toward the accent
/// and shows a check before its text. [onSelected] makes it a filter chip;
/// with [onPressed] instead it is an action chip; with [onDeleted] it shows
/// a remove key at its end.
///
/// ```dart
/// ClayChip(label: const Text('Morning'), selected: true, onSelected: (on) {})
/// ```
class ClayChip extends StatelessWidget {
  /// A chip reading [label].
  const ClayChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onDeleted,
    this.icon,
    this.style,
    this.focusNode,
  });

  /// Its text.
  final Widget label;

  /// Whether a filter chip is on.
  final bool selected;

  /// Called with the new state of a filter chip; null with [onPressed]
  /// null turns it off.
  final ValueChanged<bool>? onSelected;

  /// Called when an action chip is pressed.
  final VoidCallback? onPressed;

  /// Called by the remove key; null shows none.
  final VoidCallback? onDeleted;

  /// A glyph before its text (an off filter chip's; on, the check stands
  /// there).
  final Widget? icon;

  /// This chip's own style, over [ClayThemeData.chipStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final filter = onSelected != null;
    final action = filter ? () => onSelected!(!selected) : onPressed;
    const height = 36.0;
    return RawButton(
      onPressed: action,
      focusNode: focusNode,
      selected: filter && selected,
      semanticSelected: filter ? selected : null,
      semanticLabel: clayTextOf(label),
      excludeSemantics: clayTextOf(label) != null,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.chipStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final on = filter && selected;
        final fill =
            layered.backgroundColor ?? (on ? clayChosenFill(c) : c.clay);
        // A tight height (36, or the style's sizes), the width the content's.
        final box = layered.boxOf(
          const BoxConstraints.tightFor(height: height),
        );
        final round = (box.maxHeight.isFinite ? box.maxHeight : height) / 2;
        final radius = clayCornerRadius(
          theme,
          layered,
          RawCorner.full,
          own: round,
        );
        var face = disabled
            ? ClaySurfaceDecoration.flat(c, color: fill, radius: radius)
            : ClaySurfaceDecoration.raised(c, color: fill, radius: radius);
        face =
            clayStyledDecoration(
              face,
              theme,
              layered,
              RawCorner.full,
              own: round,
            ).copyWith(
              press: states.contains(WidgetState.pressed) ? 1 : 0,
              lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
              focus: states.contains(WidgetState.focused) ? 1 : 0,
            );
        final words =
            layered.foregroundColor ?? (disabled ? c.textDisabled : c.text);
        final weight = on ? FontWeight.w600 : FontWeight.w500;
        final glyph = layered.iconSize ?? 16;
        final lead = on
            ? SizedBox.square(
                dimension: glyph,
                child: CustomPaint(painter: ClayCheckPainter(words)),
              )
            : icon;
        return clayTapTarget(
          context,
          layered,
          child: ConstrainedBox(
            constraints: box,
            child: AnimatedClaySurface(
              decoration: face,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsetsDirectional.only(
                      start: lead == null
                          ? ClaySpacing.regular
                          : ClaySpacing.medium,
                      end: onDeleted == null
                          ? ClaySpacing.regular
                          : ClaySpacing.tight,
                    ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (lead != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(size: glyph, color: words),
                        child: lead,
                      ),
                      const SizedBox(width: ClaySpacing.small),
                    ],
                    Flexible(
                      child: claySlot(
                        label,
                        theme.textTheme.secondary
                            .copyWith(
                              color: words,
                              fontWeight: weight,
                              fontVariations: clayWeight(weight),
                            )
                            .merge(layered.textStyle),
                        (w, s) => RawCapCenter(
                          capHeightFactor: ClayTheme.of(context)
                              .capHeightFactor,
                          child: Text(
                            w,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: s,
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onDeleted != null)
                      _ChipRemove(
                        label: clayTextOf(label) ?? '',
                        onPressed: disabled ? null : onDeleted,
                        color: words,
                      ),
                  ],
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

class _ChipRemove extends StatelessWidget {
  const _ChipRemove({
    required this.label,
    required this.onPressed,
    required this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: '${words.deleteButtonTooltip} $label',
      builder: (context, states, _) => RawTapTargetPadding(
        child: SizedBox.square(
          dimension: 28,
          child: Center(
            child: CustomPaint(
              size: const Size.square(10),
              painter: _CrossPainter(color),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), p)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), p);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
