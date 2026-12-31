# Toast or snackbar: `showLacquerToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`LacquerBanner`](banner.md) for a message that stays.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.
- [`LacquerSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showLacquerToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the screen, with an optional `title` and a button `actionLabel` that calls `onAction`.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the toast stays: by default 4 seconds, and at least 10 with a button; null keeps it until it is closed.

## Its pieces

`LacquerToaster(…)`

- `required Widget child`: The app.

Used with it: [`LacquerButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LacquerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LacquerButton(
          onPressed: () =>
              showLacquerToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
