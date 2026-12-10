import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../fieldset/fieldset.dart';
import 'checkbox.dart';

/// A question answered by ticking any of [options]: a [CivicFieldset]
/// (its [labelText] the legend, [helperText] how to answer, [errorText]
/// what to fix) holding a [CivicCheckbox] per option, on Civic's option card
/// in an app. The set's value is one [Set].
///
/// Each box is its own Tab stop and Space ticks it. The legend names the
/// group to a screen reader and its error (else its help) is the group's
/// hint; in error the group is invalid and stands on the error rule, as
/// GOV.UK's checkboxes do, and the boxes don't each say they are wrong.
/// [selectAllLabel] adds a box over the options that ticks or clears them
/// all, showing the bar while only some are ticked.
///
/// ```dart
/// CivicCheckboxGroup<String>(
///   labelText: 'How would you like to be contacted?',
///   helperText: 'Select all that apply.',
///   options: const ['Email', 'Phone', 'Text message'],
///   labelOf: (option) => option,
///   value: contact,
///   onChanged: (next) => setState(() => contact = next),
/// )
/// ```
class CivicCheckboxGroup<T> extends StatelessWidget {
  /// A box per one of [options], under one question.
  const CivicCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.helperOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isPageHeading = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its box.
  final String Function(T value) labelOf;

  /// A hint under an option's words (GOV.UK's checkbox hint); null, or a
  /// null return, shows none.
  final String? Function(T value)? helperOf;

  /// The ticked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options ticked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the ticked options after a press; null turns the boxes
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under [selectAllLabel]'s box.
  final bool Function(T value)? isEnabled;

  /// The question: the group's name.
  final String? labelText;

  /// How to answer.
  final String? helperText;

  /// What to fix; null while the answers are fine.
  final String? errorText;

  /// Whether the legend is the page's heading.
  final bool isPageHeading;

  /// The words of a box over the options that ticks or clears them all;
  /// null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along it, wrapping.
  final Axis direction;

  /// Overrides for the fieldset's look ([CivicFieldset.style]).
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawCheckboxGroup<T>(
    options: options,
    value: value,
    initialValue: initialValue,
    onChanged: onChanged,
    isEnabled: isEnabled,
    builder: (context, group) => CivicFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      isPageHeading: isPageHeading,
      direction: direction,
      style: style,
      children: [
        if (selectAllLabel case final all?)
          CivicCheckbox(
            value: group.allChecked,
            tristate: true,
            onChanged: group.onAllChanged,
            labelText: all,
          ),
        for (final item in group.items)
          CivicCheckbox(
            key: ObjectKey(item.value),
            value: item.checked,
            onChanged: item.onChanged,
            labelText: labelOf(item.value),
            helperText: helperOf?.call(item.value),
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      );
  }
}
