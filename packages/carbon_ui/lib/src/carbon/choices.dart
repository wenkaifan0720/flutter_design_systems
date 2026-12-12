/// Carbon's choices: a square box filled with the accent when ticked, a
/// round radio with an accent dot, a square switch, a row of segments
/// whose chosen one is filled with the accent, chips, and tabs whose chosen
/// one stands on a 2 px accent rule. Focus after a key: the focus rule
/// along a segment's or a chip's foot; a quiet square plate round a small
/// control's surface (a checkbox's, a radio's, a switch's) and on a tab.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/choice_faces.dart';
import 'parts/group_radio.dart';
import 'parts/hand_clip.dart';
import 'parts/ink_layers.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'parts/words.dart';
import 'theme.dart';

/// One option of a [CarbonSegmentedButton] or a [CarbonTabBar]: its
/// [value], its [label] and an optional [icon].
///
/// ```dart
/// const CarbonSegment(value: 'reading', label: 'Reading')
/// ```
///
/// {@category Forms}
@immutable
class CarbonSegment<T> {
  /// An option.
  const CarbonSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// What choosing it chooses.
  final T value;

  /// Its text.
  final String label;

  /// A glyph before its text.
  final Widget? icon;

  /// Its name for a screen reader, when its text is not.
  final String? semanticLabel;
}

/// Carbon's checkbox: a 16 px box with a 1 px `icon-primary` border, filled
/// in `icon-primary` with an `icon-inverse` tick when ticked; [value] null
/// is mixed (with [tristate]). [isError] draws Carbon's invalid state in
/// `support-error`. With a [label] the text stands 11 after the box and the
/// row is the target; the box stands 3 in from the row's start, as Carbon's
/// `margin-inline-start` sets it. Focus after a key draws Carbon's 2 px
/// `focus` outline round the box.
///
/// ```dart
/// CarbonCheckbox(value: lent, onChanged: (v) => setState(() => lent = v!), label: const Text('Lent to a friend'))
/// ```
///
/// {@category Forms}
class CarbonCheckbox extends StatelessWidget {
  /// A checkbox.
  const CarbonCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// Ticked, not, or (with [tristate]) null for mixed.
  final bool? value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether null (mixed) is one of its values.
  final bool tristate;

  /// Whether its value is wrong.
  final bool isError;

  /// Its text, beside the box at its end; the row is the target and a
  /// screen reader reads them as its name.
  final Widget? label;

  /// What a screen reader calls it; [label]'s words when null.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [CarbonThemeData.checkboxStyle] (then
  /// [CarbonThemeData.toggleStyle]), for its state (selected while ticked
  /// or mixed): the box's fill ([RawStyle.backgroundColor]), line ([RawStyle.side],
  /// else [RawStyle.sideColor]), outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows] and size ([RawStyle.fixedSize], at most
  /// [RawStyle.maximumSize]); the overlay round it ([RawStyle.overlayColor]); the
  /// tick's text colour and side ([RawStyle.iconColor], [RawStyle.iconSize]) and
  /// the spring it is drawn on with ([RawStyle.motion]); the text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]); the row's space
  /// ([RawStyle.padding]) and least height ([RawStyle.minimumSize], 44 of
  /// its own); its target ([RawStyle.tapTargetSize]), its pointer
  /// ([RawStyle.mouseCursor]) and what stands under and over the box
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final words = label;
    final layers = [style, theme.checkboxStyle, theme.toggleStyle];
    return RawButton(
      mouseCursor: carbonCursor(layers),
      mergeSemantics: words != null,
      onPressed: change == null
          ? null
          : () => change(switch (value) {
              false => true,
              true => tristate ? null : false,
              null => false,
            }),
      focusNode: focusNode,
      checked: value ?? false,
      mixed: value == null,
      isError: wrong,
      semanticLabel: semanticLabel,
      builder: (context, states, _) {
        final given = {...states, if (value != false) WidgetState.selected};
        final layered = RawStyleOf(layers, given);
        final off = states.contains(WidgetState.disabled);
        final on = value != false;
        final own = Size.square(CarbonMetrics.of(context).checkSide);
        final side = carbonIndicatorSize(layered, own, least: false);
        // Carbon: unchecked, a 1 px `icon-primary` frame; checked or mixed,
        // filled with `icon-primary` and the mark in `icon-inverse`; off,
        // `icon-disabled`; wrong, the frame in `support-error`.
        final frame = carbonStyledDecoration(
          theme,
          layered,
          CarbonDecoration(
            fill: on ? (off ? c.iconDisabled : c.iconPrimary) : null,
            edge: on
                ? null
                : off
                ? c.iconDisabled
                : wrong
                ? c.supportError
                : c.iconPrimary,
            overlayColor: layered.overlayColor?.resolve(given),
            radii: theme.radiiFor(
              const RawCorners.all(RawCorner.extraSmall),
              own,
            ),
          ),
          corners: const RawCorners.all(RawCorner.extraSmall),
          size: side,
        );
        final tick = CarbonChoiceTick(
          value: value,
          color: layered.iconColor ?? c.iconInverse,
          spring: carbonSpring(layered),
        );
        final tickSide = layered.iconSize;
        final face = CarbonChoiceFocus(
          shown: states.contains(WidgetState.focused) && !off,
          child: SizedBox.fromSize(
            size: side,
            child: carbonLayers(
              layered,
              given,
              CarbonFrame(
                decoration: frame,
                child: tickSide == null
                    ? tick
                    : Center(
                        child: SizedBox.square(
                          dimension: tickSide,
                          child: tick,
                        ),
                      ),
              ),
            ),
          ),
        );
        if (words == null) {
          return layered.tapTargetSize == null
              ? RawTapTargetPadding(child: face)
              : carbonTarget(layered, face);
        }
        final room = layered.padding(Directionality.of(context));
        // Carbon's row: the box 3 in and 3 down, its words 30 in and 1
        // down, 20 high, under a finger too.
        final row = ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: layered.minimumSize?.height ?? 20,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 3),
                child: face,
              ),
              const SizedBox(width: 11),
              Flexible(
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.bodyCompact01
                      .merge(layered.textStyle)
                      .copyWith(
                        color: off
                            ? c.textDisabled
                            : layered.foregroundColor ?? c.textPrimary,
                      ),
                  child: words,
                ),
              ),
            ],
          ),
        );
        // The row's target grows downward, so the box keeps Carbon's place
        // under a label. Rows stand 6 apart in a [CarbonCheckboxGroup]
        // (`.cds--checkbox-wrapper`'s 6 below a 20 row).
        final target = layered.tapTargetSize == null
            ? RawTapTargetPadding(
                alignment: AlignmentDirectional.topStart,
                child: row,
              )
            : carbonTarget(layered, row);
        return room == null ? target : Padding(padding: room, child: target);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value, ifNull: 'mixed'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// Carbon's fieldset round a group of choices (`CheckboxGroup`,
