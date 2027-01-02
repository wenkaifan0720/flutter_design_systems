/// Controls to choose with: a checkbox, radios, a switch, a segmented button, a chip, tabs and a palette.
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

/// A segment of a [CarbonSegmentedButton] or a tab of a [CarbonTabBar].
///
/// ```dart
/// const CarbonSegment(value: 'reading', label: 'Reading')
/// ```
///
/// {@category Forms}
@immutable
class CarbonSegment<T> {
  /// A segment labelled [label].
  const CarbonSegment({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
    this.semanticLabel,
  });

  /// What it stands for.
  final T value;

  /// Its label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Something after the label, such as a [CarbonBadge]. A screen reader doesn't read it; put what it says in
  /// [semanticLabel].
  final Widget? badge;

  /// The name for a screen reader, such as "Open, 4 tasks"; null uses the label.
  final String? semanticLabel;
}

/// A checkbox, for a choice or a fact, such as agreeing or picking rows. Use a [CarbonSwitch] for a setting that
/// changes at once.
///
/// Without a [label], give it a [semanticLabel].
///
/// ```dart
/// CarbonCheckbox(value: lent, onChanged: (v) => setState(() => lent = v!), label: const Text('Lent to a friend'))
/// ```
///
/// {@category Forms}
class CarbonCheckbox extends StatelessWidget {
  /// A checkbox that is checked when [value] is true.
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

  /// Whether it is checked; null for partly, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether [value] can be null, for partly checked. Pressing it then goes through all three.
  final bool tristate;

  /// Whether its value is wrong: the border is red.
  final bool isError;

  /// The label after it, usually a [Text]. Pressing it works too.
  final Widget? label;

  /// The name for a screen reader; null uses the label.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [CarbonThemeData.checkboxStyle] and [CarbonThemeData.toggleStyle]. `iconColor`, `iconSize` and
  /// `motion` are the tick's; `padding` and `minimumSize` are for the row with the label, the other properties for the
  /// box.
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder`, `foregroundBuilder` and `tapTargetSize`.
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
            // The theme's corner, to 5: rounder, a box reads as a radio.
            radii: BorderRadiusDirectional.circular(
              math.min(theme.shapes.corners.extraSmall, 5),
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
          decoration: frame,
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

/// A label above [child], and a help or error text under it.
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

/// Checkboxes for one question that you build yourself, with a label above them. For a list of options use
/// [CarbonCheckboxOptions].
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

  /// The checkboxes.
  final List<Widget> children;

  /// The label above it.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether its texts look enabled. To disable a checkbox, set its [CarbonCheckbox.onChanged] to null.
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

/// Checkboxes for one question, any number of them checked. With a [selectAllLabel], a checkbox above them checks or
/// clears all.
///
/// Keep the checked options yourself in [value], or leave it null and give only an [initialValue].
///
/// ```dart
/// CarbonCheckboxOptions<String>(legendText: 'Alerts', options: const ['Mail', 'Text'], labelOf: (v) => v, value: alerts, onChanged: setAlerts)
/// ```
///
/// {@category Forms}
class CarbonCheckboxOptions<T> extends StatelessWidget {
  /// A checkbox for each of the [options].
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

  /// The options.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The checked options; null keeps them inside, starting with [initialValue].
  final Set<T>? value;

  /// The options checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be used; null for all of them.
  final bool Function(T value)? isEnabled;

  /// The label above it.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The label of a checkbox above the options that checks or clears all; null for none.
  final String? selectAllLabel;

  /// Whether the checkboxes stand below each other or in a row, which continues on the next line when it is full.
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

/// Radios with labels, for one choice of a few. For more than about six options, use a [CarbonSelect].
///
/// It is one Tab stop; the arrow keys choose the next or previous option.
///
/// ```dart
/// CarbonRadioGroup<String>(options: const ['Paper', 'Ebook', 'Audio'], groupValue: format, labelOf: (v) => v, onChanged: setFormat)
/// ```
///
/// {@category Forms}
class CarbonRadioGroup<T> extends StatelessWidget {
  /// A radio for each of the [options].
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

