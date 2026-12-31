# Toast or snackbar: `showMinimalSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`MinimalBanner`](banner.md) for a message that stays.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.
- [`MinimalSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showMinimalSnackBar(context, message, …)` gives `RawToastController?`: Shows a short message at the bottom of the screen, which goes away by itself.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `Widget? icon`: `icon` is before the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.

## Its pieces

`MinimalToaster(…)`: The place where `showMinimalSnackBar` shows its messages.

- `required Widget child`: The app.

Used with it: [`MinimalButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => MinimalToaster(
    child: Center(
      child: Builder(
        builder: (context) => MinimalButton(
          child: Text('Save draft'),
          onPressed: () =>
              showMinimalSnackBar(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
