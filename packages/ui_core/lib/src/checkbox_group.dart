/// A set of checkboxes that answer one question, headless: which of its
/// options are checked, a parent checkbox that checks them all, and the
/// error of the field round it. The design system draws each checkbox and
/// the fieldset (its legend, help and error) round them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'pressable.dart' show RawButton;

/// One checkbox of a [RawCheckboxGroup].
///
/// {@category Forms & fields}
@immutable
class RawCheckboxGroupItem<T> {
  /// The checkbox for [value]; [RawCheckboxGroup] makes these.
  const RawCheckboxGroupItem({
    required this.value,
    required this.checked,
    required this.enabled,
    required this.onChanged,
  });

  /// The option it checks.
  final T value;

  /// Whether it is checked.
  final bool checked;

  /// Whether it takes a press: the group takes changes
  /// ([RawCheckboxGroup.onChanged]) and the option is enabled
  /// ([RawCheckboxGroup.isEnabled]).
  final bool enabled;

  /// Checks it (true) or unchecks it (false or null), as a checkbox's
  /// `onChanged` takes; null while it is turned off.
  final ValueChanged<bool?>? onChanged;
}

/// What a [RawCheckboxGroup]'s builder draws from.
///
/// {@category Forms & fields}
@immutable
class RawCheckboxGroupDetails<T> {
  /// The group's state; [RawCheckboxGroup] makes it.
  const RawCheckboxGroupDetails({
    required this.items,
    required this.value,
    required this.allChecked,
    required this.onAllChanged,
    required this.enabled,
    required this.isError,
  });

  /// A checkbox per option, in the options' order.
  final List<RawCheckboxGroupItem<T>> items;

  /// The options checked, in the options' order.
  final Set<T> value;

  /// A parent checkbox's state: true while every option is checked, false
  /// while none is, null (mixed) between. Draw a parent ("Select all") from
  /// it as a checkbox's `value` with `tristate`.
  final bool? allChecked;

  /// A parent checkbox's press: checks every enabled option, or unchecks
  /// them once all of them are checked. Options turned off keep their state.
  /// Null while no option takes a press.
  final ValueChanged<bool?>? onAllChanged;

  /// Whether any option takes a press.
  final bool enabled;

  /// Whether the field round the group is in error
  /// ([RawInputDecorator.isErrorOf]): a fieldset whose error marks every box
  /// (its RawInputDecorator's `errorMarksInside` true) draws each
  /// checkbox in error from it, and passes it as `RawButton.isError`. A
  /// fieldset that keeps its error to itself (`errorMarksInside: false`)
  /// leaves it false.
  final bool isError;
}

/// Builds a [RawCheckboxGroup]'s checkboxes from its [group].
///
/// {@category Forms & fields}
typedef RawCheckboxGroupBuilder<T> = Widget Function(
  BuildContext context,
  RawCheckboxGroupDetails<T> group,
);

