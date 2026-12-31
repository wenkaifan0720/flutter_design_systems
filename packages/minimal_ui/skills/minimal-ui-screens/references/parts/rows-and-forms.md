# Rows and forms

## `MinimalForm`

The fields of a form, checked together when it is sent.

`MinimalForm(…)`

- `required Widget child`: The fields, in any layout.
- `VoidCallback? onSubmitted`: Called by `submit` when every field is right, after each field's `onSaved`.

## `MinimalTextFormField`

A text field that is checked in a MinimalForm.

`MinimalTextFormField(…)`

- `TextEditingController? controller`: The text; null creates a controller that starts with `initialValue`.
- `String? initialValue`: The first text, when there is no `controller`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `FormFieldValidator<String>? validator`: Returns the error text, or null when the text is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is submitted and every field is right.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onFieldSubmitted`: Called when the keyboard's action button is pressed.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks its text by itself.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `bool required = false`: Whether it has to be filled in: it shows an asterisk after the label.
- `Widget? icon`: An icon at the start.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `int maxLines = 1`: The most lines it grows to.
- `int? minLines`: The fewest lines it shows; `maxLines` when null.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool mono = false`: Whether the text is in Geist Mono, for a number, an id or a time.
- `Widget? suffix`: Something at the end, such as a unit.
- `bool clearable = false`: Whether it has a clear button while it holds text.

Has to be true: `initialValue == null || controller == null`.

## `MinimalFormSection`

Form rows under a small heading and a line, without a card.

`MinimalFormSection(…)`

- `String? title`: The heading, shown in capitals.
- `Widget? footer`: A note below the rows.
- `required List<Widget> children`: The rows.

## `MinimalFormRow`

A setting or a form row: a label with its control at the end.

`MinimalFormRow(…)`

- `required Widget label`: The label.
- `Widget? trailing`: Something at the end: a value, a switch or a button.
- `VoidCallback? onPressed`: Called when pressed; null for a row that opens nothing.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `MinimalInputRow`

A text field inside a row of a form.

`MinimalInputRow(…)`

- `required String labelText`: The label.
- `TextEditingController? controller`: The text; null creates a controller.
- `String? hintText`: Shown while it is empty.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `int maxLines = 1`: How many lines it shows.
- `bool mono = false`: Whether the text is in Geist Mono, for a number, an id or a time.
- `Widget? icon`: An icon before the label.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `MinimalSelectionGroup`

One choice out of a few, as rows with a line between them.

`MinimalSelectionGroup<T>(…)`

- `required T? value`: The value of the chosen row; null when there is none.
- `required ValueChanged<T>? onChanged`: Called with the value of the row pressed; null disables all of them.
- `required List<MinimalChoiceRow<T>> children`: The rows.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The side padding of the rows; the lines still reach the edges.

## `MinimalChoiceRow`

One option of a MinimalSelectionGroup.

`MinimalChoiceRow<T>(…)`

- `required T value`: Its value; the row is chosen when the group has the same.
- `required Widget title`: The title.
- `Widget? subtitle`: A second line.
- `Widget? leading`: Something at the start: an icon or an avatar.
- `Widget? content`: Your own content in place of `title` and `subtitle`; a screen reader still reads `title`.
- `bool enabled = true`: Whether it can be chosen.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `MinimalPropertyBar`

The properties of a new thing (due, priority, project) as small buttons in a row.

`MinimalPropertyBar(…)`

- `required List<MinimalPropertyPill> pills`: The buttons.

## `MinimalPropertyPill`

One property of a MinimalPropertyBar.

`MinimalPropertyPill(…)`

- `required Widget icon`: The icon.
- `required String label`: The value, or the property's name while it has none.
- `String? name`: The property's name for a screen reader, once it has a value.
- `bool hasValue = false`: Whether `label` is a value; otherwise it is grey.
- `bool mono = false`: Whether `label` is in Geist Mono, for a number, an id or a time.
- `VoidCallback? onPressed`: Called when pressed.
- `List<MinimalMenuItem>? items`: The values to choose from, in a menu.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `onPressed == null || items == null`.

## `MinimalFilterBar`

The filters above a list, in one row.

`MinimalFilterBar(…)`

- `required List<Widget> children`: The filters, usually `MinimalFilter`s.
- `Widget? trailing`: Something at the end that doesn't scroll, such as a button to sort.
- `bool divider = true`: Whether it has a line below.
- `EdgeInsetsDirectional? padding`: The padding; null uses the style's, or `defaultPadding`.

## `MinimalMetaRow`

Small facts about one thing, on one line.

`MinimalMetaRow(…)`

- `required Widget middle`: The text in the middle.
- `Widget? leading`: Something short at the start.
- `double? leadingWidth`: The least width of `leading`, so that the texts of several lines start at the same place; null uses its own width.
- `Widget? trailing`: Something short at the end.
- `double spacing = MinimalSpacing.s8`: The gap between two texts.

## Its pieces

`MinimalMenuItem(label, …)`: An item of a `MinimalMenu`.

- `String label`: The label.
- `Widget? labelWidget`: Something to show in place of `label`, which a screen reader still reads.
- `VoidCallback? onPressed`: Called when it is chosen, after the menu has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool selected = false`: Whether it is the chosen one, in a menu to choose from.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool startsGroup = false`: Whether it starts a new group, with a line above it.
- `MenuSerializableShortcut? shortcut`: Its shortcut, shown at the end.
