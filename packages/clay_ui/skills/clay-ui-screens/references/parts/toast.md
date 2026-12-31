# Toast or snackbar: `showClayToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ClayBanner`](banner.md) for a message that stays.
- [`ClayDialog`](dialog.md) for a question that has to be answered.
- [`ClaySwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showClayToast(context, message, …)` gives `RawToastController`: Shows a toast with `message` at the bottom of the screen, and with a button if you give `actionLabel` and `onAction`.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`ClayToaster(…)`

- `required Widget child`: The app.

Used with it: [`ClayButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:clay_ui/clay_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ClayToaster(
    child: Center(
      child: Builder(
        builder: (context) => ClayButton(
          child: Text('Save draft'),
          onPressed: () =>
              showClayToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