/// `RadioButtonGroup`): its legend in `label-01` `text-secondary`,
/// [legendGap] over the choices, the helper (or the error) 6 under them in
/// `helper-text-01`.
///
/// On a [RawInputDecorator]: the legend names the group, the error (else the
/// help) is its hint, and a group in error is invalid and marks every choice
/// in it (Carbon's `.cds--checkbox-group--invalid`,
/// `.cds--radio-button-group--invalid`). Off, it shows its help, not its
/// error, as Carbon does.
Widget _carbonFieldset(
  BuildContext context, {
  required String? legendText,
  required String? helperText,
  required String? errorText,
  required bool enabled,
  required double legendGap,
  required Widget child,
}) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final small = theme.textTheme.helperText01;
  // The same widgets stand with words and without, so a choice keeps its
  // focus as an error comes and goes.
  return RawInputDecorator(
    labelText: legendText,
    helperText: helperText,
    errorText: enabled ? errorText : null,
    enabled: enabled,
    builder: (context, parts) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (parts.label case final legend?) ...[
          DefaultTextStyle.merge(
            style: theme.textTheme.label01.copyWith(
              color: enabled ? c.textSecondary : c.textDisabled,
            ),
            child: legend,
          ),
          SizedBox(height: legendGap),
        ],
        parts.control,
        if (parts.error case final error?) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Carbon's `__invalid-icon`: WarningFilled before the words.
              CarbonIcon(
                CarbonIcons.warningFilled,
                size: 16,
                color: c.supportError,
              ),
              const SizedBox(width: CarbonSpacing.spacing03),
              Flexible(
                child: DefaultTextStyle.merge(
                  style: small.copyWith(color: c.textError),
                  child: error,
                ),
              ),
            ],
          ),
        ] else if (parts.helper case final help?) ...[
          const SizedBox(height: 6),
          DefaultTextStyle.merge(
            style: small.copyWith(
              color: enabled ? c.textHelper : c.textDisabled,
            ),
            child: help,
          ),
        ],
      ],
    ),
    child: child,
  );
}

/// Carbon's checkbox group (`CheckboxGroup`): a [legendText] over its
/// checkboxes, 6 between the legend and the first (`.cds--fieldset`'s 8
/// less the first box's 2) and 6 between rows (`.cds--checkbox-wrapper`'s
/// `margin-block-end`), a [helperText] or an [errorText] 6 under the last.
///
/// ```dart
/// CarbonCheckboxGroup(legendText: 'Alerts', children: [CarbonCheckbox(value: mail, onChanged: setMail, label: const Text('Mail'))])
/// ```
///
/// {@category Forms}
class CarbonCheckboxGroup extends StatelessWidget {
  /// A group of [children], usually [CarbonCheckbox]es.
  const CarbonCheckboxGroup({
    super.key,
    required this.children,
    this.legendText,
    this.helperText,
    this.errorText,
    this.enabled = true,
  });

  /// Its checkboxes.
  final List<Widget> children;

  /// What the group is, over it (Carbon's `legendText`).
  final String? legendText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in `text-error`, in place of [helperText].
  final String? errorText;

  /// Whether its text reads as on; the checkboxes turn off on their own.
  final bool enabled;

