# Rows and forms

## `MacOs9GroupBox`

A frame with a name around controls.

`MacOs9GroupBox(…)`

- `Widget? label`: What the controls are for: a `Text`, or a control that switches them on, such as a `MacOs9Checkbox`.
- `EdgeInsetsGeometry? padding`: The space round `child`, from the label down; null leaves 10 pixels at the sides and below, and 6 below the label.
- `required Widget child`: The controls.

## `MacOs9Defaults`

Has Return and Escape press the buttons of a form.

`MacOs9Defaults(…)`

- `bool isDialog = false`: Whether it is a dialog.
- `required Widget child`: The content of the dialog.

## `MacOs9ListBox`

A list to choose one or several rows from, with a scroll bar of its own.

`MacOs9ListBox<T>(…)`

- `required List<T> items`: The items, from top to bottom.
- `required String Function(T) labelOf`: The text of an item.
- `required Set<T> selected`: The chosen items.
- `required ValueChanged<Set<T>>? onSelected`: Called with the chosen items; null disables the list.
- `bool multiple = false`: Whether several can be chosen, with Shift or Command and a click; outside a Mac it is Ctrl.
- `ValueChanged<T>? onActivate`: Called for an item with a double click or Enter.
- `bool hasFrame = true`: Whether there is a line round it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.

## `MacOs9DateField`

A field for a day.

`MacOs9DateField(…)`

- `required DateTime? value`: The date; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date, or with null when a part of it is cleared; null disables the field.
- `DateTime? firstDate`: The first date that can be chosen; null for the year 1.
- `DateTime? lastDate`: The last date that can be chosen; null for the year 9999.
- `DateTime? currentDate`: The day that the arrows begin with when there is no `value`; null for the device's date.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Return.
- `String? labelText`: The label before it.
- `String? helperText`: What helps to fill it in, in small letters under the field.
- `String? errorText`: What is wrong with the date, in red under the field.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## `MacOs9HoldToConfirm`

A button that is held, for what can't be undone.

`MacOs9HoldToConfirm(…)`

- `required String label`: What the button does.
- `required RawConfirmCallback? onConfirm`: Called at the end.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: What it says while the `Future` of `onConfirm` runs.
- `String? doneLabel`: What it says when that is done.
- `bool isDestructiveAction = false`: Whether something is lost by it: it fills in red.
- `RawConfirmErrorCallback? onError`: Called if `onConfirm` throws.
- `FocusNode? focusNode`: The focus of the button.
- `bool autofocus = false`: Whether it takes the focus when it appears.