  /// The label above it.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The options.
  final List<T> options;

  /// The chosen option; null when there is none.
  final T? groupValue;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Something after the label of an option, such as a [CarbonPaletteSwatch]; null for none. A screen reader doesn't
  /// read it.
  final Widget? Function(T value)? secondaryOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be used; null for all of them.
  final bool Function(T value)? isEnabled;

  /// Whether the radios stand below each other or in a row, which continues on the next line when it is full.
  final Axis direction;

  /// The name for a screen reader, when there is no [legendText].
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.radioStyle]. `iconColor`, `iconSize` and `motion` are the dot's; `padding` and
  /// `minimumSize` are for the row with the label, the other properties for the circle.
  ///
  /// Also uses `motion`.
  final CarbonStyle? style;

  // Carbon's room between two rows, which belongs half to each.
  static const double _betweenRadios = CarbonSpacing.spacing03;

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
      for (final (i, option) in options.indexed)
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
            // 21 is less than the 24 a pointer needs: a press between two rows
            // goes to the nearer one.
            return Padding(
              padding: direction == Axis.vertical
                  ? EdgeInsets.only(
                      top: i == 0 ? 0 : _betweenRadios / 2,
                      bottom: i == options.length - 1 ? 0 : _betweenRadios / 2,
                    )
                  : const EdgeInsets.only(top: 1, bottom: 2),
              child: room == null ? row : Padding(padding: room, child: row),
            );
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

/// A switch, for a setting that changes at once; Carbon's toggle.
///
/// Without a [labelText], give it a [semanticLabel].
///
/// ```dart
/// CarbonSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), semanticLabel: 'Reminders')
/// ```
///
/// {@category Forms}
class CarbonSwitch extends StatelessWidget {
  /// A switch that is on when [value] is true.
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

  /// Whether it is on.
  final bool value;

  /// Whether it is 32 by 16 in place of 48 by 24.
  final bool small;

  /// The label above it.
  final String? labelText;

  /// The text after it while it is off, such as "Off".
  final String? labelA;

  /// The text after it while it is on, such as "On".
  final String? labelB;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [CarbonThemeData.switchStyle] and [CarbonThemeData.toggleStyle]. `iconColor` and `iconSize` are
  /// the thumb's.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`. Also uses `mouseCursor`, `backgroundBuilder`,
  /// `foregroundBuilder` and `tapTargetSize`.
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
          onChanged: change,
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

// A segment's count after its words, silent: the segment's own name says it.
List<Widget> _segmentBadge(CarbonSegment<Object?> s) => [
  if (s.badge case final badge?) ...[
    const SizedBox(width: CarbonSpacing.spacing03),
    ExcludeSemantics(child: badge),
  ],
];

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
        decoration: on ? const CarbonDecoration(radii: radius) : null,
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
                ..._segmentBadge(s),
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

/// Two or more views of the same content, of which one shows, such as Week, Month and Year; Carbon's content switcher.
/// With [multiSelectionEnabled] several can be selected.
///
/// It is one Tab stop; the arrow keys move the choice. When the labels don't fit side by side, the segments stand below
/// each other.
///
/// ```dart
/// CarbonSegmentedButton<String>(segments: const [CarbonSegment(value: 'day', label: 'Day'), CarbonSegment(value: 'night', label: 'Night')], selected: {mode}, onSelectionChanged: (s) => setMode(s.first))
/// ```
///
/// {@category Forms}
class CarbonSegmentedButton<T> extends StatelessWidget {
  /// A control with [segments], those in [selected] selected.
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

  /// The segments, at least two.
  final List<CarbonSegment<T>> segments;

  /// The values of the selected segments.
  final Set<T> selected;

  /// Called with the values selected after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be selected.
  final bool multiSelectionEnabled;

  /// Whether the last one can be deselected.
  final bool emptySelectionAllowed;

