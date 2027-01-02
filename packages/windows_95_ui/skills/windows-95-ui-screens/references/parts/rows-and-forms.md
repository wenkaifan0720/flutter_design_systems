# Rows and forms

## `Win95GroupBox`

A frame with a name around controls.

`Win95GroupBox(…)`

- `Widget? label`: What the controls are for, such as a `Text`.
- `EdgeInsetsGeometry? padding`: The space round `child`; null leaves 12 pixels at the sides and below, and 5 below the label.
- `required Widget child`: The controls.

## `Win95AccessText`

A label with an underlined letter for the Alt key.

`Win95AccessText(data)`

- `String data`: The label, with the `&`.

## `Win95ListBox`

A list to choose one or several rows from, with a scroll bar of its own.

`Win95ListBox<T>(…)`

- `required List<T> items`: The items, from top to bottom.
- `required String Function(T) labelOf`: The text of an item.
- `required Set<T> selected`: The chosen items.
- `required ValueChanged<Set<T>>? onSelected`: Called with the chosen items; null disables the list.
- `bool multiple = false`: Whether several can be chosen, with Ctrl or Shift and a click.
- `ValueChanged<T>? onActivate`: Called for an item with a double click or Enter.
- `bool autofocus = false`: Whether it takes the focus when it first appears, on the chosen item: there it shows what is chosen.
- `String? semanticLabel`: The name for a screen reader.

## `Win95DateField`

A field for a day.

`Win95DateField(…)`

- `required DateTime? value`: The date; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date, or with null when a part of it is cleared; null disables the field.
- `DateTime? firstDate`: The first date that can be chosen; null for the year 1753.
- `DateTime? lastDate`: The last date that can be chosen; null for the year 9999.
- `DateTime? currentDate`: The day with a red ring in the calendar; null for the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter.
- `String? labelText`: The label above it.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Win95Style? calendarStyle`: The style of its calendar, over `Win95ThemeData.calendarStyle`.
- As in `Win95Calendar`: `firstWeekday`, `showWeekNumbers`.

## `Win95HoldToConfirm`

A button that is held, for what can't be undone.

`Win95HoldToConfirm(…)`

- `required String label`: What the button does.
- `required RawConfirmCallback? onConfirm`: Called at the end.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: What it says while the `Future` of `onConfirm` runs.
- `String? doneLabel`: What it says when that is done.
- `bool isDestructiveAction = false`: Whether something is lost by it: it fills in red.
- `RawConfirmErrorCallback? onError`: Called if `onConfirm` throws.
- `FocusNode? focusNode`: The focus of the button.
- `bool autofocus = false`: Whether it takes the focus when it appears.
