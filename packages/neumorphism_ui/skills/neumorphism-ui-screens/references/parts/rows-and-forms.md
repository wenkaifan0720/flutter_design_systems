# Rows and forms

## `NeumorphicTextFormField`

A text field that is checked in a form.

`NeumorphicTextFormField(…)`

- `required String labelText`: `labelText` is the label above it.
- `TextEditingController? controller`: The text; null creates a controller with the initial value.
- `String? initialValue`: An optional value to initialize the form field to, or null otherwise.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `ValueChanged<String>? onChanged`: Called as the text changes, also when the form is reset.
- `ValueChanged<String>? onFieldSubmitted`: Called with the text at Enter.
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`: Used to enable/disable this form field auto validation and update its error text.
- As in `NeumorphicTextField`: `hintText`, `helperText`, `leading`, `trailing`, `keyboardType`, `textInputAction`, `obscureText`, `autofillHints`, `inputFormatters`, `maxLength`, `maxLines`, `onEditingComplete`.

Has to be true: `initialValue == null || controller == null`.

## `NeumorphicFormGroup`

Any control with its label over it and its help under it.

`NeumorphicFormGroup(…)`

- `required String labelText`: The label above it.
- `String? helperText`: The help text under it.
- `required Widget child`: The control.

## `NeumorphicFieldset`

Controls that answer one question together.

`NeumorphicFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether an answer is needed.
- `bool enabled = true`: Whether it can be used.
- `Axis direction = Axis.vertical`: Whether the controls are in a column or in a row that wraps.

## `NeumorphicSwitchRow`

A setting with its switch.

`NeumorphicSwitchRow(…)`

- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required Widget label`: The label.
- `Widget? subtitle`: The text below the label.
- `required bool value`: Whether it is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? leading`: A widget before the label, such as an icon.

`NeumorphicSwitchRow.check(…)`: The same row with a checkbox at its end in place of the switch.

## `NeumorphicDateField`

A day in a form.

`NeumorphicDateField(…)`

- `required String labelText`: The label above it.
- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Called with the chosen day; null disables it.
- `DateTime? firstDate`: The first day that can be chosen; null is 1 January 1900.
- `DateTime? lastDate`: The last day that can be chosen; null is 31 December 2100.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `String? hintText`: Shown while no day is chosen; null says "Choose a date" in the user's language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `NeumorphicChoices`

One of a few options as tiles.

`NeumorphicChoices(…)`

- `required List<NeumorphicChoice> options`: The options, in order.
- `String? value`: The value of the chosen option; null for none.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.

## `NeumorphicList`

Rows with a crease between them, on a slab or a card.

`NeumorphicList(…)`

- `required List<Widget> children`: The rows.

## `NeumorphicKvRow`

A label and its value on one line.

`NeumorphicKvRow(…)`

- `required Widget label`: The label.
- `required Widget value`: The value, usually a `Text`.
- `bool isFirst = false`: Whether it has no line above it.
- `bool live = false`: Whether the value is for something that is on, so that it has the accent colour.

## `NeumorphicTotalRow`

A list's last line: what it adds up to.

`NeumorphicTotalRow(…)`

- `required Widget label`: The label.
- `required Widget value`: The total, usually a `Text`.

## `NeumorphicTodoRow`

A thing to do: a round check and its text.

`NeumorphicTodoRow(…)`

- `required Widget title`: The title.
- `Widget? note`: A second text below the title.
- `bool value = false`: Whether the task is done.
- `bool live = false`: Whether it is due now.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool isFirst = false`: Whether it has no line above it.

## `NeumorphicStepRow`

One timed step of a list.

`NeumorphicStepRow(…)`

- `required Widget time`: The time, usually a `Text`.
- `required Widget title`: The title.
- `Widget? value`: A value at the end, usually a `Text`.
- `NeumorphicStepStatus state = NeumorphicStepStatus.past`: Whether the step is over, going on or still to come.
- `bool isFirst = false`: Whether it has no line above it.

## `NeumorphicHoldToConfirm`

A key that goes in and fills while it is held, for what can't be undone.

`NeumorphicHoldToConfirm(…)`

- `required String label`: The text on the button, which says what it does.
- `required RawConfirmCallback? onConfirm`: Called when it has been held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The text when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the text; null shows none, or a warning with `isDestructiveAction`.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`NeumorphicChoice(…)`: An option of `NeumorphicChoices`.

- `required Widget label`: Its label.
- `Widget? note`: A second text below the label.

`NeumorphicStepStatus`: `past`, `live`, `next`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`