  /// Whether it fills the width; otherwise it is as wide as its labels.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.segmentedStyle]. `backgroundColor` for [WidgetState.selected] is a selected
  /// segment's; `side`, the shape and the shadows are for the frame, the other properties for each segment.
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

/// A chip that switches a filter on and off; Carbon's selectable tag.
///
/// ```dart
/// CarbonChip(label: const Text('Unread'), selected: unread, onSelected: (v) => setState(() => unread = v))
/// ```
///
/// {@category Forms}
class CarbonChip extends StatelessWidget {
  /// A chip labelled [label].
  const CarbonChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.avatar,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The label, usually a [Text].
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onSelected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// An icon before the label.
  final Widget? icon;

  /// Something before the label in place of [icon], 16 wide and high, such as a picture.
  final Widget? avatar;

  /// Its style, over [CarbonThemeData.chipStyle].
  ///
  /// Also uses `mouseCursor`, `backgroundBuilder`, `foregroundBuilder` and `tapTargetSize`.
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
      focusNode: focusNode,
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
            maxWidth: carbonRem(context, 208),
          ),
          child: carbonLayers(
            layered,
            states,
            CarbonChoiceFocus(
              shown: states.contains(WidgetState.focused) && !off,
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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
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

/// Tabs for the sections of a page, such as Notes and Quotes. When they don't fit, they scroll sideways.
///
/// It is one Tab stop; the arrow keys change the tab. Keep the selected one yourself in [value].
///
/// ```dart
/// CarbonTabBar<String>(tabs: const [CarbonSegment(value: 'notes', label: 'Notes'), CarbonSegment(value: 'quotes', label: 'Quotes')], value: tab, onChanged: setTab)
/// ```
///
/// {@category Shell and navigation}
class CarbonTabBar<T> extends StatefulWidget {
  /// A bar with [tabs].
  const CarbonTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, at least two.
  final List<CarbonSegment<T>> tabs;

  /// The value of the selected tab.
  final T value;

  /// Called with the value of the tab that is chosen; null disables the tabs.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.tabStyle]. `side` and `sideColor` are the line under the selected tab.
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and `shadows`. Also uses `mouseCursor`.
  final CarbonStyle? style;

  @override
  State<CarbonTabBar<T>> createState() => _CarbonTabBarState<T>();
}

// How wide [name] is in [style], at the reader's text size.
double _tabWidth(BuildContext context, String name, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: name,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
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
      // A name longer than the whole row ends in an ellipsis; any other
      // shows whole.
      scrollInsets: EdgeInsets.zero,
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
          constraints: carbonConstraints(
            layered,
            minHeight: theme.density.height(
              CarbonMetrics.of(context).tabHeight,
              least: 32,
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
                          child: ConstrainedBox(
                            // As wide as it is chosen, so that choosing one
                            // moves none of the others.
                            constraints: BoxConstraints(
                              minWidth: _tabWidth(
                                context,
                                s.label,
                                theme.textTheme.headingCompact01.merge(
                                  RawStyleOf(
                                    [widget.style, theme.tabStyle],
                                    {...details.states, WidgetState.selected},
                                  ).textStyle,
                                ),
                              ),
                            ),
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
                        ),
                        ..._segmentBadge(s),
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

/// A palette as three small squares with its colours. Put it beside the name of the palette, in a list to choose from;
/// a screen reader doesn't read it.
///
/// ```dart
/// CarbonRadioGroup<RawNamedPalette>(options: palettes, groupValue: palette, labelOf: (p) => p.label, secondaryOf: (p) => CarbonPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
///
/// {@category Forms}
class CarbonPaletteSwatch extends StatelessWidget {
  /// The squares of [palette].
  const CarbonPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// Whether it shows the colours of light or of dark mode; null follows the theme.
  final Brightness? brightness;

  /// The width and height of a square.
  static const double circle = 16;

  /// The size of the three squares with their gaps.
  static const Size size = Size(
    3 * circle + 2 * CarbonSpacing.spacing02,
    circle,
  );

  /// Its style, over [CarbonThemeData.swatchStyle]. `iconSize` is the size of a square.
  ///
  /// Uses only `sideColor`, `side`, `shape`, `borderRadius`, `corners`, `iconSize` and `shadows`.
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
