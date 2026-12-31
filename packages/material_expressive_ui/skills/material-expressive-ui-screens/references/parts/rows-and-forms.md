# Rows and forms

## `ExpressiveChoiceGroup`

Large tiles to choose from, one or several.

`ExpressiveChoiceGroup<T>.single(…)`

- `required List<ExpressiveChoiceOption<T>> options`: The options, in order.
- `required T? value`: `value` is the selected option; null for none.
- `required ValueChanged<T> onChanged`: It calls `onChanged` on every tap, also on the selected option.
- `String? semanticLabel`: The name for a screen reader.

`ExpressiveChoiceGroup<T>.multi(…)`: A group in which several options can be selected. Also takes `required Set<T> values`. Without `value`.

## `ExpressiveChipRow`

Chips that flow onto more lines.

`ExpressiveChipRow(…)`

- `required List<Widget> children`: The chips.
- `bool scrollable = false`: Whether it is one line that scrolls to the side.
- `EdgeInsetsGeometry? padding`: The space around the chips when it scrolls.

## `ExpressiveHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`ExpressiveHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ExpressiveChoiceOption<T>(…)`: One option of an `ExpressiveChoiceGroup`.

- `required T value`: The value it stands for.
- `required Widget title`: The title.
- `Widget? icon`: An icon before the title.
- `Widget? supportingText`: A text below the title.
- `bool enabled = true`: Whether it can be selected.