  @override
  Widget build(BuildContext context) => _carbonFieldset(
    context,
    legendText: legendText,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    legendGap: 6,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: children,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('legendText', legendText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// Carbon's checkbox group (`CheckboxGroup`) built from [options]: one
/// [CarbonCheckbox] per option in Carbon's fieldset, the set's value one
/// [Set], and with [selectAllLabel] a parent checkbox over them that is
/// mixed while only some are checked (Carbon's indeterminate checkbox), its
/// options 24 in under it.
///
/// Each box is its own Tab stop and Space checks it; the arrows don't move
/// between them. The legend names the group to a screen reader, the error
/// (else the help) is its hint; in error the group is invalid and every box
/// takes Carbon's `support-error` frame. A [CarbonCheckboxGroup] holds
/// checkboxes you build yourself.
///
/// ```dart
/// CarbonCheckboxOptions<String>(legendText: 'Alerts', options: const ['Mail', 'Text'], labelOf: (v) => v, value: alerts, onChanged: setAlerts)
/// ```
///
/// {@category Forms}
class CarbonCheckboxOptions<T> extends StatelessWidget {
  /// A checkbox per one of [options].
  const CarbonCheckboxOptions({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.selectAllLabel,
    this.direction = Axis.vertical,
  });

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its box.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null turns the group
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the parent's press.
  final bool Function(T value)? isEnabled;

  /// What the group is, over it (Carbon's `legendText`).
  final String? legendText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in `text-error`, in place of [helperText].
  final String? errorText;

  /// The words of a parent checkbox over the options that checks or clears
  /// them all; null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along a row.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return _carbonFieldset(
      context,
      legendText: legendText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      legendGap: 6,
      child: RawCheckboxGroup<T>(
        options: options,
        value: value,
        initialValue: initialValue,
        onChanged: onChanged,
        isEnabled: isEnabled,
        builder: (context, group) {
          final boxes = [
            for (final item in group.items)
              CarbonCheckbox(
                key: ObjectKey(item.value),
                value: item.checked,
                onChanged: item.onChanged,
                label: Text(labelOf(item.value)),
              ),
          ];
          final list = direction == Axis.vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: boxes,
                )
              : Wrap(
                  spacing: CarbonSpacing.spacing05,
                  runSpacing: 6,
                  children: boxes,
                );
          final all = selectAllLabel;
          if (all == null) return list;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              CarbonCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                label: Text(all),
              ),
              // Carbon's nested checkboxes: 24 in under their parent.
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: CarbonSpacing.spacing06,
                ),
                child: list,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('legendText', legendText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A group of radios, one per option, each a circle ruled in the text colour round
/// a text-coloured dot beside its text, the row its target; one Tab stop,
/// the arrows choose (Flutter's `RadioGroup`). Each circle stands on the
/// row's start edge, where a field's box and its label start in a column of
/// fields. [secondaryOf] puts a widget after an option's words (a palette's
/// swatches), as `RadioListTile.secondary` does.
///
/// ```dart
/// CarbonRadioGroup<String>(options: const ['Paper', 'Ebook', 'Audio'], groupValue: format, labelOf: (v) => v, onChanged: setFormat)
/// ```
///
/// {@category Forms}
class CarbonRadioGroup<T> extends StatelessWidget {
  /// A group of radios.
  const CarbonRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.secondaryOf,
    this.legendText,
    this.helperText,
    this.errorText,
    this.style,
  });

  /// What the group is, over it (Carbon's `legendText`), 8 over the
  /// radios.
  final String? legendText;

  /// Help 6 under it.
  final String? helperText;

  /// What is wrong, 6 under it in `text-error`, in place of [helperText].
  final String? errorText;

  /// The options, in order.
  final List<T> options;

  /// The chosen one, or null.
  final T? groupValue;

  /// Each option's words.
  final String Function(T value) labelOf;

  /// What shows after an option's words, as `RadioListTile.secondary` does
  /// (a palette's [CarbonPaletteSwatch]); null, or a null return, shows nothing. It only
  /// shows: a screen reader hears the text.
  final Widget? Function(T value)? secondaryOf;

  /// Called with a new choice; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether one option can be chosen; all can when null.
  final bool Function(T value)? isEnabled;

  /// Down the page or along a row.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.radioStyle], for each option's state
  /// (selected for the chosen one, hovered, pressed, focused, disabled):
  /// its circle's fill ([RawStyle.backgroundColor]), line ([RawStyle.side], else
  /// [RawStyle.sideColor]), outline ([RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners]), [RawStyle.shadows] and size
  /// ([RawStyle.fixedSize]); the overlay under it ([RawStyle.overlayColor]); the
  /// dot's text colour and side ([RawStyle.iconColor], [RawStyle.iconSize]) and its
  /// spring ([RawStyle.motion]); the text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]); each row's space ([RawStyle.padding]) and least
  /// height ([RawStyle.minimumSize], 44 of its own).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layers = [style, theme.radioStyle];
    // In error, every circle takes `support-error` (Carbon's
    // `.cds--radio-button-group--invalid`); off, none does.
    final wrong =
        (errorText != null || RawInputDecorator.isErrorOf(context)) &&
        change != null;
    final rows = [
      for (final option in options)
        CarbonGroupRadio<T>(
          key: ObjectKey(option),
          isError: wrong,
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, given) {
            final states = {...given, if (wrong) WidgetState.error};
            final off = states.contains(WidgetState.disabled);
            final secondary = secondaryOf?.call(option);
            final layered = RawStyleOf(layers, states);
            final room = layered.padding(Directionality.of(context));
            // Carbon's row: the 18 circle 2 in and 1 down, its words 30
            // in, 21 high, under a finger too.
            final row = ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: layered.minimumSize?.height ?? 21,
              ),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(2, 1, 10, 2),
                    child: CarbonRadioIndicator(states: states, style: layered),
                  ),
                  Flexible(
                    child: Text(
                      labelOf(option),
                      style: theme.textTheme.bodyCompact01
                          .merge(layered.textStyle)
                          .copyWith(
                            color: off
                                ? c.textDisabled
                                : layered.foregroundColor ?? c.textPrimary,
                          ),
                    ),
                  ),
                  if (secondary != null) ...[
                    const SizedBox(width: CarbonSpacing.spacing03),
                    secondary,
                  ],
                ],
              ),
            );
            return room == null ? row : Padding(padding: room, child: row);
          },
        ),
    ];
    final group = CarbonGroupRadios<T>(
      value: groupValue,
      onChanged: (choice) {
        if (choice != null) change?.call(choice);
      },
      // The legend names the group (its fieldset's node).
      semanticLabel: legendText == null ? semanticLabel : null,
      // Carbon: 16 between radios in a row, 8 between rows in a column.
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CarbonSpacing.spacing03,
              children: rows,
            )
          : Wrap(spacing: CarbonSpacing.spacing05, children: rows),
    );
    return _carbonFieldset(
      context,
      legendText: legendText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      legendGap: CarbonSpacing.spacing03,
      child: group,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue));
  }
}

