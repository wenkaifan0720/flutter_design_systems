# Toast or snackbar: `showStudioToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`StudioBanner`](banner.md) for a message that stays.
- [`StudioDialog`](dialog.md) for a question that has to be answered.
- [`StudioSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showStudioToast(context, message, …)` gives `RawToastController`: Shows `message` in a toast at the bottom, with an optional button, as "Undo".

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the toast stays: by default 4 seconds, and at least 10 with a button; null keeps it until it is closed.

## Its pieces

`StudioToaster(…)`

- `required Widget child`: The app.

Used with it: [`StudioButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:studio_ui/studio_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => StudioToaster(
    child: Center(
      child: Builder(
        builder: (context) => StudioButton(
          Text('Save draft'),
          onPressed: () =>
              showStudioToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
