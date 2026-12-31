# Tables and forms

## `CarbonTableController`

Holds a CarbonDataTable's rows, its order, its filter and its pages.

`CarbonTableController<R>(…)`

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<CarbonDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `int? pageSize`: The number of rows on a page; null for all rows on one page.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.

## `CarbonField`

A label, a help text and an error text around a control that has none.

`CarbonField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `bool required = false`: Whether an answer is needed: it shows an asterisk after the label.
- `bool enabled = true`: Whether the label and texts look enabled.
- `FocusNode? focusNode`: The focus node of the control, so that pressing the label moves the focus there.
- `bool? mergeSemantics`: Whether a screen reader reads the label and the control as one.
- `Widget? counter`: A text at the end of the label's line, such as "12/100".

## `CarbonSwitchListTile`

A setting in one row with its switch.

`CarbonSwitchListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: Something at the start, such as an icon.
- `CarbonStyle? switchStyle`: The style of the switch, over `CarbonThemeData.switchStyle`, as `CarbonSwitch.style`.

## Its pieces

`CarbonDataColumn<R>(…)`: A column of a `CarbonDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `int flex = 1`: Its share of the width.