/// A set of checkboxes over [options], any number checked: a fieldset's
/// "Select all that apply", as Carbon's `CheckboxGroup`, Fluent 2's and
/// the web's `<fieldset>` of checkboxes.
///
/// It keeps which options are checked (uncontrolled from [initialValue], or
/// controlled by [value], a press then only telling [onChanged]) and hands
/// [builder] a checkbox per option, each with its state and its
/// `onChanged`. It draws nothing and lays out nothing: the builder draws
/// each checkbox (a [RawButton] with `checked`, or the design system's own
/// checkbox) where it likes.
///
/// ## A parent checkbox
///
/// [RawCheckboxGroupDetails.allChecked] and
/// [RawCheckboxGroupDetails.onAllChanged] drive a parent ("Select all"): it is
/// checked while every option is, unchecked while none is, and mixed
/// between, as Material's, Carbon's and Fluent 2's guidance draws a parent of
/// nested checkboxes. A press on a mixed or unchecked parent checks every
/// enabled option; on a checked one, unchecks them.
///
/// ## The fieldset
///
/// One label, help and error for the set: put the group in the design
/// system's field, a [RawInputDecorator] with a `labelText` (the legend),
/// `helperText` and `errorText`. Its child holds several controls, so its
/// node names them as a group, says the help and the error as its hint and
/// that it is invalid, and each checkbox keeps its own node, name and state
/// (WAI-ARIA's group of checkboxes). Where the source draws the error on the
/// group alone (each box says for itself whether it is wrong), give the
/// RawInputDecorator `errorMarksInside: false`; where it draws every box in
/// error, leave it true and draw each from [RawCheckboxGroupDetails.isError].
/// Without a field, [semanticLabel] names the group.
///
/// ## Keyboard and screen reader
///
/// Each checkbox is a tab stop, Space toggles it, as WAI-ARIA's checkbox
/// pattern and Material's checkboxes; the arrows do not move between them
/// (that is a radio group's). A screen reader hears each one checked, not
/// checked or mixed (a [RawButton]'s `checked` and `mixed`).
///
/// ```dart
/// RawCheckboxGroup<String>(
///   options: const ['Mail', 'Text'],
///   initialValue: const {'Mail'},
///   onChanged: (checked) {},
///   builder: (context, group) => Column(
///     children: [
///       for (final item in group.items)
///         RawButton(
///           checked: item.checked,
///           onPressed: item.onChanged == null
///               ? null
///               : () => item.onChanged!(!item.checked),
///           semanticLabel: item.value,
///           builder: (context, states, _) => Text(item.value),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawCheckboxGroup<T> extends StatefulWidget {
  /// A group of checkboxes over [options].
  const RawCheckboxGroup({
    super.key,
    required this.options,
    required this.builder,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// Draws the checkboxes.
  final RawCheckboxGroupBuilder<T> builder;

  /// The options checked, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked as a person checks or unchecks one, or all.
  ///
  /// Null turns every checkbox off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option takes a press; null: all do.
  final bool Function(T value)? isEnabled;

  /// What a screen reader calls the group, for a group with no field round
  /// it; null: no node of its own (a field round it names it).
  final String? semanticLabel;

  @override
  State<RawCheckboxGroup<T>> createState() => _RawCheckboxGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<RawCheckboxGroupBuilder<T>>.has('builder', builder),
      )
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
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawCheckboxGroupState<T> extends State<RawCheckboxGroup<T>> {
  late Set<T> _own = {...widget.initialValue};

  Set<T> get _checked => widget.value ?? _own;

  bool _enabled(T option) =>
      widget.onChanged != null && (widget.isEnabled?.call(option) ?? true);

  // The options in [next], in the options' order.
  void _set(Set<T> next) {
    final ordered = {
      for (final option in widget.options)
        if (next.contains(option)) option,
    };
    if (widget.value == null) setState(() => _own = ordered);
    widget.onChanged?.call(ordered);
  }

  @override
  Widget build(BuildContext context) {
    final checked = _checked;
    final value = {
      for (final option in widget.options)
        if (checked.contains(option)) option,
    };
    final items = [
      for (final option in widget.options)
        RawCheckboxGroupItem<T>(
          value: option,
          checked: value.contains(option),
          enabled: _enabled(option),
          onChanged: _enabled(option)
              ? (on) => _set(
                  (on ?? false)
                      ? {...value, option}
                      : ({...value}..remove(option)),
                )
              : null,
        ),
    ];
    final open = [
      for (final item in items)
        if (item.enabled) item.value,
    ];
    final all =
        widget.options.isNotEmpty && widget.options.every(value.contains);
    final details = RawCheckboxGroupDetails<T>(
      items: List.unmodifiable(items),
      value: Set.unmodifiable(value),
      allChecked: all ? true : (value.isEmpty ? false : null),
      onAllChanged: open.isEmpty
          ? null
          // Every enabled option checked: the press unchecks them; else it
          // checks them. Those turned off keep their state.
          : (_) => _set(
              open.every(value.contains)
                  ? ({...value}..removeAll(open))
                  : {...value, ...open},
            ),
      enabled: open.isNotEmpty,
      isError: RawInputDecorator.isErrorOf(context),
    );
    final child = widget.builder(context, details);
    final label = widget.semanticLabel;
    if (label == null) return child;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: child,
    );
  }
}