/// Carbon's toggle: a 48 × 24 pill in `toggle-off`, `support-success` when
/// on, its 18 knob sliding over `fast-01`; [small] is Carbon's 32 × 16
/// toggle with a check in its knob. Focus
/// draws Carbon's 2 px focus ring round the pill.
///
/// ```dart
/// CarbonSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), semanticLabel: 'Reminders')
/// ```
///
/// {@category Forms}
class CarbonSwitch extends StatelessWidget {
  /// A switch.
  const CarbonSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.small = false,
    this.labelText,
    this.labelA,
    this.labelB,
    this.style,
  });

  /// On or off.
  final bool value;

  /// Carbon's small toggle (32 × 16).
  final bool small;

  /// Carbon's `labelText`: what it turns, over it in `label-01`, 16
  /// above, and its name to a screen reader.
  final String? labelText;

  /// Carbon's `labelA`: the text beside it while off (`body-01`, 8 after).
  final String? labelA;

  /// Carbon's `labelB`: the text beside it while on.
  final String? labelB;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [CarbonThemeData.switchStyle] (then
  /// [CarbonThemeData.toggleStyle]), for its state (selected while on), as
  /// [CarbonSwitchIndicator.style] reads them; and its target
  /// ([RawStyle.tapTargetSize]) and pointer ([RawStyle.mouseCursor]).
  /// `foreground`, `textStyle` and `padding` don't apply: a switch has no
  /// words of its own.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `mouseCursor`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final theme = CarbonTheme.of(context);
    final layers = [style, theme.switchStyle, theme.toggleStyle];
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: semanticLabel ?? labelText,
      mouseCursor: carbonCursor(layers),
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final c = theme.colors;
        final face = CarbonSwitchIndicator(
          states: states,
          value: value,
          small: small,
          style: style,
        );
        final layered = RawStyleOf(layers, {
          ...states,
          if (value) WidgetState.selected,
        });
        final target = layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : carbonTarget(layered, face);
        final state = value ? labelB : labelA;
        final row = state == null
            ? target
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  target,
                  const SizedBox(width: CarbonSpacing.spacing03),
                  ExcludeSemantics(
                    child: Text(
                      state,
                      style: theme.textTheme.body01.copyWith(
                        color: off ? c.textDisabled : c.textPrimary,
                      ),
                    ),
                  ),
                ],
              );
        final label = labelText;
        if (label == null) return row;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                label,
                style: theme.textTheme.label01.copyWith(
                  color: off ? c.textDisabled : c.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: CarbonSpacing.spacing05),
            row,
          ],
        );
      },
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

