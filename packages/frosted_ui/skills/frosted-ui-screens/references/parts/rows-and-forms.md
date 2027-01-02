# Rows and forms

## `FrostedSettingsGroup`

Settings of one subject in a pane, a line between each two.

`FrostedSettingsGroup(…)`

- `required List<Widget> children`: The rows.
- `Widget? title`: The title.

## `FrostedSwitchRow`

A setting with its switch; the whole row turns it.

`FrostedSwitchRow(…)`

- `required Widget label`: The label.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? note`: The text below the label.
- `bool readOnly = false`: Whether it only shows its value (`FrostedSwitch.readOnly`).
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## `FrostedValueRow`

A setting that opens a page or a sheet; its answer in value, what the setting does in subtitle.

`FrostedValueRow(…)`

- `required Widget title`: The title.
- `required VoidCallback? onPressed`: Called when it is pressed; null for no action.
- `Widget? subtitle`: The text below the title.
- `Widget? value`: The current value, at the end or below the title.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## `FrostedCheckRow`

A checkbox with its words as one row.

`FrostedCheckRow(…)`

- `required Widget label`: The label.
- `required bool? value`: Whether it is checked; null for partly.
- `Widget? note`: The text below the label.
- `ValueChanged<bool?>? onChanged`: Called with the next value; null disables the row.
- `bool enabled = true`: Whether it can be used.
- `bool tristate = false`: Whether a press also goes to partly checked.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `tristate || value != null`.

## `FrostedFormSection`

The fields of a form in a pane, evenly spaced; bare on a sheet.

`FrostedFormSection(…)`

- `required List<Widget> children`: The fields.
- `Widget? title`: The title.
- `bool bare = false`: Whether there is no card.

## `FrostedFormField`

A label, a help text and an error round an input that has none.

`FrostedFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above the control.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? helperText`: The help text below the control.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool required = false`: Whether an answer is needed, which adds a mark to the label.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the control, so that the label can follow it.
- `bool? mergeSemantics`: Whether `child` is one control, to which a screen reader gives the name of the field, or a group whose controls keep names of their own.

## `FrostedTextFormField`

A text field that is checked in Flutter's Form.

`FrostedTextFormField(…)`

- `TextEditingController? controller`: The controller of the text; null uses its own, which starts with the initial value.
- `String? initialValue`: An optional value to initialize the form field to, or null otherwise.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `ValueChanged<String>? onChanged`: Called when the text changes, and with the initial text at a reset.
- `ValueChanged<String>? onFieldSubmitted`: Called with the text at Enter.
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`: Used to enable/disable this form field auto validation and update its error text.
- As in `FrostedTextField`: `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `leading`, `trailing`, `keyboardType`, `textInputAction`, `obscureText`, `autofillHints`, `inputFormatters`, `maxLength`, `minLines`, `maxLines`, `onEditingComplete`, `textDirection`.

Has to be true: `labelText != null || label != null`; `initialValue == null || controller == null`.

## `FrostedDateField`

A day in a form, chosen from a calendar.

`FrostedDateField(…)`

- `String? labelText`: The label above the field, which is also the title of the calendar.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `required DateTime? value`: The day; null shows the hint.
- `required ValueChanged<DateTime>? onChanged`: Called with the selected day; null disables it.
- `DateTime? firstDate`: The first day that can be selected; null for no limit.
- `DateTime? lastDate`: The last day that can be selected; null for no limit.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is selected: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: Today; null uses the clock.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the reader's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `String? hintText`: The hint while no day is selected; null uses "Select a date".
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## `FrostedDateRangeField`

A first and a last day in a form.

`FrostedDateRangeField(…)`

- `String? labelText`: The label above the field, which is also the title of the calendar.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `required RawDateRange? value`: The range; null, or a range without an end, shows the hint.
- `required ValueChanged<RawDateRange>? onChanged`: Called with the selected range, with both ends; null disables it.
- `required DateTime firstDate`: The first day that can be selected.
- `required DateTime lastDate`: The last day that can be selected.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is selected: days, or whole weeks, months, quarters or years.
- `DateTime? currentDate`: Today; null uses the clock.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the reader's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `List<RawNamedDateRange> namedRanges = const []`: The ranges by name in the calendar, as "Last 7 days".
- `String? hintText`: The hint while no range is selected; null uses ui_core's `dateRangePickerHelpText`, "Select range".
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## `FrostedAmountField`

Money typed into a form.

