# Rows and forms

## `RetroDesktopGroupBox`

A frame with a title around controls in a window.

`RetroDesktopGroupBox(…)`

- `required Widget title`: The title, in the line of the frame.
- `required Widget child`: What is in the group.
- `Widget? icon`: The icon before the title.
- `Widget? count`: A number after the title.

## `RetroDesktopFieldset`

Several fields with one title, one help text and one error.

`RetroDesktopFieldset(…)`

- `required List<Widget> children`: The fields.
- `String? labelText`: The title, in the line of the frame.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it must be filled in; there is a mark after the title.
- `bool enabled = true`: Whether it can be used.
- `Axis direction = Axis.vertical`: Whether the fields are below or beside each other.

## `RetroDesktopSwitchRow`

A switch with its label.

`RetroDesktopSwitchRow(…)`

- `required Widget label`: The label.
- `required bool value`: Whether it is on.
- `String? subtitle`: The text below the label.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopCheckRow`

A checkbox with its label.

`RetroDesktopCheckRow(…)`

- `required Widget label`: The label.
- `String? subtitle`: The text below the label.
- `required bool value`: Whether it is checked.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool isError = false`: Whether it is shown as wrong.
- `String? errorText`: The error text below the label; the checkbox is then shown as wrong.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool mixed = false`: Whether it is shown as partly checked, such as "Select all" when only some are.

## `RetroDesktopPopupButton`

A button that shows what is chosen, and opens a list of your own.

`RetroDesktopPopupButton(value, …)`

- `Widget value`: What is chosen.
- `Widget? icon`: The icon before it.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopDateField`

A field for a day.

`RetroDesktopDateField(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `ValueChanged<DateTime>? onChanged`: Called with the chosen day; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while no day is chosen; null says "Choose a date" in the app's language.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText` and before that of the `validator`.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, for a field without a `labelText`.
- `DateTime? firstDate`: The first day that can be chosen; null is 1 January 1900.
- `DateTime? lastDate`: The last day that can be chosen; null is 31 December 2100.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `FormFieldValidator<DateTime>? validator`: Checks the day in a form and returns an error text, or null when it is right.
- `FormFieldSetter<DateTime>? onSaved`: Called with the day when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopList`

Rows below each other, with lines between them.

`RetroDesktopList(…)`

- `required List<Widget> children`: The rows.
- `bool share = false`: Whether the rows share the height of a window that is higher than they need.

## `RetroDesktopListTable`

A list with columns, such as the files of a folder.

`RetroDesktopListTable(…)`

- `required List<RetroDesktopListTableColumn> columns`: The columns.
- `required List<RetroDesktopListTableRow> rows`: The rows.
- `int? total`: How many rows there are in all.
- `int? selected`: The selected row; null for none.
- `ValueChanged<int>? onSelected`: Called with the row that is selected; null doesn't let one select.
- `ValueChanged<int>? onOpen`: Called with the row that is opened: by a second press, by Enter, or on a phone by one press.
- `ValueChanged<int>? onSort`: Called with the column whose title is pressed, to sort by it.
- `bool ascending = false`: Whether the sorted column starts with its least value.
- `String? label`: The name for a screen reader.

Has to be true: `total == null || total >= 0`; `selected == null || selected >= 0`.

## `RetroDesktopTaskRow`

A task with a checkbox and when it is due.

`RetroDesktopTaskRow(…)`

- `required Widget title`: The task.
- `Widget? subtitle`: The text below it.
- `String? overdue`: How late it is, such as "1 day late", on a black label; null if it isn't.
- `Widget? time`: When it is due.
- `String? flexibleTime`: A text for a task without a fixed time, such as "Any time".
- `bool bell = false`: Whether a bell is before `time`, for a reminder.
- `int? priority`: How important it is, from 1 to 3, with 1 the most; null shows nothing.
- `bool value = false`: Whether it is done.
- `bool selected = false`: Whether it is selected.
- `bool isFirst = false`: Whether it has no line above it.
- `ValueChanged<bool>? onChanged`: Called when it is checked or unchecked; null disables the checkbox.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopSections`

What is in a window, with the same space between.

`RetroDesktopSections(…)`

- `required List<Widget> children`: The widgets.
- `double gap = 12`: The space between them.

## `RetroDesktopHoldToConfirm`

A button that is held, for what can't be undone.

`RetroDesktopHoldToConfirm(…)`

- `required String label`: What holding it does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The text while `onConfirm` is working; null says "Working".
- `String? doneLabel`: The text when it is done; null says "Done".
- `Widget? icon`: The icon before the text; null for none.
- `bool isDestructiveAction = false`: Whether it deletes something: a stop sign is before the text.
- `RawConfirmErrorCallback? onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RetroDesktopListTableColumn(label, …)`: A column of a `RetroDesktopListTable`.

- `String label`: Its label.
- `double? width`: Its width; null takes the space that is left.
- `bool sorted = false`: Whether the rows are sorted by it.
- `bool figures = true`: Whether its cells are in the font for numbers.
- `bool end = false`: Whether its cells are aligned at the end, as for amounts.

`RetroDesktopListTableRow(…)`: A row of a `RetroDesktopListTable`.

- `required String title`: The name in the first column.
- `String? subtitle`: The text below the name.
- `Widget icon = const Icon(RetroDesktopGlyphs.fileText)`: The icon before the name.
- `bool selected = false`: Whether the icon has the accent colour, such as for a file that is pinned.
- `List<(String, String?)> cells = const []`: The text of each other column, with an optional smaller one below it.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
