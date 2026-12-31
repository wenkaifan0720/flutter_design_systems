# Toast or snackbar: `showOneToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`OneBanner`](banner.md) for a message that stays.
- [`showOneDialog`](dialog.md) for a question that has to be answered.
- [`OneSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showOneToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the page for four seconds, or for ten with an action.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`OneToaster(…)`

- `required Widget child`: The app's pages.

Used with it: [`OneButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => OneToaster(
    child: Center(
      child: Builder(
        builder: (context) => OneButton(
          onPressed: () =>
              showOneToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
