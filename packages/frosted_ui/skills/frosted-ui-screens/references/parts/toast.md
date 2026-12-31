# Toast or snackbar: `showFrostedSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`FrostedBanner`](banner.md) for a message that stays.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.
- [`FrostedSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showFrostedSnackBar(context, message, …)` gives `RawToastController?`: Shows a `message` over the page for a few seconds, as `ScaffoldMessenger.showSnackBar` does.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `FrostedTone tone = FrostedTone.success`: `tone` is what it means, which gives it its colour and its icon.
- `Widget? icon`: `icon` is shown in place of that icon.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.

## Its pieces

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`

Used with it: [`FrostedButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () =>
        showFrostedSnackBar(context, Text('Revision ${++revision} saved')),
    child: Text('Save draft'),
  );
}
```
