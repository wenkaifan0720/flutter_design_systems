# Toast or snackbar: `showGlossToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`GlossBanner`](banner.md) for a message that stays.
- [`GlossDialog`](dialog.md) for a question that has to be answered.
- [`GlossSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showGlossToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the screen for `duration`, with an optional button `actionLabel` that calls `onAction`.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.

## Its pieces

`GlossToaster(…)`

- `required Widget child`: The app.

Used with it: [`GlossButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => GlossToaster(
    child: Center(
      child: Builder(
        builder: (context) => GlossButton(
          child: Text('Save draft'),
          onPressed: () =>
              showGlossToast(context, Text('Revision ${++revision} saved')),
        ),
      ),
    ),
  );
}
```
