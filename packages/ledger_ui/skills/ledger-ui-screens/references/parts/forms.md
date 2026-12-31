# Forms

## `LedgerField`

A label and a help text around a control that has none of its own.

`LedgerField(…)`

- `required String labelText`: The label above it.
- `TextEditingController? controller`: The text controller; null creates one.
- `String? hintText`: Shown while it is empty.
- `String? prefix`: A text before what is typed, such as "$".
- `Widget? note`: A text under the field.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `TextInputType? keyboardType`: The kind of keyboard.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? child`: A control in place of the text field.
- `String? value`: A text that can't be changed, in place of the text field.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? errorText`: The error text under it, in place of `note`.

Has to be true: `value == null || (controller == null && child == null)`.

## `LedgerHoldToConfirm`

A button that has to be held, for an action that must not happen by accident.

`LedgerHoldToConfirm(…)`

- `required String label`: What holding it does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The text while it is busy; null says "Working".
- `String? doneLabel`: The text once it is done; null says "Done".
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `RawConfirmErrorCallback? onError`: Called with an error of `onConfirm`; null gives it to Flutter's error report.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
