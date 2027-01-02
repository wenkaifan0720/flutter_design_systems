# Toast or snackbar: `showWin95Toast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`Win95Banner`](banner.md) for a message that stays.
- [`showWin95Dialog`](dialog.md) for a question that has to be answered.
- [`Win95Swap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showWin95Toast(context, message, …)` gives `RawToastController`: Shows `message` in a balloon at the bottom of the page, for four seconds or, with an action, for ten.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`Win95Toaster(…)`: Shows the messages of `showWin95Toast` over the pages of an app.

- `required Widget child`: The app's pages.

Used with it: [`Win95Button`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Win95Toaster(
    child: Center(
      child: Builder(
        builder: (context) => Win95Button(
          onPressed: () =>
              showWin95Toast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
