# Toast or snackbar: `showMacOs9Toast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`MacOs9Banner`](banner.md) for a message that stays.
- [`showMacOs9Dialog`](dialog.md) for a question that has to be answered.
- [`MacOs9Swap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showMacOs9Toast(context, message, …)` gives `RawToastController`: Shows `message` in a small window at the bottom of the page, for four seconds or, with an action, for ten.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`MacOs9Toaster(…)`: Shows the messages of `showMacOs9Toast` over the pages of an app.

- `required Widget child`: The app's pages.

Used with it: [`MacOs9Button`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => MacOs9Toaster(
    child: Center(
      child: Builder(
        builder: (context) => MacOs9Button(
          onPressed: () =>
              showMacOs9Toast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
