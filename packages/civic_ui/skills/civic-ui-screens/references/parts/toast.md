# Toast or snackbar: `CivicToast.show`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`CivicNotificationBanner`](banner.md) for a message that stays.
- [`CivicDialog`](dialog.md) for a question that has to be answered.
- [`CivicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`CivicToast.show(context, message, …)` gives `RawToastController?`: Shows `message` for 6 seconds, or for 10 with a button (`actionLabel`).

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onActionPressed`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.

No CivicToaster above this context.

## Its pieces

`CivicToaster(…)`: Shows the messages of `CivicToast.show` over the app.

- `required Widget child`: The app.

Used with it: [`CivicButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:civic_ui/civic_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CivicToaster(
    child: Center(
      child: Builder(
        builder: (context) => CivicButton(
          child: Text('Save draft'),
          onPressed: () =>
              CivicToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
