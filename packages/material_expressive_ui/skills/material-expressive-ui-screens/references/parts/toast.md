# Toast or snackbar: `showExpressiveSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ExpressiveBanner`](banner.md) for a message that stays.
- [`ExpressiveDialog`](dialog.md) for a question that has to be answered.
- [`ExpressiveSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showExpressiveSnackBar(context, message, …)` gives `RawToastController`: Shows a short message at the bottom of the screen, one after the other.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `bool withDismissAction = false`
- `bool actionOnNewLine = false`
- `ExpressiveSnackBarDuration? duration`: How long the message stays: by default 4 seconds, or with a button until it is closed.

## Its pieces

`ExpressiveSnackBarDuration`: `short`, `long`, `indefinite`

Used with it: [`ExpressiveFilledButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('Save draft'),
    onPressed: () =>
        showExpressiveSnackBar(context, 'Revision ${++revision} saved'),
  );
}
```