`FrostedAmountField(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? value`: The amount as text, when your app keeps it, as "500.00".
- `ValueChanged<String>? onChanged`: Called when the amount changes.
- `ValueChanged<String>? onSubmitted`: Called with the amount at Enter.
- `VoidCallback? onEditingComplete`: Called at Enter when the field keeps the focus; null for no action.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `List<TextInputFormatter>? inputFormatters`: Change or refuse what is typed; null allows digits and a decimal sign.
- `TextInputType? keyboardType`: The type of the on-screen keyboard; null is for decimal numbers.
- `String hintText = '0'`: The hint in the empty field, after the sign.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? sign = r'$'`: The currency sign before the amount; null for none.
- `String? suffix`: The text after the amount, as "people"; null for none.
- `FrostedAmountFieldSize size = FrostedAmountFieldSize.regular`: Its size.
- `bool centered = false`: Whether the amount is in the middle of the field.
- `bool showLabel = true`: Whether `labelText` is shown above the field.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## `FrostedFieldPair`

Two short fields on one line.

`FrostedFieldPair(first, second)`

- `Widget first`: The field at the start.
- `Widget second`: The field at the end.

## `FrostedFilterChipGroup`

One filter out of a row of chips over a list.

`FrostedFilterChipGroup<T>(…)`

- `required List<FrostedFilterOption<T>> options`: The chips.
- `required T value`: The value of the selected chip.
- `required ValueChanged<T>? onChanged`: Called with the value of the pressed chip; null disables them.
- `String? semanticLabel`: Its name for a screen reader.

## `FrostedChoices`

One of a few short options as chips in a form.

`FrostedChoices<T>(…)`

- `required List<FrostedSelectOption<T>> options`: The options.
- `T? value`: The selected value; null for none.
- `ValueChanged<T>? onChanged`: Called with the value of the pressed chip; null disables them.
- `String? semanticLabel`: Its name for a screen reader.

## `FrostedIconPicker`

One icon out of a grid.

`FrostedIconPicker(…)`

- `required List<FrostedIconChoice> icons`: The icons.
- `required String? value`: The label of the selected icon; null for none.
- `required ValueChanged<String>? onChanged`: Called with the label of the pressed icon; null disables it.
- `String? label`: Its name for a screen reader, shown above it with `labelled`.
- `bool labelled = false`: Whether `label` is shown above it.

## `FrostedPickerRow`

A choice with a mark and two lines that opens a list.

`FrostedPickerRow(…)`

- `required Widget label`: The label above it, as "From".
- `required Widget title`: The name of the choice.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? leading`: The mark before the name.
- `Widget? subtitle`: The text below the name.
- `Widget? trailing`: What is before the arrow, such as a balance.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## `FrostedRowGroup`

Rows without a pane, for a page that is one list.

`FrostedRowGroup(…)`

- `required List<Widget> children`: The rows.
- `bool timeline = false`: Whether a line connects the dates of the rows.
- `bool hairlines = false`: Whether there are thin lines between the rows.

## `FrostedRowEnd`

An amount over a small note at a row's end.

`FrostedRowEnd(…)`

- `required Widget amount`: The amount.
- `Widget? note`: The text below the amount.
- `Widget? noteIcon`: The icon before the note.
- `FrostedTone? noteTone`: What the note means, which gives its colour; null is grey.

## Its pieces

`FrostedAmountFieldSize`: `regular`, `small`

`FrostedFilterOption<T>(value, label)`: A chip of a `FrostedFilterChipGroup`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.

`FrostedIconChoice(icon, label)`: An icon of a `FrostedIconPicker`.

- `Widget icon`: The icon.
- `String label`: Its name for a screen reader, which is also its value.

`FrostedSelectOption<T>(value, label, …)`: An option of a `FrostedSelect`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.
- `Widget? note`: The text at the end of its row.
- `bool enabled = true`: Whether it can be selected.

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RawDateRange(start, end)`: A range of days from `start` to `end`, both included.

- `DateTime start`: The first day.
- `DateTime? end`: The last day; null while only the start is selected.

`RawNamedDateRange(label, rangeOf)`: A range of days with a name, such as "Last 7 days", for `RawNamedDateRanges`.

- `String label`: The name.
- `RawDateRange Function(DateTime, int) rangeOf`: Returns the days, from today and the first day of the week (`DateTime.monday` to `DateTime.sunday`).

`RawNamedDateRange.today(…)`: Today. Without `rangeOf`.

`RawNamedDateRange.yesterday(…)`: Yesterday. Without `rangeOf`.

`RawNamedDateRange.lastDays(…)`: The last `days` days, including today. Also takes `int days`. Without `rangeOf`. Has to be true: `days > 0`.

`RawNamedDateRange.thisWeek(…)`: This whole week. Without `rangeOf`.

`RawNamedDateRange.lastWeek(…)`: The whole week before this one. Without `rangeOf`.

`RawNamedDateRange.thisMonth(…)`: This whole month. Without `rangeOf`.

`RawNamedDateRange.lastMonth(…)`: The whole month before this one. Without `rangeOf`.

`RawNamedDateRange.thisQuarter(…)`: This whole quarter, such as January to March. Without `rangeOf`.

`RawNamedDateRange.lastQuarter(…)`: The whole quarter before this one. Without `rangeOf`.

`RawNamedDateRange.thisYear(…)`: This whole year. Without `rangeOf`.

`RawNamedDateRange.lastYear(…)`: The whole year before this one. Without `rangeOf`.
