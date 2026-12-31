# Toast or snackbar: `showFluent2Toast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`Fluent2MessageBar`](banner.md) for a message that stays.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.
- [`Fluent2Swap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showFluent2Toast(context, message, …)` gives `Fluent2Raised`: Shows a short message at the bottom for 4 seconds, or for 10 with a button (`actionLabel`).

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `Fluent2ToastIntent tone = Fluent2ToastIntent.success`: `tone` is what it is about: success, news, a warning or an error.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.

## Its pieces

`Fluent2ToastIntent`: `success`, `info`, `warning`, `error`

`Fluent2Toaster(…)`: Shows several toasts at once and lets the others wait.

- `required Widget child`: The app.
- `int maxVisible = 3`: How many toasts show at once.

Used with it: [`Fluent2Button`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => Fluent2Toaster(
    child: Center(
      child: Builder(
        builder: (context) => Fluent2Button(
          onPressed: () =>
              showFluent2Toast(context, 'Revision ${++revision} saved'),
          child: Text('Save draft'),
        ),
      ),
    ),
  );
}
```
