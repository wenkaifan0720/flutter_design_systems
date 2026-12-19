/// Appliance's choices, each one mechanical object: [ApplianceCheckbox] (a
/// latching key that stays down with a tick), [ApplianceRadio] (a round
/// preset key, down with its lamp lit), [ApplianceRadioGroup] (preset keys
/// and their words, one choice, one Tab stop), [ApplianceSwitch] (a slide
/// switch),
/// [ApplianceSegmentedButton] (a slide selector: a block sliding in a
/// trough) and [ApplianceStepper] (two keys round a display window).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'material.dart';
import 'navigation.dart' show ApplianceBadge;
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/field_frame.dart';
import 'shared/slot.dart';
import 'shared/spring_value.dart';
import 'shared/window.dart';
import 'theme.dart';

Color _none(Color c) => c.withValues(alpha: 0);

/// A checkbox: a small square key that latches. Checked, it stays down in
/// the panel with a tick printed on it; unchecked, it stands up, blank.
/// [tristate] adds a third, mixed state (a dash), for a box over a group.
///
/// A null [onChanged] disables it. [semanticLabel] names it for a screen
/// reader when no words stand beside it; a row that holds it
/// ([ApplianceListTile]) names it with its own title.
///
/// Reads [style]'s `fill` (the key), `foreground` (the tick) and `edge` in
/// its states, then [ApplianceThemeData.toggleStyle]'s.
///
/// ```dart
/// ApplianceCheckbox(value: gift, onChanged: (value) => setState(() => gift = value!), semanticLabel: 'Gift wrap')
/// ```
class ApplianceCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const ApplianceCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
    this.style,
    this.isError = false,
  }) : assert(tristate || value != null);

  /// Checked, unchecked, or (with [tristate]) null for mixed.
  final bool? value;

  /// Whether the box is in error: it says it is invalid, and the red lamp
  /// by the message says so on the panel, as a text field's does; its rim
  /// keeps its moulding. A field in error round it
  /// ([ApplianceField]) puts it in error too. As Flutter's
  /// `Checkbox.isError`, a flag: the message is the field's.
  final bool isError;

  /// Called with the next value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether null (mixed) is a state of its own.
  final bool tristate;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows`
  /// and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The key's side.
  static const double size = 24;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged!(_next),
      focusNode: focusNode,
      isError: isError || RawInputDecorator.isErrorOf(context),
      // A checkbox, not a button, as Flutter's Checkbox reads.
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) => applianceTapTarget(
        context,
        RawStyleOf([style, theme.toggleStyle], states),
        child: _CheckKey(value: value, states: states, style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// A checkbox's key in its states: a small square key that latches down with
// its tick printed on it (a dash, mixed), its signal light lit under the
// keyboard's focus.
class _CheckKey extends StatelessWidget {
  const _CheckKey({
    required this.value,
    required this.states,
    required this.style,
  });

  final bool? value;
  final Set<WidgetState> states;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.toggleStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final latched = value != false;
    final down = latched || states.contains(WidgetState.pressed);
    final radius = theme.radiusSmallKey;
    var face = down
        ? ApplianceSurfaceDecoration.keyDown(c, radius: radius)
        : ApplianceSurfaceDecoration.key(c, radius: radius);
    if (disabled) face = face.copyWith(lift: face.lift * 0.4);
    face = layered.on(
      face.copyWith(
        foreground: disabled ? c.textDisabled : c.text,
        focus: c.signal.withValues(alpha: applianceControlLight(states)),
      ),
      colors: c,
    );
    return SizedBox.square(
      dimension: layered.squareOf(ApplianceCheckbox.size),
      child: AnimatedApplianceSurface(
        decoration: face,
        child: ApplianceSpringValue(
          value: latched ? 1 : 0,
          spring: applianceSpringOf(theme.motion.lamp),
          spatial: false,
          builder: (context, t, _) => CustomPaint(
            painter: _TickPainter(
              t.clamp(0.0, 1.0),
              face.foreground,
              mixed: value == null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Checkboxes for one question, under one label: its [labelText] over a
/// latching key per one of [options], each beside its words with the whole
/// row one target, and its help or error under them beside the fault lamp,
/// as ApplianceField frames a control. The set's value is one [Set].
/// [selectAllLabel] adds a key over the options, mixed (a dash) while only
/// some are down, the options set in under it. [direction]
/// [Axis.horizontal] lays them along a row, wrapping.
///
/// Each key is its own Tab stop and Space latches it. The label names the
/// group to a screen reader and the error (else the help) is its hint; in
/// error each key says it is invalid and the red lamp by the message shows
/// it, as [ApplianceRadioGroup]'s do. A null [onChanged] disables them.
///
/// ```dart
/// ApplianceCheckboxGroup<String>(labelText: 'Wash options', options: const ['Prewash', 'Extra rinse'], labelOf: (v) => v, value: extras, onChanged: (next) => setState(() => extras = next))
/// ```
class ApplianceCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per one of [options], under one label.
  const ApplianceCheckboxGroup({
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

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its key, which a screen reader says too.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null disables the
  /// group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the select-all key's press.
  final bool Function(T value)? isEnabled;

  /// The question the keys answer, over them.
  final String? labelText;

  /// Help under the keys.
  final String? helperText;

  /// What is wrong, under the keys beside the fault lamp; null while the
  /// answer is fine.
  final String? errorText;

  /// Whether an answer is required: said to a screen reader, and marked.
  final bool required;

  /// The words of a key over the options that checks or clears them all;
  /// null: none.
  final String? selectAllLabel;

  /// Down the panel (the default) or along a row.
  final Axis direction;

  /// The keys' style, over [ApplianceThemeData.toggleStyle], as
  /// [ApplianceCheckbox] reads it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => applianceFieldFrame(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    control: RawCheckboxGroup<T>(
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
              direction: direction,
              style: style,
            ),
        ];
        final list = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: ApplianceSpacing.large, children: rows);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CheckRow(
              label: all,
              value: group.allChecked,
              onChanged: group.onAllChanged,
              direction: Axis.vertical,
              style: style,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ApplianceCheckbox.size + ApplianceSpacing.medium,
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// One row of an ApplianceCheckboxGroup: the key beside its words, the whole
// row one checkbox that takes the tap, the focus and Space.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.direction,
    required this.style,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final Axis direction;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    return RawButton(
      // Mixed goes to checked.
      onPressed: change == null ? null : () => change(value != true),
      isError: RawInputDecorator.isErrorOf(context),
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.toggleStyle], states);
        final off = states.contains(WidgetState.disabled);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              theme.controlHeight,
              layered.tapTargetSize?.height ?? 0,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(vertical: ApplianceSpacing.small),
            child: Row(
              mainAxisSize: direction == Axis.vertical
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              children: [
                _CheckKey(value: value, states: states, style: style),
                const SizedBox(width: ApplianceSpacing.medium),
                Flexible(
                  child: Text(
                    label,
                    style: layered.text(
                      theme.textTheme.body.copyWith(
                        color: off ? c.textDisabled : c.text,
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
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.t, this.color, {required this.mixed});

  final double t;
  final Color color;
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * t)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final h = size.height;
    // Drawn a pixel low: the key sits down when it shows.
    if (mixed) {
      canvas.drawLine(
        Offset(w * 0.3, h * 0.5),
        Offset(w * 0.7, h * 0.5),
        paint,
      );
      return;
    }
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.27, h * 0.5)
        ..lineTo(w * 0.44, h * 0.66)
        ..lineTo(w * 0.74, h * 0.34),
      paint,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.t != t || old.color != color || old.mixed != mixed;
}

/// A radio button.
///
/// A round preset key, one of a [RadioGroup]: down with its lamp lit while
/// it is the group's choice. As Flutter's `Radio` does, it reads the group
/// above it for the choice and makes its own there when pressed; the group
/// takes one Tab stop and the arrows move along it. Outside a group, or with
/// [enabled] false, it takes no presses.
///
/// ```dart
/// RadioGroup<String>(groupValue: delivery, onChanged: (value) => setState(() => delivery = value!), child: const ApplianceRadio<String>(value: 'standard', semanticLabel: 'Standard delivery'))
/// ```
class ApplianceRadio<T> extends StatefulWidget {
  /// The radio for [value] in the [RadioGroup] above it.
  const ApplianceRadio({
    super.key,
    required this.value,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// This radio's value.
  final T value;

  /// Whether it takes presses, in a group that takes them.
  final bool enabled;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus as it mounts.
  final bool autofocus;

  /// Its style, over [ApplianceThemeData.toggleStyle]. A radio key is round
  /// unless a style gives it an outline of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows`
  /// and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The key's diameter.
  static const double size = 24;

  @override
  State<ApplianceRadio<T>> createState() => _ApplianceRadioState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ApplianceRadioState<T> extends State<ApplianceRadio<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'ApplianceRadio'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _focus,
        autofocus: widget.autofocus,
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio) {
          final states = {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            // In a field in error, as each radio of a group in error is.
            if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
          };
          final layered = RawStyleOf([
            widget.style,
            ApplianceTheme.of(context).toggleStyle,
          ], states);
          return Semantics(
            label: widget.semanticLabel,
            validationResult: states.contains(WidgetState.error)
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // All of its target takes a press: RawRadio's detector finds
              // only what the key paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: applianceTapTarget(
                  context,
                  layered,
                  child: _PresetKey(
                    chosen: states.contains(WidgetState.selected),
                    style: widget.style,
                    states: states,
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

// A radio's round preset key in [states], down with its lamp lit when
// [chosen]: [ApplianceRadio]'s, and each of [ApplianceRadioGroup]'s rows'.
class _PresetKey extends StatelessWidget {
  const _PresetKey({
    required this.chosen,
    required this.style,
    required this.states,
  });

  final bool chosen;
  final ApplianceStyle? style;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.toggleStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final down = chosen || states.contains(WidgetState.pressed);
    var face = down
        ? ApplianceSurfaceDecoration.keyDown(c, circle: true)
        : ApplianceSurfaceDecoration.key(c, circle: true);
    if (disabled) face = face.copyWith(lift: face.lift * 0.4);
    // Round unless an app gives the key an outline of its own.
    face = layered.on(
      face.copyWith(
        // The lens is moulded into the circular key; the rim and its
        // depth change together while the lens stays on its axis.
        travel: 0,
        focus: applianceLitFocus(c, states, lit: chosen && !disabled),
      ),
      colors: c,
    );
    final side = layered.squareOf(ApplianceRadio.size);
    return SizedBox.square(
      dimension: side,
      child: AnimatedApplianceSurface(
        decoration: face,
        child: Center(
          child: ApplianceControlLamp(
            lit: chosen,
            states: states,
            // A pill or a bar keeps within the key's lens.
            size: applianceLampFit(
              theme.lamp.form,
              9 * side / ApplianceRadio.size,
              side - 2 * ApplianceSpacing.tight,
            ),
            color: disabled ? c.textDisabled : null,
          ),
        ),
      ),
    );
  }
}

/// A group of radio buttons with their labels: one choice of [options].
///
/// Preset keys and their words, one choice of [options]: each row a round
/// key, down with its lamp lit when chosen, beside its text, the whole row
/// one target. Tab reaches the group once, at its choice; the arrows choose
/// the next or the previous (mirrored right to left in a row) and wrap,
/// Home and End its ends, Space chooses, as Flutter's RadioGroup does; a
/// screen reader hears a radio group of radios. A null [onChanged]
/// disables it.
///
/// Built on Flutter's RadioGroup, each row a RawRadio, with ui_core's
/// RawRadioGroupTraversal inside the group. Reads [style] as
/// [ApplianceRadio] does.
///
/// ```dart
/// ApplianceRadioGroup<String>(options: const ['standard', 'next'], value: delivery, labelOf: (d) => d == 'standard' ? 'Standard delivery' : 'Next day', onChanged: (d) => setState(() => delivery = d))
/// ```
class ApplianceRadioGroup<T> extends StatelessWidget {
  /// A group of [options], [value] chosen.
  const ApplianceRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.secondaryOf,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.focusNode,
    this.style,
    this.errorText,
  });

  /// What is wrong with the choice, under the group beside a red lamp, as a
  /// text field shows it; each radio says it is invalid. Null, the group is not in error.
  final String? errorText;

  /// The choices, in order.
  final List<T> options;

  /// The one chosen; none when null.
  final T? value;

  /// The text beside a choice's key, which a screen reader says too.
  final String Function(T value) labelOf;

  /// What a choice's words are drawn as, in its `states` (an app's own
  /// widget: words in two weights, a price beside them); null: [labelOf]'s
  /// words in Appliance's body print. A screen reader still hears
  /// [labelOf]'s.
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  itemBuilder;

  /// Called with the choice the reader makes; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be made; null: all can.
  final bool Function(T value)? isEnabled;

  /// What shows after an option's words, as `RadioListTile.secondary` does
  /// (a palette's swatches); null, or null for an option, shows nothing. A
  /// screen reader hears the text alone.
  final Widget? Function(T value)? secondaryOf;

  /// The focus of the chosen option, or of the first enabled one while none
  /// is chosen, for a caller that moves focus to the group: a
  /// `RawFormField` round it, which a failed submit focuses; null keeps the
  /// options' own.
  final FocusNode? focusNode;

  /// Which way the rows run, and which arrows move along them: a column
  /// by default.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// The keys' style, over [ApplianceThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => applianceFieldFrame(
    errorText: errorText,
    enabled: onChanged != null,
    control: _ApplianceRadioGroupBody<T>(group: this),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(T value)>.has(
          'secondaryOf',
          secondaryOf,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

// ApplianceRadioGroup's radios, with a focus node of its own for each option so
// that Home and End can choose and focus the first or the last choice that
// can be made. Flutter's RadioGroup moves only with the arrows.
class _ApplianceRadioGroupBody<T> extends StatefulWidget {
  const _ApplianceRadioGroupBody({required this.group});

  final ApplianceRadioGroup<T> group;

  @override
  State<_ApplianceRadioGroupBody<T>> createState() =>
      _ApplianceRadioGroupBodyState<T>();
}

class _ApplianceRadioGroupBodyState<T>
    extends State<_ApplianceRadioGroupBody<T>> {
  final _nodes = <T, FocusNode>{};

  FocusNode _nodeFor(T option) => _nodes.putIfAbsent(
    option,
    () => FocusNode(debugLabel: 'ApplianceRadioGroup $option'),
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
    final open = [
      for (final option in options)
        if (group.isEnabled?.call(option) ?? true) option,
    ];
    final focused = open.contains(value) ? value : open.firstOrNull;
    final rows = [
      for (final option in options)
        _ApplianceRadioRow<T>(
          key: ObjectKey(option),
          value: option,
          label: labelOf(option),
          builder: group.itemBuilder,
          secondary: group.secondaryOf?.call(option),
          focusNode: option == focused && group.focusNode != null
              ? group.focusNode!
              : _nodeFor(option),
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
        : Wrap(spacing: ApplianceSpacing.large, children: rows);
    final label = group.semanticLabel;
    return CallbackShortcuts(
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
  }
}

// One row of an ApplianceRadioGroup: a RawRadio on the group, which says it
// is checked and one of a group and takes the tap, the focus and the keys;
// the row draws the key and the words, named by the words.
class _ApplianceRadioRow<T> extends StatelessWidget {
  const _ApplianceRadioRow({
    super.key,
    required this.value,
    required this.label,
    required this.focusNode,
    required this.enabled,
    required this.direction,
    required this.style,
    this.builder,
    this.secondary,
  });

  final T value;
  final String label;
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  builder;
  final Widget? secondary;
  final FocusNode focusNode;
  final bool enabled;
  final Axis direction;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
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
            // In a field in error, as each radio of a group in error is.
            if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
          };
          final off = states.contains(WidgetState.disabled);
          final layered = RawStyleOf([style, theme.toggleStyle], states);
          final words = layered.text(
            theme.textTheme.body.copyWith(color: off ? c.textDisabled : c.text),
          );
          return Semantics(
            label: label,
            validationResult: states.contains(WidgetState.error)
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: ExcludeSemantics(
              // All of its box takes a press, its gaps too:
              // RawRadio's detector finds only what the face
              // paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                // The row is the radio's target: a style's tapTargetSize
                // raises it.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      theme.controlHeight,
                      layered.tapTargetSize?.height ?? 0,
                    ),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          vertical: ApplianceSpacing.small,
                        ),
                    child: Row(
                      mainAxisSize: direction == Axis.vertical
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      children: [
                        _PresetKey(
                          chosen: states.contains(WidgetState.selected),
                          style: style,
                          states: states,
                        ),
                        const SizedBox(width: ApplianceSpacing.medium),
                        Flexible(
                          child: switch (builder) {
                            final build? => DefaultTextStyle.merge(
                              style: words,
                              child: build(context, value, states),
                            ),
                            null => Text(label, style: words),
                          },
                        ),
                        // Right after the words, not at the row's far end.
                        if (secondary case final secondary?) ...[
                          const SizedBox(width: ApplianceSpacing.small),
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

/// A switch: an illuminated slide switch. A key-like cap rides in a sunken
/// slot; on, it snaps to the slot's end side, the slot lights in the signal
/// and the lamp in the cap lights, and the slot's start side shows its on
/// mark (a bar); off, it rests at the start side over the on mark, the slot
/// is unlit plastic and shows the off mark (a ring). So on and off read at
/// a glance from the highlighted slot, and without colour from the cap's place and
/// the mark beside it; a screen reader hears on or off.
///
/// A null [onChanged] disables it. Reads [style]'s `fill` (the slot) and
/// `edge` in its states, then [ApplianceThemeData.toggleStyle]'s.
///
/// ```dart
/// ApplianceSwitch(value: notify, onChanged: (value) => setState(() => notify = value), semanticLabel: 'Order updates')
/// ```
class ApplianceSwitch extends StatelessWidget {
  /// A switch at [value].
  const ApplianceSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// On or off.
  final bool value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.toggleStyle]. A style's corners
  /// shape the slot, the cap concentric in it; its sizes size the slot, the
  /// cap half its length.
  ///
  /// `padding` doesn't apply: the cap rides the slot's whole length.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows`
  /// and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The slot's size.
  static const Size size = Size(56, 30);

  /// The cap's size.
  static const Size capSize = Size(28, 24);

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // Its slot's size wherever it stands: at the start of a line that
    // stretches its children (a field), not drawn across it.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawButton(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        focusNode: focusNode,
        role: RawButtonRole.toggleSwitch,
        checked: value,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        builder: (context, states, _) {
          final layered = RawStyleOf([style, theme.toggleStyle], states);
          final disabled = states.contains(WidgetState.disabled);
          final held = states.contains(WidgetState.pressed);
          // On, the slot is lit in the signal (dimmed while disabled).
          final lit = value
              ? Color.lerp(c.trough, c.signal, disabled ? 0.35 : 1)!
              : c.trough;
          final slot = layered.on(
            ApplianceSurfaceDecoration(
              top: lit,
              bottom: value ? Color.lerp(lit, c.signalBottom, 0.5)! : lit,
              lift: -1,
              radius: BorderRadius.circular(theme.radiusSmallKey),
              foreground: disabled
                  ? c.textDisabled
                  : value
                  ? c.onSignal
                  : c.text,
            ),
            colors: c,
          );
          // The slot as an app sizes it, its cap half its length and as
          // much shorter than it as Appliance's.
          final box = layered.sizeOf(size);
          final cap = Size(
            box.width / 2,
            (box.height - (size.height - capSize.height)).clamp(
              0.0,
              double.infinity,
            ),
          );
          // The cap concentric with the slot an app gives corners of its
          // own: the slot's less the room between them.
          final capRadius = theme.radiusSmallKey - ApplianceMetrics.capInset;
          final outer = applianceOuterCorners(
            theme,
            layered,
            theme.radiusSmallKey,
            Directionality.of(context),
          );
          return applianceTapTarget(
            context,
            layered,
            child: SizedBox.fromSize(
              size: box,
              child: AnimatedApplianceSurface(
                decoration: slot,
                child: ApplianceSpringValue(
                  value: value ? 1 : 0,
                  spring: applianceSpringOf(
                    ApplianceTheme.of(context).motion.snap,
                  ),
                  builder: (context, t, _) => CustomPaint(
                    painter: _SwitchPainter(
                      marks: slot.foreground,
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                    child: Align(
                      alignment: Alignment.lerp(
                        AlignmentDirectional.centerStart.resolve(
                          Directionality.of(context),
                        ),
                        AlignmentDirectional.centerEnd.resolve(
                          Directionality.of(context),
                        ),
                        t,
                      )!,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ApplianceMetrics.capInset,
                        ),
                        child: SizedBox.fromSize(
                          size: cap,
                          child: ApplianceSurface(
                            // Concentric with the slot: its corner less the
                            // room between them.
                            decoration:
                                ApplianceSurfaceDecoration.key(
                                  c,
                                  radius: capRadius,
                                ).copyWith(
                                  borderRadius: outer == null
                                      ? null
                                      : applianceNestedCorners(
                                          outer,
                                          inset: ApplianceMetrics.capInset,
                                        ),
                                  lift: disabled ? 0.4 : (held ? 0.6 : 1),
                                  // Focus lights the cap's bezel, on or off:
                                  // the lamp means on, and a half-lit lamp
                                  // would read as half on.
                                  focus: applianceLitFocus(
                                    c,
                                    states,
                                    lit: !disabled,
                                  ),
                                ),
                            // A gripped cap: two moulded ribs round its lamp.
                            child: CustomPaint(
                              painter: _GripPainter(
                                shade: c.shade,
                                light: c.highlight,
                              ),
                              child: Center(
                                // Out of use, an on switch's lamp stays lit in
                                // the disabled print, as a radio's does.
                                child: ApplianceControlLamp(
                                  lit: value,
                                  states: states.difference(const {
                                    WidgetState.focused,
                                  }),
                                  // A pill or a bar keeps between the ribs.
                                  size: applianceLampFit(
                                    ApplianceTheme.of(context).lamp.form,
                                    ApplianceTheme.of(context).lamp.size - 1,
                                    _GripPainter.lampRoom,
                                  ),
                                  color: disabled ? c.textDisabled : null,
                                ),
                              ),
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

// The slot's moulded marks: a bar for on at the start side, a ring for off
// at the end side; the cap covers the one it rests on.
// Two short moulded ribs either side of a cap's middle: a shaded line with a
// lit one beside it, as light from the top falls on a ridge.
class _GripPainter extends CustomPainter {
  _GripPainter({required this.shade, required this.light});

  final Color shade;
  final Color light;

  // How far each rib stands from the cap's centre.
  static const double _apart = 8;

  /// The space a lamp has between the ribs, a little short of each.
  static const double lampRoom = 2 * (_apart - 2.5);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const reach = 5.0;
    const apart = _apart;
    for (final x in [c.dx - apart, c.dx + apart]) {
      canvas
        ..drawLine(
          Offset(x, c.dy - reach),
          Offset(x, c.dy + reach),
          Paint()
            ..strokeWidth = 1
            ..color = shade.withValues(alpha: 0.28),
        )
        ..drawLine(
          Offset(x + 1, c.dy - reach),
          Offset(x + 1, c.dy + reach),
          Paint()
            ..strokeWidth = 1
            ..color = light.withValues(alpha: 0.7),
        );
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) =>
      old.shade != shade || old.light != light;
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter({required this.marks, required this.rtl});

  final Color marks;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // Each mark stands midway in the room the cap leaves bare when it rests
    // at the other end (from the cap's edge to the slot's far wall, as the
    // eye reads it), so the exposed I or O stands clear of the cap; the cap
    // still covers the mark it rests on.
    final bare =
        (ApplianceMetrics.capInset +
            ApplianceSwitch.capSize.width +
            size.width) /
        2;
    final (onX, offX) = rtl
        ? (bare, size.width - bare)
        : (size.width - bare, bare);
    final cy = size.height / 2;
    final paint = Paint()
      ..color = marks
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    // Moulded large enough that the exposed mark, I or O, says on or off
    // without the lamp.
    canvas
      ..drawLine(Offset(onX, cy - 6.5), Offset(onX, cy + 6.5), paint)
      ..drawCircle(Offset(offX, cy), 5.5, paint);
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.marks != marks || old.rtl != rtl;
}

/// One position of an [ApplianceSegmentedButton] or an [ApplianceTabBar].
@immutable
class ApplianceSegment<T> {
  /// The position for [value], reading [label].
  const ApplianceSegment({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
    this.semanticLabel,
  });

  /// What choosing it sets.
  final T value;

  /// What it says: a [Text] in Appliance's lettering (its text said to a
  /// screen reader and measured for the positions' width), or any widget as
  /// given.
  final Widget label;

  /// A glyph before the text.
  final Widget? icon;

  /// A short figure after the words, beside them: an [ApplianceBadge]
  /// counting what is new there, say. An [ApplianceBadge] of a [Text] is
  /// measured with the words for the positions' width; any other widget is
  /// given a 24 px square's room.
  final Widget? badge;

  /// What a screen reader says for it when its text does not name it alone,
  /// or when [label] is not a [Text]; null says [label]'s words. A [badge]'s
  /// figure is not heard: say what it counts here.
  final String? semanticLabel;
}

// The room a segment's [ApplianceSegment.badge] takes beside its words, the
// gap before it included: an [ApplianceBadge]'s figure measured in the
// window's print, else a 24 px square.
double _badgeRoom(
  ApplianceThemeData theme,
  Widget? badge,
  TextScaler scale,
  TextDirection direction,
) {
  if (badge == null) return 0;
  final words = badge is ApplianceBadge ? applianceTextOf(badge.text) : null;
  if (words == null) return 24 + ApplianceSpacing.small;
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: theme.textTheme.figure.copyWith(fontSize: 12, height: 16 / 12),
    ),
    textDirection: direction,
    textScaler: scale,
    maxLines: 1,
  )..layout();
  final room =
      painter.width + 2 * ApplianceMetrics.windowInset + ApplianceSpacing.small;
  painter.dispose();
  return room;
}

// A segment's lamp, a little smaller than a key's.
double _segmentLamp(ApplianceThemeData theme) => theme.lamp.size - 2;

/// A segmented button.
///
/// Two to five short choices as the positions of a slide selector: a
/// sunken trough, its positions printed along it, each with a lamp before
/// its glyph and words, and a raised block that slides to the chosen one and snaps
/// into its detent. Every position is the same width, and a label never
/// moves; the chosen one's lamp is highlighted and its text reads in the print's
/// full weight, the rest muted. Below 600 px it spans its column;
/// wider, each position takes the widest label's width. In a narrow space,
/// each icon moves above its label, its lamp beside it. Longer labels can
/// wrap onto another line.
///
/// A null [onChanged] disables it. A screen reader hears a group of radios,
/// the chosen position checked. Tab reaches the selector once, at its
/// choice; the arrows choose the next or the previous position and wrap, as
/// Flutter's RadioGroup does, and Home and End choose the ends.
///
/// Reads [style]'s `fill` (the trough) and `edge`, `foreground`,
/// `textStyle` and `iconSize` (the positions' words) and `minimumSize` (its
/// height) in its states, then [ApplianceThemeData.selectorStyle]'s.
///
/// ```dart
/// ApplianceSegmentedButton<String>(segments: const [ApplianceSegment(value: 'grid', label: Text('Grid')), ApplianceSegment(value: 'list', label: Text('List'))], value: view, onChanged: (value) => setState(() => view = value))
/// ```
class ApplianceSegmentedButton<T> extends StatelessWidget {
  /// A selector over [segments].
  const ApplianceSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  }) : _tabs = false,
       assert(segments.length >= 2);

  const ApplianceSegmentedButton._tabs({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  }) : _tabs = true;

  /// The positions, in order.
  final List<ApplianceSegment<T>> segments;

  /// The chosen value.
  final T value;

  /// Called with the value chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it spans its column; null: below 600 px wide it does.
  final bool? expand;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.selectorStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  final bool _tabs;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.selectorStyle];
    final off = onChanged == null;
    final frame = RawStyleOf(layers, {if (off) WidgetState.disabled});
    final words = frame.text(
      theme.textTheme.label.copyWith(fontSize: 15, height: 20 / 15),
    );
    final scale = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final legendStyle = words.copyWith(fontWeight: FontWeight.w600);
    final iconSize = frame.iconSize ?? 18.0;
    final iconGap = iconSize + ApplianceSpacing.small;
    var widest = 0.0;
    // Each legend's lamp stands before its glyph and words, as a chip's
    // does, as long as its form makes it.
    final lampRoom =
        applianceLampBox(theme.lamp.form, _segmentLamp(theme)).width +
        ApplianceSpacing.tight;
    var lineHeight = 0.0;
    for (final segment in segments) {
      final painter = TextPainter(
        text: TextSpan(
          text: applianceTextOf(segment.label) ?? '',
          style: legendStyle,
        ),
        textDirection: direction,
        textScaler: scale,
        maxLines: 1,
      )..layout();
      widest = math.max(
        widest,
        painter.width +
            lampRoom +
            (segment.icon == null ? 0 : iconGap) +
            _badgeRoom(theme, segment.badge, scale, direction),
      );
      lineHeight = math.max(lineHeight, painter.height);
      painter.dispose();
    }
    const inset = ApplianceMetrics.troughInset;
    // A style's padding is each position's room round its legend.
    final pad = frame.padding(direction);
    final cell = widest + (pad?.horizontal ?? 2 * ApplianceSpacing.regular);
    final hugged = segments.length * cell + 2 * inset;
    final ownHeight = frame.minimumSize?.height ?? theme.controlHeight;
    final minimumHeight = _tabs
        ? ownHeight
        : applianceGrownHeight(context, ownHeight);
    final index = math.max(0, segments.indexWhere((s) => s.value == value));
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            (expand ?? MediaQuery.sizeOf(context).width < 600) ||
            hugged > constraints.maxWidth;
        // A style's fixedSize and maximumSize hold the whole selector.
        final width = frame
            .sizeOf(
              Size(
                wide && constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : hugged,
                minimumHeight,
              ),
            )
            .width;
        final each = math.max(0.0, width - 2 * inset) / segments.length;
        final room = math.max(
          0.0,
          each - (pad?.horizontal ?? 2 * ApplianceSpacing.small),
        );
        final stacked = widest > room;
        var height = math.max(
          minimumHeight,
          lineHeight + 2 * inset + (pad?.vertical ?? 4),
        );
        if (stacked) {
          for (final segment in segments) {
            final painter =
                TextPainter(
                  text: TextSpan(
                    text: applianceTextOf(segment.label) ?? '',
                    style: legendStyle,
                  ),
                  textDirection: direction,
                  textScaler: scale,
                )..layout(
                  maxWidth: math.max(
                    0.0,
                    each -
                        2 * ApplianceSpacing.hair -
                        _badgeRoom(theme, segment.badge, scale, direction),
                  ),
                );
            // Stacked, the lamp stands beside the glyph, or over the words.
            final extra =
                math.max(
                  _segmentLamp(theme),
                  segment.icon == null ? 0.0 : iconSize,
                ) +
                ApplianceSpacing.tight;
            height = math.max(height, painter.height + extra + 2 * inset + 4);
            painter.dispose();
          }
        }
        height = frame.sizeOf(Size(width, height)).height;
        // A style's corners shape the trough's outer corners; the block
        // stands concentric with them wherever it is.
        final outer = applianceOuterCorners(
          theme,
          frame,
          theme.radiusTrough,
          direction,
        );
        final trough = _troughFace(
          c,
          frame,
          ApplianceSurfaceDecoration(
            top: c.trough,
            bottom: c.trough,
            lift: -1,
            radius: BorderRadius.circular(theme.radiusTrough),
            foreground: c.text,
          ),
        ).copyWith(borderRadius: outer);
        final blockRadius = theme.radiusTrough - inset;
        Widget block(double at) => ApplianceSurface(
          decoration: ApplianceSurfaceDecoration.key(c, radius: blockRadius)
              .copyWith(
                lift: off ? 0.4 : 1,
                borderRadius: outer == null
                    ? null
                    : applianceNestedCorners(
                        outer,
                        inset: inset,
                        most: math.min(each, height - 2 * inset) / 2,
                      ),
              ),
        );
        final control = Semantics(
          // Tabs are named by ui_core's tab bar.
          label: _tabs ? null : semanticLabel,
          container: true,
          explicitChildNodes: true,
          child: SizedBox(
            width: width,
            height: height,
            child: ApplianceSurface(
              decoration: trough,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: inset),
                child: _tabs
                    ? _TabStrip<T>(
                        segments: segments,
                        index: index,
                        onChanged: onChanged,
                        semanticLabel: semanticLabel,
                        each: each,
                        block: (at) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: inset),
                          child: block(at),
                        ),
                        legend: (context, s, states) => _legend(
                          context,
                          theme,
                          s,
                          states.contains(WidgetState.selected),
                          states,
                          words,
                          layers,
                          stacked,
                        ),
                      )
                    : Stack(
                        children: [
                          // The block, sliding to the chosen position.
                          ApplianceSpringValue(
                            value: index.toDouble(),
                            spring: applianceSpringOf(
                              ApplianceTheme.of(context).motion.snap,
                            ),
                            builder: (context, at, _) => PositionedDirectional(
                              start: at * each,
                              top: inset,
                              bottom: inset,
                              width: each,
                              child: block(at),
                            ),
                          ),
                          _SegmentRadios(
                            count: segments.length,
                            index: index,
                            each: each,
                            onChanged: onChanged == null
                                ? null
                                : (i) => onChanged!(segments[i].value),
                            position: (context, i, node, enabled) => _position(
                              context,
                              theme,
                              i,
                              segments[i],
                              i == index,
                              words,
                              layers,
                              node,
                              enabled,
                              stacked,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
        return wide
            ? control
            : Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: control,
              );
      },
    );
  }

  // The trough in the frame's colours, rim and depth; its corners are the
  // frame's outer ones (applianceOuterCorners).
  static ApplianceSurfaceDecoration _troughFace(
    ApplianceColors colors,
    RawStyleOf frame,
    ApplianceSurfaceDecoration decoration,
  ) => frame.on(decoration, corners: false, colors: colors);

  // A position: a radio of the selector's group, checked when chosen, not a
  // button. The group's arrows choose the next position and wrap; Home and
  // End choose the ends.
  Widget _position(
    BuildContext context,
    ApplianceThemeData theme,
    int i,
    ApplianceSegment<T> s,
    bool chosen,
    TextStyle words,
    List<ApplianceStyle?> layers,
    FocusNode node,
    bool enabled,
    bool stacked,
  ) {
    final label = s.semanticLabel ?? applianceTextOf(s.label);
    return MergeSemantics(
      child: RawRadio<int>(
        value: i,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: node,
        autofocus: false,
        groupRegistry: RadioGroup.maybeOf<int>(context),
        enabled: enabled,
        builder: (context, radio) => Semantics(
          label: label,
          child: ExcludeSemantics(
            // All of its box takes a press, its gaps too:
            // RawRadio's detector finds only what the face
            // paints.
            child: Listener(
              behavior: HitTestBehavior.opaque,
              child: _legend(
                context,
                theme,
                s,
                chosen,
                {
                  ...radio.states,
                  if (radio.downPosition != null) WidgetState.pressed,
                },
                words,
                layers,
                stacked,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // A position's legend (and its glyph) in [states], on the trough.
  Widget _legend(
    BuildContext context,
    ApplianceThemeData theme,
    ApplianceSegment<T> s,
    bool chosen,
    Set<WidgetState> states,
    TextStyle words,
    List<ApplianceStyle?> layers,
    bool stacked,
  ) {
    final c = theme.colors;
    final layered = RawStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final ink =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : chosen
            ? c.text
            : c.textMuted);
    final radius = theme.radiusTrough - ApplianceMetrics.troughInset;
    // The lamp before the glyph and words says which position is chosen, as
    // a chip's does. Stacked in a narrow space, it stands beside the glyph,
    // or over the words, so the words keep the whole width. Out of use, the
    // chosen segment's lamp stays lit in the disabled print, as a radio's
    // does.
    final lamp = ApplianceControlLamp(
      lit: chosen,
      states: states,
      size: _segmentLamp(theme),
      color: disabled ? c.textDisabled : null,
    );
    final legend = applianceSlot(
      s.label,
      words.copyWith(color: ink, fontWeight: FontWeight.w600),
      (words, style) => RawCapCenter(
        capHeightFactor: theme.capHeightFactor,
        child: Text(words, textAlign: TextAlign.center, style: style),
      ),
    );
    final icon = s.icon == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(size: layered.iconSize ?? 18),
            child: s.icon!,
          );
    // A badge stands beside the words, wherever they go.
    final badged = s.badge == null
        ? legend
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: legend),
              const SizedBox(width: ApplianceSpacing.small),
              s.badge!,
            ],
          );
    // Stacked over the words, the lamp stands a small gap above their
    // capitals, not above the room their line leaves over them, and the
    // lamp and words are centred as one.
    final size = MediaQuery.textScalerOf(context).scale(words.fontSize ?? 15);
    final rise = math.max(
      0.0,
      (size * (words.height ?? 1.2) - size * theme.capHeightFactor) / 2,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: ApplianceMetrics.troughInset,
      ),
      child: ApplianceSurface(
        decoration: ApplianceSurfaceDecoration(
          top: _none(c.surface),
          bottom: _none(c.surface),
          radius: BorderRadius.circular(radius),
          foreground: ink,
          travel: states.contains(WidgetState.pressed) ? 0.6 : 0,
          // The position the keys are on lights its bezel, chosen or not:
          // an unchosen one's lamp alone is too small a light to find.
          focus: applianceLitFocus(c, states, lit: !disabled),
        ),
        child: Padding(
          padding: stacked
              ? const EdgeInsets.symmetric(horizontal: ApplianceSpacing.hair)
              : layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.small,
                    ),
          child: stacked
              ? icon != null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              lamp,
                              const SizedBox(width: ApplianceSpacing.small),
                              icon,
                            ],
                          ),
                          const SizedBox(height: ApplianceSpacing.tight),
                          badged,
                        ],
                      )
                    : Transform.translate(
                        offset: Offset(0, rise),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            lamp,
                            const SizedBox(height: ApplianceSpacing.tight),
                            Transform.translate(
                              offset: Offset(0, -rise),
                              child: badged,
                            ),
                          ],
                        ),
                      )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    lamp,
                    const SizedBox(width: ApplianceSpacing.tight),
                    if (icon != null) ...[
                      icon,
                      const SizedBox(width: ApplianceSpacing.small),
                    ],
                    Flexible(child: badged),
                  ],
                ),
        ),
      ),
    );
  }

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

/// Tabs over a page's views, as a slide selector: the same object as
/// [ApplianceSegmentedButton], on ui_core's [RawTabBar]. It is one tab
/// stop; the arrows move along it, choosing as they go (mirrored right to
/// left), Home and End to the ends; a screen reader hears a tab bar of
/// tabs, each with its place ("Tab 1 of 3"). The block slides on
/// [ApplianceMotion.snap].
///
/// ```dart
/// ApplianceTabBar<String>(tabs: const [ApplianceSegment(value: 'open', label: Text('Open')), ApplianceSegment(value: 'past', label: Text('Past'))], value: tab, onChanged: (value) => setState(() => tab = value))
/// ```
class ApplianceTabBar<T> extends StatelessWidget {
  /// Tabs over [tabs].
  const ApplianceTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.expand,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, in order.
  final List<ApplianceSegment<T>> tabs;

  /// The current tab.
  final T value;

  /// Called with the tab chosen.
  final ValueChanged<T>? onChanged;

  /// Whether it spans its column; null: below 600 px wide it does.
  final bool? expand;

  /// What a screen reader calls the tabs.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.tabBarStyle], then
  /// [ApplianceThemeData.selectorStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = ApplianceTheme.of(context).tabBarStyle;
    return ApplianceSegmentedButton<T>._tabs(
      segments: tabs,
      value: value,
      onChanged: onChanged,
      expand: expand,
      semanticLabel: semanticLabel,
      style: style?.merge(own) ?? own,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('tabs', tabs.length));
  }
}

// ApplianceTabBar's positions on ui_core's RawTabBar, its controller
// following [index] and telling [onChanged] of a tab chosen.
class _TabStrip<T> extends StatefulWidget {
  const _TabStrip({
    required this.segments,
    required this.index,
    required this.onChanged,
    required this.semanticLabel,
    required this.each,
    required this.block,
    required this.legend,
  });

  final List<ApplianceSegment<T>> segments;
  final int index;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;

  // Each tab's width, to read where the block stands.
  final double each;

  // The block standing at a place, 0 the first tab.
  final Widget Function(double at) block;
  final Widget Function(
    BuildContext context,
    ApplianceSegment<T> segment,
    Set<WidgetState> states,
  )
  legend;

  @override
  State<_TabStrip<T>> createState() => _TabStripState<T>();
}

class _TabStripState<T> extends State<_TabStrip<T>>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.snap)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.snap)
          .stiffness,
    ),
    length: widget.segments.length,
    initialIndex: widget.index,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    final i = _controller.index;
    if (i != widget.index) widget.onChanged?.call(widget.segments[i].value);
  }

  @override
  void didUpdateWidget(_TabStrip<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.segments.length != _controller.length) {
      final old = _controller..removeListener(_chosen);
      _controller = _make();
      // The bar lets go of it as it rebuilds.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    } else if (widget.index != _controller.index) {
      _controller.animateTo(widget.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawTabBar(
    controller: _controller,
    semanticLabel: widget.semanticLabel,
    tabs: [
      for (final s in widget.segments)
        RawTab(
          label: s.semanticLabel ?? applianceTextOf(s.label) ?? '',
          enabled: widget.onChanged != null,
        ),
    ],
    indicatorBuilder: (context, details) {
      final r = details.tabRect;
      final ltr = Directionality.of(context) == TextDirection.ltr;
      final across = widget.segments.length * widget.each;
      final at = widget.each <= 0
          ? 0.0
          : (ltr ? r.left : across - r.right) / widget.each;
      return widget.block(at);
    },
    tabBuilder: (context, tab, details) =>
        widget.legend(context, widget.segments[details.index], details.states),
  );
}

// The positions of an ApplianceSegmentedButton, in a row of [each]-wide
// cells: one group's radios (Flutter's RadioGroup, with ui_core's keyboard
// fix inside it), each with a focus node of its own so that Home and End can
// choose and focus an end.
class _SegmentRadios extends StatefulWidget {
  const _SegmentRadios({
    required this.count,
    required this.index,
    required this.each,
    required this.onChanged,
    required this.position,
  });

  final int count;
  final int index;
  final double each;
  final ValueChanged<int>? onChanged;
  final Widget Function(
    BuildContext context,
    int i,
    FocusNode node,
    bool enabled,
  )
  position;

  @override
  State<_SegmentRadios> createState() => _SegmentRadiosState();
}

class _SegmentRadiosState extends State<_SegmentRadios> {
  final _nodes = <FocusNode>[];

  void _fit() {
    while (_nodes.length < widget.count) {
      _nodes.add(FocusNode(debugLabel: 'ApplianceSegment ${_nodes.length}'));
    }
    if (_nodes.length > widget.count) {
      final gone = _nodes.sublist(widget.count);
      _nodes.removeRange(widget.count, _nodes.length);
      // The radios that held them unmount in this frame; let them go first.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final node in gone) {
          node.dispose();
        }
      });
    }
  }

  void _toEnd({required bool last}) {
    final change = widget.onChanged;
    if (change == null) return;
    final next = last ? widget.count - 1 : 0;
    if (next != widget.index) change(next);
    _nodes[next].requestFocus();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _fit();
    final change = widget.onChanged;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.home): () =>
            _toEnd(last: false),
        const SingleActivator(LogicalKeyboardKey.end): () => _toEnd(last: true),
      },
      child: RadioGroup<int>(
        groupValue: widget.index,
        onChanged: (i) {
          if (i != null && i != widget.index) change?.call(i);
        },
        child: RawRadioGroupTraversal<int>(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.count; i++)
                SizedBox(
                  width: widget.each,
                  child: Builder(
                    builder: (context) =>
                        widget.position(context, i, _nodes[i], change != null),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A whole number stepped down and up by [step]: two keys round a sunken
/// display window as tall as they are and wide enough for the longest number
/// it can show, at any text size. A step that would pass a bound stops at it,
/// and a key at its bound stands disabled. A null [onChanged] disables it.
///
/// Reads [style]'s `fill` (the window), `foreground` (the keys' glyphs),
/// `textStyle` (the figure) and `minimumSize` (its height) in its states,
/// then [ApplianceThemeData.stepperStyle]'s.
///
/// ```dart
/// ApplianceStepper(value: quantity, min: 1, max: 9, onChanged: (value) => setState(() => quantity = value), semanticLabel: 'Quantity')
/// ```
///
/// ```dart
/// ApplianceStepper(value: minutes, min: 5, max: 480, step: 15, onChanged: (value) => setState(() => minutes = value), semanticLabel: 'Estimate in minutes')
/// ```
class ApplianceStepper extends StatelessWidget {
  /// A stepper between [min] and [max].
  const ApplianceStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.semanticLabel,
    this.decreaseLabel,
    this.increaseLabel,
    this.valueText,
    this.style,
    this.errorText,
  }) : assert(min <= value && value <= max),
       assert(step > 0);

  /// The number.
  final int value;

  /// Called with the next number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The least.
  final int min;

  /// The most.
  final int max;

  /// How far one press of a key moves the number: one by default.
  final int step;

  /// What the number counts, for a screen reader.
  final String? semanticLabel;

  /// What a screen reader calls the minus key, before [semanticLabel]; null
  /// names it by its step in the reader's digits, after [semanticLabel]
  /// ("Quantity −1").
  final String? decreaseLabel;

  /// What a screen reader calls the plus key, before [semanticLabel]; null
  /// names it by its step in the reader's digits, after [semanticLabel]
  /// ("Quantity +1").
  final String? increaseLabel;

  /// A number as the window shows it and a screen reader hears it ("45 min");
  /// the number in the reader's digits otherwise.
  final String Function(int value)? valueText;

  /// What is wrong with the number, under the stepper beside a red lamp, as
  /// a text field shows it; the window says it is invalid. Null, the stepper is not in error.
  final String? errorText;

  /// Its style, over [ApplianceThemeData.stepperStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  // A key's name: the words given, before what it counts; else what it counts
  // and the signed step in the reader's digits, which reads in any language.
  String _name(
    RawWidgetsLocalizations words,
    String? verb, {
    required bool up,
  }) {
    if (verb != null) {
      return semanticLabel == null ? verb : '$verb $semanticLabel';
    }
    final signed = '${up ? '+' : '−'}${words.formatDecimal(step)}';
    return semanticLabel == null ? signed : '$semanticLabel $signed';
  }

  @override
  Widget build(BuildContext context) => applianceFieldFrame(
    errorText: errorText,
    enabled: onChanged != null,
    stretch: false,
    control: Builder(builder: _stepper),
  );

  Widget _stepper(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final off = onChanged == null;
    // Its own error, or that of a field round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    final layers = [style, theme.stepperStyle];
    final frame = RawStyleOf(layers, {if (off) WidgetState.disabled});
    final figure = frame.text(
      theme.textTheme.figure.copyWith(
        fontSize: 18,
        color: off ? c.onDisplay.withValues(alpha: 0.5) : c.onDisplay,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final words = RawWidgetsLocalizations.of(context);
    String shown(int n) => valueText?.call(n) ?? words.formatDecimal(n);
    // The longest number the window shows, as it will be set.
    final scaler = MediaQuery.textScalerOf(context);
    var figureSize = Size.zero;
    for (final n in [min, max]) {
      final painter = TextPainter(
        text: TextSpan(text: shown(n), style: figure),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      figureSize = Size(
        math.max(figureSize.width, painter.width),
        math.max(figureSize.height, painter.height),
      );
      painter.dispose();
    }
    // The keys and the window are one height: the control's, or taller as
    // the text grows.
    // A style's sizes hold the window, its keys standing at its height.
    final box = frame.sizeOf(
      Size(
        math.max(52.0, figureSize.width + 2 * ApplianceSpacing.medium),
        math.max(
          applianceGrownHeight(
            context,
            frame.minimumSize?.height ?? theme.controlHeight,
          ),
          figureSize.height + 2 * ApplianceSpacing.small,
        ),
      ),
    );
    final h = box.height;
    final windowWidth = box.width;
    final outer = applianceOuterCorners(
      theme,
      frame,
      theme.radiusKey,
      Directionality.of(context),
    );
    Widget stepKey(bool up, String label) {
      final to = (up ? value + step : value - step).clamp(min, max);
      final can = !off && to != value;
      return RawButton(
        onPressed: can ? () => onChanged!(to) : null,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final layered = RawStyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final base = pressed
              ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
              : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
          // The window takes the fill; the keys a style's rim and relief.
          final face = layered
              .borderOn(disabled ? base.asDisabled(c) : base, colors: c)
              .copyWith(
                foreground:
                    layered.foregroundColor ??
                    (disabled ? c.textDisabled : c.text),
                focus: states.contains(WidgetState.focused)
                    ? c.focus
                    : _none(c.focus),
                // A style's corners shape the stepper's outer corners: the
                // start ones on the key before the window, the end ones on the
                // key after it.
                borderRadius: outer == null
                    ? null
                    : up
                    ? BorderRadiusDirectional.only(
                        topStart: Radius.circular(theme.radiusKey),
                        bottomStart: Radius.circular(theme.radiusKey),
                        topEnd: outer.topEnd,
                        bottomEnd: outer.bottomEnd,
                      )
                    : BorderRadiusDirectional.only(
                        topStart: outer.topStart,
                        bottomStart: outer.bottomStart,
                        topEnd: Radius.circular(theme.radiusKey),
                        bottomEnd: Radius.circular(theme.radiusKey),
                      ),
              );
          return applianceTapTarget(
            context,
            layered,
            child: SizedBox.square(
              dimension: h,
              child: AnimatedApplianceSurface(
                decoration: face,
                child: CustomPaint(
                  painter: _PlusMinusPainter(face.foreground, plus: up),
                ),
              ),
            ),
          );
        },
      );
    }

    final window = applianceWindowDecoration(
      theme,
      ApplianceSurfaceDecoration.well(
        c,
        fill: frame.backgroundColor ?? c.display,
        radius: theme.radiusSmallKey + 2,
      ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        height: h,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            stepKey(false, _name(words, decreaseLabel, up: false)),
            const SizedBox(width: ApplianceSpacing.small),
            // The window's node: its name and its number, once.
            Semantics(
              container: true,
              label: semanticLabel,
              value: shown(value),
              validationResult: wrong
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              excludeSemantics: true,
              child: SizedBox(
                width: windowWidth,
                height: h,
                child: ApplianceSurface(
                  decoration: window,
                  child: applianceWindowFigures(
                    theme,
                    Center(
                      child: RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: Text(
                          shown(value),
                          maxLines: 1,
                          softWrap: false,
                          style: figure,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: ApplianceSpacing.small),
            stepKey(true, _name(words, increaseLabel, up: true)),
          ],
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
      ..add(IntProperty('max', max))
      ..add(IntProperty('step', step, defaultValue: 1));
  }
}

class _PlusMinusPainter extends CustomPainter {
  _PlusMinusPainter(this.color, {required this.plus});

  final Color color;
  final bool plus;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c.translate(-6, 0), c.translate(6, 0), paint);
    if (plus) canvas.drawLine(c.translate(0, -6), c.translate(0, 6), paint);
  }

  @override
  bool shouldRepaint(_PlusMinusPainter old) =>
      old.color != color || old.plus != plus;
}
