# Rows and forms

## `StreamlineField`

Any control with its label over it and its help or error under it.

`StreamlineField(…)`

- `required String label`: The label above the control, in capitals.
- `required Widget child`: The control.
- `String? helperText`: A message below, when there is no `errorText`.
- `String? errorText`: The error text below, shown instead of `helperText`.
- `bool enabled = true`: Whether the control can be used.
- `bool group = false`: Whether `child` holds several controls with names of their own.

## `StreamlineDateField`

A day typed in a form.

`StreamlineDateField(…)`

- `required DateTime? value`: The date.
- `required ValueChanged<DateTime?>? onChanged`: Called with each new date, or with null when it is cleared; null disables the field.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## `StreamlineTimeField`

A time typed in its parts.

`StreamlineTimeField(…)`

- `required StreamlineTimeOfDay? value`: The time.
- `required ValueChanged<StreamlineTimeOfDay?>? onChanged`: Called with each new time, or with null when it is cleared; null disables the field.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool showSeconds = false`: Whether it has seconds.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## `StreamlineTagInput`

A field that gathers words as tags.

`StreamlineTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags.
- `Iterable<T> options = const []`: The options it suggests.
- `String Function(T) displayStringForOption`: The text of a tag.
- `T? Function(String)? onCreate`: Makes a tag from typed text; null allows only `options`.
- `int? maxTags`: The most tags; null sets no limit.
- `List<String> separators = const [',']`: The characters that make a tag, besides Enter.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The label above it.
- `String? hintText`: Shown while it has no tags.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.

## `StreamlineHoldToConfirm`

A key held down until it is lit through, for what can't be undone.

`StreamlineHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it has been held for `duration`; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long to hold it.
- `String? workingLabel`: The label while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The label when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `RawConfirmErrorCallback? onError`: Called with the error of `onConfirm`; null reports it as Flutter's errors are.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
