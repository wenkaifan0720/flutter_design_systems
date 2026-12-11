/// Expressive's fieldset and checkbox group.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../spacing.dart';
import 'form.dart';
import 'selection.dart';
import '../parts/state_bleed.dart';

/// Controls that answer one question together, set as an
/// [ExpressiveFormField] sets one: the [labelText] (the legend) over them in
/// `labelLarge`, the [children] down a column (or along a row,
/// [direction]), and under them the [helperText] in `bodySmall`, or in its
/// place the [errorText] in `error`.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error turns every control inside to its
/// error colours. Built on ui_core's RawInputDecorator.
///
/// ```dart
/// ExpressiveFieldset(labelText: 'Notify me', children: [ExpressiveSwitchRow(label: const Text('Messages'), value: messages, onChanged: setMessages, contentPadding: EdgeInsets.zero)])
/// ```
class ExpressiveFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const ExpressiveFieldset({
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
    super.key,
  });

  /// The controls.
  final List<Widget> children;

  /// The legend: what the controls answer.
  final String? labelText;

  /// A line of help under the controls.
  final String? helperText;

  /// What is wrong with the set, in the help's place, or null.
  final String? errorText;

  /// Whether an answer is required: an asterisk after the legend.
  final bool required;

  /// Whether the controls take input.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) => ExpressiveFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: ExpressiveSpacing.s16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
  );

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

/// Checkboxes that answer one question, any number of them checked, in an
/// [ExpressiveFieldset]: an [ExpressiveCheckboxRow] per option (the whole
/// row the touch target), the legend ([labelText]) over them and the help
/// or error under them. With [selectAllLabel], a parent row heads the set,
/// the options indented under it: checked while every option is, clear
/// while none is, and indeterminate between; a press checks every option
/// that takes one, or clears them once all are checked.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every row off ([isEnabled] turns off one). Each
/// row is a tab stop and Space checks it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// ExpressiveCheckboxGroup<String>(labelText: 'Toppings', options: const ['Basil', 'Olives'], labelOf: (o) => o, value: toppings, onChanged: setToppings)
/// ```
class ExpressiveCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox row per option in [options], in a fieldset.
  const ExpressiveCheckboxGroup({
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
    super.key,
  });

  /// The options, in order.
  final List<T> options;

  /// The words on an option's row.
  final String Function(T option) labelOf;

  /// The options checked, the page's; null keeps them here, from
  /// [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every row
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the rows answer.
  final String? labelText;

  /// A line of help under the rows.
  final String? helperText;

  /// What is wrong with the set, or null: every box takes its error
  /// colours.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent row over the options ("Select all"); null: none.
  final String? selectAllLabel;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  // A list item's 16 dp padding round each line's box and words; the line's
  // state layer reaches that far past the column's keyline, the box and the
  // words staying on it.
  static const double _bleed = ExpressiveSpacing.s16;
  static const EdgeInsets _row = EdgeInsets.symmetric(horizontal: _bleed);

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
        final rows = [
          for (final item in group.items)
            StateBleed(
              by: _bleed,
              child: ExpressiveCheckboxRow(
                label: Text(labelOf(item.value)),
                value: item.checked,
                isError: group.isError,
                contentPadding: _row,
                onChanged: switch (item.onChanged) {
                  final change? => (next) => change(next),
                  null => null,
                },
              ),
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: ExpressiveSpacing.s16, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StateBleed(
              by: _bleed,
              child: ExpressiveCheckboxRow(
                label: Text(all),
                value: group.allChecked,
                tristate: true,
                isError: group.isError,
                contentPadding: _row,
                onChanged: switch (group.onAllChanged) {
                  final change? => (next) => change(next),
                  null => null,
                },
              ),
            ),
            // The options under the parent, their boxes under its label.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ExpressiveSpacing.s40,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return ExpressiveFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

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
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
