# Toast or snackbar: `showAntMessage`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`AntAlert`](banner.md) for a message that stays.
- [`showAntModal`](dialog.md) for a question that has to be answered.
- [`AntSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showAntMessage(context, message, …)` gives `RawToastController`: Shows `message` for a moment at the top of the window, or in the middle on a phone.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `AntMessageType type = AntMessageType.info`: The kind of message, which sets the icon.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the message stays: by default 3 seconds, or with a button until that is pressed.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`AntMessageType`: `info`, `success`, `warning`, `error`, `loading`

Used with it: [`AntButton`](icon-button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Center(
    child: Builder(
      builder: (context) => AntButton(
        onPressed: () =>
            showAntMessage(context, Text('Revision ${++revision} saved')),
        child: const Text('Save draft'),
      ),
    ),
  );
}
```
