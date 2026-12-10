/// A clock time: the date picker in its time mode.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import 'date_picker.dart';

/// A clock time — a reminder, an opening hour, a quiet-hours end: the
/// [MinimalDatePicker] in its time mode. `compact` (the default) is a form
/// row whose mono value opens two scrolling columns, hours and minutes, in
/// a popover; on a phone-wide window (under [MinimalLayout.compact]), or with
/// [confirmSelection], in a sheet that commits on Done;
/// `wheel` stands the columns on the page. Minimal prints the 24-hour clock
/// unless [use24HourFormat] is false.
///
/// The time is a [DateTime]'s hour and minute, as [MinimalDatePicker]'s time
/// mode takes it: a change keeps [value]'s date and sets its clock.
///
/// ```dart
/// MinimalTimePicker(labelText: 'Remind me at', value: remindAt, onChanged: (v) => setState(() => remindAt = v))
/// ```
class MinimalTimePicker extends StatelessWidget {
  /// A picker of a time of day, showing [value].
  const MinimalTimePicker({
    super.key,
    required this.labelText,
    required this.value,
    this.onChanged,
    this.wheel = false,
    this.use24HourFormat = true,
    this.confirmSelection = false,
    this.icon,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// What it picks.
  final String labelText;

  /// The time it shows: its hour and minute.
  final DateTime value;

  /// Called with [value]'s date at the chosen hour and minute; null disables
  /// the picker.
  final ValueChanged<DateTime>? onChanged;

  /// Stand the hour and minute columns on the page rather than a row that
  /// opens them.
  final bool wheel;

  /// Whether it prints the 24-hour clock.
  final bool use24HourFormat;

  /// Raise the columns in a sheet that commits only on Done at every width;
  /// under [MinimalLayout.compact] they always open in it.
  final bool confirmSelection;

  /// A glyph before the row's label.
  final Widget? icon;

  /// The value's style, handed to its [MinimalDatePicker] (over
  /// `components.datePicker`): the value pill's surface, border, outline, lift,
  /// space, size, colour and text style, the row's glyph and the press target.
  final MinimalStyle? style;

  /// What is wrong, under the picker in the destructive colour, as
  /// [MinimalDatePicker.errorText] prints it.
  final String? errorText;

  /// Whether the time is wrong with no message of its own, as
  /// [MinimalDatePicker.invalid].
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MinimalDatePicker(
      labelText: labelText,
      value: value,
      mode: MinimalDatePickerMode.time,
      presentation: wheel
          ? MinimalDatePickerPresentation.wheel
          : MinimalDatePickerPresentation.compact,
      use24HourFormat: use24HourFormat,
      confirmSelection: confirmSelection,
      icon: icon,
      style: style,
      errorText: errorText,
      invalid: invalid,
      onChanged: change == null
          ? null
          : (d) => change(
              DateTime(value.year, value.month, value.day, d.hour, d.minute),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('wheel', value: wheel, ifTrue: 'wheel'))
      ..add(
        FlagProperty(
          'use24HourFormat',
          value: use24HourFormat,
          ifFalse: 'use24HourFormat: false',
        ),
      )
      ..add(
        FlagProperty(
          'confirmSelection',
          value: confirmSelection,
          ifTrue: 'confirmSelection',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
