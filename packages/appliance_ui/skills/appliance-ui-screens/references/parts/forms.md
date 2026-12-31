# Forms

## `ApplianceForm`

The fields of a form, checked together.

`ApplianceForm(…)`

- `required Widget child`: The widgets with the fields.
- `VoidCallback? onSubmitted`: Called by `submit` when no field has an error, after each field's `onSaved`.

## `ApplianceTextFormField`

A text field that is checked in a form.

`ApplianceTextFormField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one with `initialValue`.
- `String? initialValue`: The text at first, without a `controller`.
- `FocusNode? focusNode`: The focus node, which gets the focus when this is the first field with an error; null creates one.
- `FormFieldValidator<String>? validator`: Returns the error text for the text, or null when it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is submitted without errors.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onFieldSubmitted`: Called with the text when the user presses Enter.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field is checked before the form is submitted.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty, as an example of the format.
- `String? suggestion`: The whole text that the user may want to type, which stands fainter after the cursor.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? leading`: A widget at the start, as an icon.
- `Widget? trailing`: A widget at the end, as a unit.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: What the Enter key of the keyboard does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Whether the keyboard begins words or sentences with a capital.
- `bool obscureText = false`: Whether the text is hidden, as a password.
- `Iterable<String>? autofillHints`: What the platform can fill in.
- `List<TextInputFormatter>? inputFormatters`: Formatters for the text, as in `TextField`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines; null has no limit.
- `int? minLines`: The least number of lines.

Has to be true: `initialValue == null || controller == null`.

## `ApplianceRadioGroup`

One of a few options, each with its words.

`ApplianceRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? value`: The chosen option; null when none is.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the option the user chose; null disables the group.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds the label of an option in place of the text of `labelOf`, for its states.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `Widget? Function(T)? secondaryOf`: A widget after the label of an option, as the colours of a palette; null for none.
- `Axis direction = Axis.vertical`: Whether the options stand in a column or a row.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node of the chosen option, or of the first one when none is; null creates one.
- `String? errorText`: The error text under it.

## `ApplianceHoldToConfirm`

A key that has to be held, for a step that should not happen by accident.

`ApplianceHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The label when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something; the label and the lights are then in the danger colour.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
