# Questions

## `CivicErrorSummary`

What has to be put right, over the page's heading.

`CivicErrorSummary(…)`

- `required Widget title`: The title, such as "There is a problem".
- `required List<CivicErrorSummaryItem> errors`: The errors, in the order of the fields.
- `bool autofocus = true`: Whether it takes the focus when it appears and when `submission` or the errors change.
- `Object? submission`: A value that is new each time the form is sent, such as a counter.
- `FocusNode? focusNode`: The focus node; null creates one.

## `CivicFieldset`

Several controls under one question.

`CivicFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `Axis direction = Axis.vertical`: Whether the controls are one below the other or side by side.

## `CivicDateInput`

A date in three boxes.

`CivicDateInput(…)`

- `required String dayLabel`: The label of the day, in the app's language.
- `required String monthLabel`: The label of the month.
- `required String yearLabel`: The label of the year.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label, such as an example.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `Set<CivicDatePart> errorParts = const {}`: The fields that are wrong and get a red border; all of them when empty.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `TextEditingController? dayController`: The controller of the day; null creates one.
- `TextEditingController? monthController`: The controller of the month; null creates one.
- `TextEditingController? yearController`: The controller of the year; null creates one.
- `FocusNode? dayFocusNode`: The focus node of the day; null creates one.
- `FocusNode? monthFocusNode`: The focus node of the month; null creates one.
- `FocusNode? yearFocusNode`: The focus node of the year; null creates one.
- `void Function(CivicDatePart, String)? onChanged`: Called with the field and its text while they change.
- `bool enabled = true`: Whether it can be used.

## `CivicConfirmationPanel`

Says that it is done.

`CivicConfirmationPanel(…)`

- `required Widget title`: What was done, as the heading of the page.
- `Widget? child`: What people need to keep, such as a reference number.

## Its pieces

`CivicDatePart`: `day`, `month`, `year`

`CivicErrorSummaryItem(…)`: An error in a `CivicErrorSummary`.

- `required String text`: The error, in the same words as at the field.
- `required VoidCallback onPressed`: Called when pressed.
- `Uri? url`: An address for the error, such as `Uri(fragment: 'full-name')`, which makes it a link for a screen reader.
