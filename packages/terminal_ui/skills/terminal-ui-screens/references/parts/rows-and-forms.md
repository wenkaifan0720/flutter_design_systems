# Rows and forms

## `TermFieldset`

Controls that belong together, under one label.

`TermFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The label above them.
- `String? helperText`: The help text under them.
- `String? errorText`: The error text under them, in place of `helperText`.
- `bool required = false`: Whether an answer is needed.
- `bool enabled = true`: Whether they can be used.
- `Axis direction = Axis.vertical`: Whether they are below each other or side by side.

## `TermTimeField`

A field to type a time.

`TermTimeField(…)`

- `required TermTime? value`: The time; null for none.
- `required ValueChanged<TermTime>? onChanged`: Called with every correct time; null disables it.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `int step = 15`: How many minutes the up and down keys change it by.
- `String? errorText`: The error text under it.

## `TermHoldToConfirm`

A button that has to be held, for what can't be undone.

`TermHoldToConfirm(…)`

- `required String label`: What holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` runs; null takes one in the app's language.
- `String? doneLabel`: The label when it is done; null takes one in the app's language.
- `Widget? icon`: The icon before the label; null shows none, or a "✗" if `isDestructiveAction` is true.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`TermTime(…)`: A time of the day, for a `TermTimeField`.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.
