# Over the page

## `showMinimalDialog`

Opens a dialog and waits for its answer.

`showMinimalDialog<T>(context, …)` gives `Future<T?>`: Opens the dialog that `builder` returns and waits for its answer; null when it was closed without one.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Set `isAlert` for a question that needs an answer: a tap outside then doesn't close it.
- `bool? barrierDismissible`: `barrierDismissible` decides that by itself.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## `MinimalComposer`

The field a message is written in, growing line by line.

`MinimalComposer(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `String? hintText`: Shown while it is empty; `MinimalLocalizations.composerHint` when null.
- `ValueChanged<String>? onSend`: Called with the text when it is sent; null disables the send button.
- `bool sendOnEnter = true`: Whether Enter on a computer's keyboard sends the message, and Shift+Enter starts a new line.
- `VoidCallback? onAttach`: Called by a button to add a file; null leaves the button out.
- `VoidCallback? onVoice`: Called by a microphone button, which stands in place of the send button while there is no text; null leaves it out.
- `VoidCallback? onDictate`: Called by a button for dictation; null leaves the button out.
- `VoidCallback? onStop`: Called by the stop button while `busy`; null disables it.
- `VoidCallback? onModel`: Called by the button labelled `model`; null leaves the button out.
- `VoidCallback? onRemoveAttachment`: Called by the button that removes the `attachment`; null disables it.
- `String? attachment`: The name of a file that goes with the message, shown above the text.
- `String? model`: The label of a button below the text, such as the name of a model.
- `bool busy = false`: Whether an answer is being written: the send button is then a stop button.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MinimalComposerVariant variant = MinimalComposerVariant.messages`: Whether it is for a chat or for an assistant.
- `Widget? action`: Your own button in place of the send button, usually a `MinimalComposerAction`.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? suggestion`: The whole text as it could go on, as `MinimalTextField.suggestion`.

## `MinimalHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`MinimalHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when the button is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while `onConfirm` is running; "Working" when null.
- `String? doneLabel`: The label when it is done; "Done" when null.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`MinimalComposerVariant`: `messages`, `assistant`
