# Rows and forms

## `StudioForm`

The fields of a form, checked together.

`StudioForm(…)`

- `required Widget child`: The fields and what stands round them.
- `VoidCallback? onSubmit`: Called by `submit` when no field has an error, after each field's `onSaved`.

## `StudioTextFormField`

A text field that takes part in a form.

`StudioTextFormField(…)`

- `TextEditingController? controller`: The text; null creates a controller with `initialValue`.
- `String? initialValue`: The text at first, without a `controller`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `FormFieldValidator<String>? validator`: Returns the error for a text, or null when there is none.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is submitted and no field has an error.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onFieldSubmitted`: Called when the text is submitted.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks its text before the form is submitted.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? prefixIcon`: An icon at the start.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected and copied but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `TextInputType? keyboardType`: The keyboard it opens on a phone.
- `TextInputAction? textInputAction`: What the Enter key of a phone's keyboard does.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: Which letters a phone's keyboard makes capitals.
- `List<TextInputFormatter>? inputFormatters`: What can be typed.
- `Iterable<String>? autofillHints`: What autofill can put in.
- `int? maxLines = 1`: The most lines it grows to; null sets no limit.
- `int? minLines`: The least number of lines it is high.

Has to be true: `initialValue == null || controller == null`.

## `StudioFieldset`

Controls that answer one question, under one label.

`StudioFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether an answer is needed, which a screen reader says.
- `bool enabled = true`: Whether it can be used.
- `Axis direction = Axis.vertical`: Whether the controls stand in a column or in a row that wraps.

## `StudioCheckRow`

A box to tick with its words.

`StudioCheckRow(…)`

- `required Widget label`: The label.
- `Widget? note`: A line below `label`; null has none.
- `required bool value`: Whether it is checked.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool isError = false`: Whether it shows an error.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool mixed = false`: Whether it shows a dash instead of `value`, as `StudioCheckbox.mixed`.

## `StudioHoldToConfirm`

A key that sinks as it is held, for what can't be undone.

`StudioHoldToConfirm(…)`

- `required String label`: The text on the button, which says what it does.
- `required RawConfirmCallback? onConfirm`: Called when it has been held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The text when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the text; null shows none.
- `bool isDestructiveAction = false`: Whether it destroys something; its text and lights are then in the danger colour.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
