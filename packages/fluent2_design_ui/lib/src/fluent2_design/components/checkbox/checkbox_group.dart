import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../field/field.dart';
import 'checkbox.dart';

/// Fluent 2's checkboxes for one question, in a [Fluent2FormField]: its
/// [labelText] over a [Fluent2Checkbox] per one of [options], the
/// validation line ([errorText]) and the [helperText] under them. The set's
/// value is one [Set]. [selectAllLabel] adds Fluent's parent checkbox over
/// the options, mixed while only some are checked, the options 24 in under
/// it. [direction] [Axis.horizontal] lays the boxes along a row (Fluent's
/// horizontal layout), wrapping.
///
/// Each box is its own Tab stop and Space checks it. The label names the
/// group to a screen reader and the error (else the help) is its hint; in
/// error the group and each box are invalid, as Fluent's Field marks its
/// control.
///
/// ```dart
/// Fluent2CheckboxGroup<String>(labelText: 'Notify me about', options: const ['Mentions', 'Replies'], labelOf: (v) => v, value: notify, onChanged: (next) => setState(() => notify = next))
/// ```
class Fluent2CheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per one of [options], under one label.
  const Fluent2CheckboxGroup({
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
  });

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its box.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null turns the boxes
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the parent's press.
  final bool Function(T value)? isEnabled;

  /// The field's label: the question the boxes answer.
  final String? labelText;

  /// A hint under the boxes.
  final String? helperText;

  /// What to fix (Fluent's error `validationMessage`); null while the answer
  /// is fine.
  final String? errorText;

  /// Whether an answer is needed (a red asterisk follows the label).
  final bool required;

  /// The words of a parent checkbox over the options that checks or clears
  /// them all; null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along a row.
  final Axis direction;

  @override
  Widget build(BuildContext context) => Fluent2FormField(
    labelText: labelText,
    helperText: helperText,
    validationMessage: errorText,
    required: required,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      builder: (context, group) {
        final boxes = [
          for (final item in group.items)
            Fluent2Checkbox(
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
                children: boxes,
              )
            : Wrap(spacing: Fluent2Spacing.s, children: boxes);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Fluent2Checkbox(
              value: group.allChecked,
              onChanged: group.onAllChanged,
              label: Text(all),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: Fluent2Spacing.xxl,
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
      );
  }
}
