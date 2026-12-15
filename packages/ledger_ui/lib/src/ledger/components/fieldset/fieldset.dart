/// A fieldset: one legend, help and error for a set of controls, in
/// Ledger's hand; and a checkbox group in one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../checkbox/checkbox.dart';

/// Controls that answer one question together, set as a form's field is:
/// the [labelText] (the legend) in the small capitals over them, the
/// [children] down the page (or along it, [direction]), and under them the
/// [helperText], or in its place the [errorText] in the danger ink.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error marks every control inside in the
/// danger ink. Built on ui_core's RawInputDecorator.
///
/// ```dart
/// LedgerFieldset(labelText: 'Notify me', children: [LedgerSwitch(value: email, onChanged: setEmail, semanticLabel: 'By email')])
/// ```
class LedgerFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const LedgerFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  /// The controls.
  final List<Widget> children;

  /// The legend: what the controls answer.
  final String? labelText;

  /// A note under the controls.
  final String? helperText;

  /// What is wrong with the set, in the note's place, or null.
  final String? errorText;

  /// Whether an answer is required: a `*` after the legend, and a screen
  /// reader says so.
  final bool required;

  /// Whether the controls are on.
  final bool enabled;

  /// Down the page (the default) or along it, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: LedgerSpacing.s24,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    final note = t.bodySmall.sized(12).line(16);
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final legend = parts.labelText;
        return Padding(
          padding: const EdgeInsets.only(top: LedgerSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s4,
            children: [
              if (legend != null)
                // The group's name is the legend; it is not read twice.
                ExcludeSemantics(
                  child: Text(
                    '${upperCaseFor(legend, Localizations.maybeLocaleOf(context))}${parts.required ? ' *' : ''}',
                    style: t.label.colored(
                      parts.enabled ? t.textSecondary : t.textTertiary,
                    ),
                  ),
                ),
              parts.control,
              if (parts.isError && parts.error != null)
                DefaultTextStyle(
                  style: note.colored(t.over),
                  child: parts.error!,
                )
              else if (parts.helper case final help?)
                DefaultTextStyle(style: note, child: help),
            ],
          ),
        );
      },
      child: set,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}

/// Checkboxes that answer one question, any number of them checked, in a
/// [LedgerFieldset]: a [LedgerCheckbox] line per option, the legend
/// ([labelText]) in the small capitals over them and the help or error
/// under them. With [selectAllLabel], a parent line heads the set, the
/// options indented under it by its box: checked while every option is,
/// clear while none is, and mixed (a dash) between; a press checks every
/// option that takes one, or clears them once all are checked.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every box off ([isEnabled] turns off one). Each
/// box is a tab stop and Space checks it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// LedgerCheckboxGroup<String>(labelText: 'Statements', options: const ['Monthly', 'Yearly'], labelOf: (o) => o, value: statements, onChanged: setStatements)
/// ```
class LedgerCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox line per option in [options], in a fieldset.
  const LedgerCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.isEnabled,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// The words on an option's line.
  final String Function(T option) labelOf;

  /// The options checked, the page's; null keeps them here, from
  /// [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every box
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the boxes answer.
  final String? labelText;

  /// A note under the boxes.
  final String? helperText;

  /// What is wrong with the set, or null: every box is ruled in the danger
  /// ink.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent line over the options ("All"); null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along it, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    final group = RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legend ? null : semanticLabel,
      builder: (context, group) {
        final all = selectAllLabel;
        final boxes = [
          for (final item in group.items)
            LedgerCheckbox(
              value: item.checked,
              label: Text(labelOf(item.value)),
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: boxes,
              )
            : Wrap(spacing: LedgerSpacing.s24, children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LedgerCheckbox(
              value: group.allChecked,
              tristate: true,
              label: Text(all),
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent's words: its box and gap in.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: _box + LedgerSpacing.s12,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return LedgerFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

  // A checkbox's box.
  static const double _box = 20;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<String Function(T)>.has('labelOf', labelOf))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(ObjectFlagProperty<bool Function(T)>.has('isEnabled', isEnabled))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}