// One segment of Carbon's content switcher (`.cds--content-switcher-btn`):
// its words in `body-compact-01` at the start, 16 in, in `text-secondary`;
// `layer-hover` and `text-primary` under a pointer; chosen, a 4-round
// `layer-selected-inverse` fill with its words in `text-inverse`. Focus:
// Carbon's 2 px inset `focus` border, with the 1 px `focus-inset` ring
// inside on the chosen one.
Widget _segmentFace(
  BuildContext context,
  CarbonThemeData theme,
  Set<WidgetState> states,
  CarbonSegment<Object?> s,
  CarbonStyle? style,
) {
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.segmentedStyle], states);
  final glyph = layered.iconSize ?? 16;
  final on = states.contains(WidgetState.selected);
  final off = states.contains(WidgetState.disabled);
  final hovered =
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);
  final level = CarbonLayer.levelOf(context);
  final words = off
      ? c.textDisabled
      : on
      ? c.textInverse
      : hovered
      ? c.textPrimary
      : c.textSecondary;
  final fill = on
      ? (layered.backgroundColor ??
            (off ? c.layerSelectedDisabled : c.layerSelectedInverse))
      : off
      ? null
      : layered.overlayColor?.resolve(states) ??
            (hovered ? c.layerHoverAt(level + 1) : null);
  const radius = BorderRadius.all(Radius.circular(4));
  return ConstrainedBox(
    constraints: carbonConstraints(
      layered,
      minHeight: carbonGrownHeight(context, _segmentHeight(theme)),
    ),
    child: CustomPaint(
      painter: fill == null
          ? null
          : _SegmentFillPainter(fill, on ? radius : BorderRadius.zero),
      child: CarbonFocusBorder(
        shown: states.contains(WidgetState.focused) && !off,
        filled: on,
        child: Padding(
          padding: carbonPadding(
            layered,
            context,
            const EdgeInsets.symmetric(
              horizontal: CarbonSpacing.spacing05,
              vertical: CarbonSpacing.spacing03,
            ),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.icon != null) ...[
                  carbonIconAt(
                    s.icon!,
                    size: glyph,
                    color: off ? words : layered.iconColor ?? words,
                  ),
                  const SizedBox(width: CarbonSpacing.spacing03),
                ],
                Flexible(
                  child: Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyCompact01
                        .merge(layered.textStyle)
                        .copyWith(color: layered.foregroundColor ?? words),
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

class _SegmentFillPainter extends CustomPainter {
  const _SegmentFillPainter(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    radius.toRRect(Offset.zero & size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_SegmentFillPainter old) =>
      old.color != color || old.radius != radius;
}

// A content switcher's height: Carbon's `lg` (48) at the standard
// density, `md` (40) at a desk's.
double _segmentHeight(CarbonThemeData theme) =>
    theme.density.height(theme.metrics.segmentedHeight, least: 32);

/// Carbon's content switcher (`ContentSwitcher`): a 4-round box ruled 1 px
/// in `border-inverse`, its segments sharing the width between 16-high
/// `border-subtle` dividers; the chosen one filled with
/// `layer-selected-inverse`. Carbon's `lg` (48) on a phone, `md` (40)
/// at a desk. One choice by
/// default (radios: one Tab stop, the arrows choose); several with
/// [multiSelectionEnabled]. When the segments' words don't fit side by
/// side (200% text, a narrow column) they stack, each the full width, and
/// keep every word.
///
/// ```dart
/// CarbonSegmentedButton<String>(segments: const [CarbonSegment(value: 'day', label: 'Day'), CarbonSegment(value: 'night', label: 'Night')], selected: {mode}, onSelectionChanged: (s) => setMode(s.first))
/// ```
///
/// {@category Forms}
class CarbonSegmentedButton<T> extends StatelessWidget {
  /// A segmented row.
  const CarbonSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.expand = true,
    this.semanticLabel,
    this.style,
  }) : assert(segments.length >= 2);

  /// The segments, in order.
  final List<CarbonSegment<T>> segments;

  /// The chosen values.
  final Set<T> selected;

  /// Called with the new choice; null turns the row off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be chosen.
  final bool multiSelectionEnabled;

  /// Whether none may be.
  final bool emptySelectionAllowed;

  /// Whether the segments share the width they are given; when their words
  /// don't fit side by side they stack whatever this says.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.segmentedStyle]. The row's box, for
  /// no state (disabled when the row is off): its plane ([RawStyle.backgroundColor]),
  /// its line and the dividers ([RawStyle.side], else [RawStyle.sideColor]), its
  /// outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], each corner's step; the cells' corners run with it)
  /// and [RawStyle.shadows]. Each segment, for its state: a chosen one's
  /// tint ([RawStyle.backgroundColor], selected), the overlay ([RawStyle.overlayColor]), the
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), the tick and glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and the tick's spring
  /// ([RawStyle.motion]), its space ([RawStyle.padding]) and its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    CarbonSegment<T> of(T v) => segments.firstWhere((s) => s.value == v);
    final off = onSelectionChanged == null;
    final row = RawStyleOf(
      [style, theme.segmentedStyle],
      {if (off) WidgetState.disabled},
    );
    const box = Size(200, 40);
    final ink = carbonStyledDecoration(
      theme,
      row,
      CarbonDecoration(
        edge: off ? c.borderDisabled : c.borderInverse,
        radii: const BorderRadius.all(Radius.circular(4)),
      ),
      size: box,
    );
    final pen = row.side;
    final divider = pen?.style == BorderStyle.none
        ? const Color(0x00000000)
        : carbonLineColor(row, c.borderSubtle01)!;
    final picked = [for (final s in segments) selected.contains(s.value)];
    // The cells fill the one plane (a tap anywhere in it reaches a cell),
    // their paint cut just inside any frame round it.
    final inset = ink.edge == null ? 0.0 : ink.stroke;
    Widget layout(BuildContext context, List<Widget> keys) {
      final outer = ink.radii.resolve(Directionality.of(context));
      Radius less(Radius r) => Radius.circular(math.max(0, r.x - inset));
      return CarbonFrame(
        decoration: ink,
        child: CarbonClip(
          radii: BorderRadius.only(
            topLeft: less(outer.topLeft),
            topRight: less(outer.topRight),
            bottomLeft: less(outer.bottomLeft),
            bottomRight: less(outer.bottomRight),
          ),
          inset: inset,
          child: _Segments(
            expand: expand,
            textDirection: Directionality.of(context),
            divider: divider,
            chosen: picked,
            children: keys,
          ),
        ),
      );
    }

    final options = [for (final s in segments) s.value];
    if (multiSelectionEnabled) {
      return RawSegmentedButton<T>(
        options: options,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        labelOf: (v) => of(v).semanticLabel ?? of(v).label,
        semanticLabel: semanticLabel,
        minimumSize: Size.zero,
        mouseCursor: carbonCursor([style, theme.segmentedStyle]),
        layoutBuilder: layout,
        itemBuilder: (context, v, states) =>
            _segmentFace(context, theme, states, of(v), style),
      );
    }
    final change = onSelectionChanged;
    final chosen = selected.isEmpty ? null : selected.first;
    return CarbonGroupRadios<T>(
      value: chosen,
      onChanged: (v) {
        if (v != null) {
          change?.call({v});
        } else if (emptySelectionAllowed) {
          change?.call(<T>{});
        }
      },
      semanticLabel: semanticLabel,
      child: Builder(
        builder: (context) => layout(context, [
          for (final v in options)
            CarbonGroupRadio<T>(
              key: ObjectKey(v),
              value: v,
              enabled: change != null,
              toggleable: emptySelectionAllowed,
              label: of(v).semanticLabel ?? of(v).label,
              builder: (context, states) =>
                  _segmentFace(context, theme, states, of(v), style),
            ),
        ]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(IntProperty('segments', segments.length));
  }
}

// Segments side by side when their words fit, sharing the width with
// [expand] (equal shares when the widest fits that way); stacked, each the
// full width, when they don't. Never cut. A hand [divider] stands
// between each two, inset from the box's line.
class _Segments extends MultiChildRenderObjectWidget {
  const _Segments({
    required this.expand,
    required this.textDirection,
    required this.divider,
    required this.chosen,
    required super.children,
  });

  final bool expand;
  final TextDirection textDirection;
  final Color divider;
  final List<bool> chosen;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegments(expand, textDirection, divider)..chosen = chosen;

  @override
  void updateRenderObject(BuildContext context, _RenderSegments r) => r
    ..expand = expand
    ..textDirection = textDirection
    ..divider = divider
    ..chosen = chosen;
}

class _SegmentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegments extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentData> {
  _RenderSegments(this._expand, this._textDirection, this._divider);

  Color _divider;
  set divider(Color v) {
    if (v == _divider) return;
    _divider = v;
    markNeedsPaint();
  }

  // Whether the last layout stacked the segments.
  bool _stacked = false;

  // Which segments are chosen: no divider stands beside one.
  List<bool> _chosen = const [];
  set chosen(List<bool> v) {
    if (listEquals(v, _chosen)) return;
    _chosen = v;
    markNeedsPaint();
  }

  bool _expand;
  set expand(bool v) {
    if (v == _expand) return;
    _expand = v;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentData) child.parentData = _SegmentData();
  }

  List<RenderBox> get _kids => [
    for (var c = firstChild; c != null; c = childAfter(c)) c,
  ];

  // Each segment's width side by side within [max], or null to stack.
  List<double>? _widths(double max) {
    final kids = _kids;
    if (kids.isEmpty) return const [];
    final want = [
      for (final k in kids) k.getMaxIntrinsicWidth(double.infinity),
    ];
    final sum = want.fold<double>(0, (a, b) => a + b);
    if (sum > max + 0.01) return null;
    if (!_expand || !max.isFinite) return want;
    final widest = want.reduce(math.max);
    if (widest * kids.length <= max) {
      return [for (final _ in kids) max / kids.length];
    }
    final spare = (max - sum) / kids.length;
    return [for (final w in want) w + spare];
  }

  // Lays the segments out (or measures them, [dry]) and returns the size;
  // places them when not dry.
  Size _run(BoxConstraints constraints, {required bool dry}) {
    final kids = _kids;
    if (kids.isEmpty) return constraints.smallest;
    Size sizeOf(RenderBox k, BoxConstraints c) {
      if (dry) return k.getDryLayout(c);
      k.layout(c, parentUsesSize: true);
      return k.size;
    }

    final max = constraints.maxWidth;
    final widths = _widths(max);
    if (widths != null) {
      var height = 0.0;
      for (var i = 0; i < kids.length; i++) {
        height = math.max(
          height,
          sizeOf(kids[i], BoxConstraints.tightFor(width: widths[i])).height,
        );
      }
      final total = widths.fold<double>(0, (a, b) => a + b);
      final width = _expand && max.isFinite ? max : total;
      var x = 0.0;
      for (var i = 0; i < kids.length; i++) {
        sizeOf(
          kids[i],
          BoxConstraints.tightFor(width: widths[i], height: height),
        );
        if (!dry) {
          final dx = _textDirection == TextDirection.rtl
              ? width - x - widths[i]
              : x;
          (kids[i].parentData! as _SegmentData).offset = Offset(dx, 0);
        }
        x += widths[i];
      }
      return constraints.constrain(Size(width, height));
    }
    var y = 0.0;
    for (final k in kids) {
      final h = sizeOf(k, BoxConstraints.tightFor(width: max)).height;
      if (!dry) (k.parentData! as _SegmentData).offset = Offset(0, y);
      y += h;
    }
    return constraints.constrain(Size(max, y));
  }

  @override
  void performLayout() {
    size = _run(constraints, dry: false);
    _stacked = _widths(constraints.maxWidth) == null;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _run(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) => _kids.fold(
    0,
    (a, k) => math.max(a, k.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _kids.fold(0, (a, k) => a + k.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _run(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final kids = _kids;
    if (kids.length < 2) return;
    // Carbon's dividers: 1 × 16, centred, none beside a chosen segment;
    // stacked, a full-width line.
    final line = Paint()..color = _divider;
    for (var i = 1; i < kids.length; i++) {
      final k = kids[i];
      if (i < _chosen.length && (_chosen[i] || _chosen[i - 1])) continue;
      final at = (k.parentData! as _SegmentData).offset;
      if (_stacked) {
        context.canvas.drawRect(
          Rect.fromLTWH(offset.dx, offset.dy + at.dy, size.width, 1),
          line,
        );
      } else {
        final x =
            offset.dx +
            (_textDirection == TextDirection.rtl
                ? at.dx + k.size.width - 1
                : at.dx);
        context.canvas.drawRect(
          Rect.fromLTWH(x, offset.dy + (size.height - 16) / 2, 1, 16),
          line,
        );
      }
    }
  }
}

/// Carbon's selectable tag (`SelectableTag`), for a filter: words in
/// `label-01` on a 24-high pill of `layer`, framed 1 px in
/// `border-inverse`, `layer-hover` under a pointer; chosen, it is
/// `layer-selected-inverse` with its text in `text-inverse`. An [icon]
/// or an [avatar] (16) stands 4 before the text. Focus: Carbon's 2 px
/// `focus` ring 1 px out.
///
/// ```dart
/// CarbonChip(label: const Text('Unread'), selected: unread, onSelected: (v) => setState(() => unread = v))
/// ```
///
/// {@category Forms}
class CarbonChip extends StatelessWidget {
  /// A filter chip.
  const CarbonChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.avatar,
    this.semanticLabel,
    this.style,
  });

  /// Its text, on one line (a [Text] takes the label style and fades at
  /// the line's end).
  final Widget label;

  /// Its name to a screen reader; null: [label]'s words.
  final String? semanticLabel;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onSelected;

  /// A 16 glyph before its text (Carbon's `renderIcon`).
  final Widget? icon;

  /// A small picture before its text (a palette's swatch), 16 across;
  /// it stands in for [icon].
  final Widget? avatar;

  /// Overrides, over [CarbonThemeData.chipStyle], for its state (selected
  /// while chosen): its plane ([RawStyle.backgroundColor]), a frame ([RawStyle.side],
  /// else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows], its overlay ([RawStyle.overlayColor]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the tick and glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and the tick's spring
  /// ([RawStyle.motion]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]),
  /// its target ([RawStyle.tapTargetSize]), its pointer
  /// ([RawStyle.mouseCursor]) and what stands under and over it
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    final said = carbonTextOf(label);
    final level = CarbonLayer.levelOf(context);
    return RawButton(
      onPressed: change == null ? null : () => change(!selected),
      selected: selected,
      semanticSelected: selected,
      semanticLabel: semanticLabel ?? said,
      excludeSemantics: true,
      mouseCursor: carbonCursor([style, theme.chipStyle]),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.chipStyle], states);
        final off = states.contains(WidgetState.disabled);
        final hovered =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final words =
            layered.foregroundColor ??
            (off
                ? c.textDisabled
                : selected
                ? c.textInverse
                : c.textPrimary);
        final lead = avatar;
        final glyph = icon;
        const height = 24.0;
        final fill =
            layered.backgroundColor ??
            (off
                ? c.layerAt(level + 1)
                : selected
                ? c.layerSelectedInverse
                : hovered
                ? c.layerHoverAt(level + 1)
                : c.layerAt(level + 1));
        final face = ConstrainedBox(
          constraints: carbonConstraints(
            layered,
            minHeight: height,
            minWidth: 32,
            maxWidth: 208,
          ),
          child: carbonLayers(
            layered,
            states,
            CarbonChoiceFocus(
              shown: states.contains(WidgetState.focused) && !off,
              radius: 12,
              child: CarbonFrame(
                decoration: carbonStyledDecoration(
                  theme,
                  layered,
                  CarbonDecoration(
                    fill: fill,
                    edge: off ? c.borderDisabled : c.borderInverse,
                    overlayColor: layered.overlayColor?.resolve(states),
                    radii: const BorderRadius.all(Radius.circular(12)),
                  ),
                  size: const Size(64, height),
                ),
                child: Padding(
                  padding: carbonPadding(
                    layered,
                    context,
                    // Carbon's padding stands inside its 1 px frame; above
                    // and below, the 4 that centres label-01's 16 line in 24,
                    // so larger text grows the tag.
                    EdgeInsetsDirectional.only(
                      start:
                          (glyph != null || lead != null
                              ? CarbonSpacing.spacing02
                              : CarbonSpacing.spacing03) +
                          1,
                      end: CarbonSpacing.spacing03 + 1,
                      top: CarbonSpacing.spacing02,
                      bottom: CarbonSpacing.spacing02,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (lead != null) ...[
                        SizedBox.square(dimension: 16, child: lead),
                        const SizedBox(width: CarbonSpacing.spacing02),
                      ] else if (glyph != null) ...[
                        carbonIconAt(
                          glyph,
                          size: layered.iconSize ?? 16,
                          color: off ? words : layered.iconColor ?? words,
                        ),
                        const SizedBox(width: CarbonSpacing.spacing02),
                      ],
                      Flexible(
                        child: carbonText(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.label01
                              .merge(layered.textStyle)
                              .copyWith(color: words),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : carbonTarget(layered, face);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', carbonTextOf(label)))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

// A tab's 2 px foot, its full width.
class _TabRulePainter extends CustomPainter {
  const _TabRulePainter({required this.color, this.width = 2});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTWH(0, size.height - width, size.width, width),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TabRulePainter old) =>
      old.color != color || old.width != width;
}

/// Tabs: words in a row over a hairline; the chosen tab in the heavier
/// weight over a 2 px rule in the accent. A pointer tints a tab; focus
/// after a key lays a quiet plate on it, apart from the chosen tab's rule.
///
/// ```dart
/// CarbonTabBar<String>(tabs: const [CarbonSegment(value: 'notes', label: 'Notes'), CarbonSegment(value: 'quotes', label: 'Quotes')], value: tab, onChanged: setTab)
/// ```
///
/// {@category Shell and navigation}
class CarbonTabBar<T> extends StatefulWidget {
  /// A row of tabs.
  const CarbonTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, in order.
  final List<CarbonSegment<T>> tabs;

  /// The chosen tab's value.
  final T value;

  /// Called with a newly chosen tab's value; null turns the row off.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.tabStyle], for each tab's state
  /// (selected for the chosen one): its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the rule under the chosen one
  /// ([RawStyle.side], else [RawStyle.sideColor]; the side's width its weight),
  /// its overlay ([RawStyle.overlayColor]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize])
  /// and the spring the rule comes on with ([RawStyle.motion]). `fill`,
  /// `shape`, `borderRadius`, `corners` and `shadows` don't apply: a
  /// tab is words over the row's hairline, with no box of its own.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `motion`.
  final CarbonStyle? style;

  @override
  State<CarbonTabBar<T>> createState() => _CarbonTabBarState<T>();
}

class _CarbonTabBarState<T> extends State<CarbonTabBar<T>>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  int get _index =>
      math.max(0, widget.tabs.indexWhere((t) => t.value == widget.value));

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: CarbonMotion.of(context).stateSpring.dampingRatio,
      stiffness: CarbonMotion.of(context).stateSpring.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: _index,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    final i = _controller.index;
    if (i != _index) widget.onChanged?.call(widget.tabs[i].value);
  }

  @override
  void didUpdateWidget(CarbonTabBar<T> old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != _controller.length) {
      final was = _controller..removeListener(_chosen);
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    } else if (_index != _controller.index) {
      _controller.animateTo(_index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final bar = RawTabBar(
      controller: _controller,
      semanticLabel: widget.semanticLabel,
      isScrollable: true,
      mouseCursor: carbonCursor([widget.style, theme.tabStyle]),
      tabs: [
        for (final s in widget.tabs)
          RawTab(
            label: s.semanticLabel ?? s.label,
            enabled: widget.onChanged != null,
          ),
      ],
      tabBuilder: (context, tab, details) {
        final s = widget.tabs[details.index];
        final on = details.index == _index;
        final states = {...details.states, if (on) WidgetState.selected};
        final layered = RawStyleOf([widget.style, theme.tabStyle], states);
        final off = states.contains(WidgetState.disabled);
        final pen = layered.side;
        final hovered =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final words =
            layered.foregroundColor ??
            (off
                ? c.textDisabled
                : on || hovered
                ? c.textPrimary
                : c.textSecondary);
        // Carbon's line tab (`.cds--tabs__nav-item`): a 2 px foot in
        // `border-subtle`, `border-strong` under a pointer,
        // `border-interactive` chosen; it changes over `fast-01`.
        final foot = pen?.style == BorderStyle.none
            ? const Color(0x00000000)
            : on && !off
            ? (pen?.color ?? layered.sideColor ?? c.borderInteractive)
            : hovered && !off
            ? c.borderStrongAt(1)
            : c.borderSubtle01;
        return ConstrainedBox(
          // A long name ends in an ellipsis at most 320 wide (three fifths
          // of a phone), so the chosen tab and its neighbour show whole.
          constraints: carbonConstraints(
            layered,
            minHeight: theme.density.height(
              CarbonMetrics.of(context).tabHeight,
              least: 32,
            ),
            maxWidth: math.max(
              120,
              math.min(
                320,
                (MediaQuery.sizeOf(context).width -
                        2 * CarbonSpacing.spacing05) *
                    0.6,
              ),
            ),
          ),
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: foot),
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : CarbonMotion.fast01,
            curve: CarbonMotion.standardCurve,
            builder: (context, color, child) => CustomPaint(
              foregroundPainter: _TabRulePainter(
                color: color ?? foot,
                width: pen?.width ?? 2,
              ),
              child: child,
            ),
            child: CarbonFocusBorder(
              shown: states.contains(WidgetState.focused) && !off,
              child: CarbonBackground(
                color: layered.overlayColor?.resolve(states),
                child: Padding(
                  // Carbon's padding-inline; Carbon sets no block padding
                  // (the tab is 40 high), 4 here so larger text grows the
                  // tab and keeps off its edges.
                  padding: carbonPadding(
                    layered,
                    context,
                    const EdgeInsets.symmetric(
                      horizontal: CarbonSpacing.spacing05,
                      vertical: CarbonSpacing.spacing02,
                    ),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.icon != null) ...[
                          carbonIconAt(
                            s.icon!,
                            size: layered.iconSize ?? 16,
                            color: off ? words : layered.iconColor ?? words,
                          ),
                          const SizedBox(width: CarbonSpacing.spacing03),
                        ],
                        Flexible(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: carbonTextDirection(
                              s.label,
                              Directionality.of(context),
                            ),
                            style:
                                (on
                                        ? theme.textTheme.headingCompact01
                                        : theme.textTheme.bodyCompact01)
                                    .merge(layered.textStyle)
                                    .copyWith(color: words),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // Carbon draws no rule past the last tab: each tab's foot is its own.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: bar,
    );
  }
}

/// A palette as a settings choice shows it: three small squares, its
/// accent, its plane and its background in light or dark mode, each edged in the
/// theme's [CarbonColors.borderStrong01] so the background's square shows on the
/// background too. Sized for a radio group's [CarbonRadioGroup.secondaryOf],
/// a menu row or a segment ([size], 56 by 16). Silent to a screen reader:
/// the row names the palette.
///
/// ```dart
/// CarbonRadioGroup<RawNamedPalette>(options: palettes, groupValue: palette, labelOf: (p) => p.label, secondaryOf: (p) => CarbonPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
///
/// {@category Forms}
class CarbonPaletteSwatch extends StatelessWidget {
  /// A swatch of [palette]'s text colours.
  const CarbonPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// The palette shown.
  final RawNamedPalette palette;

  /// Which surface of [palette] to show; null for the theme's (the one the app
  /// shows now).
  final Brightness? brightness;

  /// A square's side: 16.
  static const double circle = 16;

  /// The swatch's size: three squares [CarbonSpacing.spacing02] apart, 56 by 16.
  static const Size size = Size(
    3 * circle + 2 * CarbonSpacing.spacing02,
    circle,
  );

  /// Overrides, over [CarbonThemeData.swatchStyle]: each square's line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows] and
  /// its side ([RawStyle.iconSize], [circle] of its own). `fill`
  /// doesn't apply: the squares are the palette's text colours. `minimumSize`,
  /// `maximumSize` and `fixedSize` don't apply: the swatch is three squares
  /// of [RawStyle.iconSize] across.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `iconSize` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final inks = palette.swatchesFor(brightness ?? c.brightness).take(3);
    final layered = RawStyleOf([style, theme.swatchStyle], const {});
    final side = layered.iconSize ?? circle;
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: Size(3 * side + 2 * CarbonSpacing.spacing02, side),
        child: Row(
          children: [
            for (final (i, ink) in inks.indexed) ...[
              if (i > 0) const SizedBox(width: CarbonSpacing.spacing02),
              SizedBox.square(
                dimension: side,
                child: CarbonFrame(
                  decoration: carbonStyledDecoration(
                    theme,
                    layered,
                    CarbonDecoration(
                      fill: ink,
                      edge: c.borderStrong01,
                      radii: theme.radiiFor(
                        const RawCorners.all(RawCorner.extraSmall),
                        Size.square(side),
                      ),
                    ),
                    corners: const RawCorners.all(RawCorner.extraSmall),
                    size: Size.square(side),
                  ).copyWith(fill: ink),
                ),
              ),
            ],
          ],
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
