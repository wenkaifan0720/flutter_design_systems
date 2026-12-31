# Toast or snackbar: `showBrutalToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`BrutalNotice`](banner.md) for a message that stays.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.
- [`BrutalSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showBrutalToast(context, message, …)` gives `RawToastController`: Shows a toast with a `message` in the nearest `BrutalToaster`, with a button when it has an `actionLabel`.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`BrutalToaster(…)`

- `required Widget child`: The app.

Used with it: [`BrutalButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => BrutalToaster(
    child: Center(
      child: Builder(
        builder: (context) => BrutalButton(
          child: Text('Save draft'),
          onPressed: () =>
              showBrutalToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
