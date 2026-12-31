# Forms

## `Fluent2Form`

The fields of a form, checked together.

`Fluent2Form(…)`

- `required Widget child`: The fields.
- `VoidCallback? onSubmitted`: Called by `submit` when every field is fine, after each field's `onSaved`.

## `Fluent2TextFormField`

A field with its name, checked by its form.

`Fluent2TextFormField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one with `initialValue`.
- `String? initialValue`: The first text, without a `controller`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `FormFieldValidator<String>? validator`: Returns what is wrong with the text, or null when it is fine.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is submitted and every field is fine.
- `ValueChanged<String>? onChanged`: Called with the text whenever it changes.
- `ValueChanged<String>? onFieldSubmitted`: Called with the text when the user submits it with the keyboard.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks itself before the form is submitted.
- `String? labelText`: The label above it.
- `Widget? label`: Shown instead of `labelText`; see `Fluent2FormField.label`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown instead of `hintText`; see `Fluent2TextField.hint`.
- `String? helperText`: The help text under it.
- `Widget? helper`: Shown instead of `helperText`; see `Fluent2FormField.helper`.
- `bool required = false`: Whether a red asterisk shows that the field is required.
- `Widget? prefixIcon`: An icon at the start.
- `bool password = false`: Whether it hides what is typed, with a button that shows it.
- `bool readOnly = false`: Whether the text can be selected and copied but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The action of the keyboard's enter key.
- `List<TextInputFormatter>? inputFormatters`: Limits or changes what is typed.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The height: 24, 32 or 40.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its box is drawn.

Has to be true: `initialValue == null || controller == null`.

## `Fluent2FormSection`

A titled group of fields.

`Fluent2FormSection(…)`

- `required List<Widget> children`: The fields, in order.
- `Widget? title`: The heading.
- `Widget? description`: A line under the heading.
- `Widget? footnote`: A small line under the last field.

## `Fluent2HoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`Fluent2HoldToConfirm(…)`

- `required String label`: The label, such as "Hold to delete".
- `required RawConfirmCallback? onConfirm`: Called when the user has confirmed; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The text when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before `label`.
- `bool isDestructiveAction = false`: Whether it deletes something, which makes it red.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; when null, the error goes to Flutter's error report.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`
