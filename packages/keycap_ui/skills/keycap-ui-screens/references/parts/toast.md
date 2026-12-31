# Toast or snackbar: `showKeycapToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`KeycapBanner`](banner.md) for a message that stays.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.
- [`KeycapSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showKeycapToast(context, message, …)` gives `RawToastController`: Shows a toast with `message` at the bottom of the screen, and with a button if you give `actionLabel` and `onAction`.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `String? actionSemanticLabel`: `actionSemanticLabel` is the name of the button for a screen reader; null reads its label.
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`KeycapToaster(…)`: Shows toasts over `child`: short messages at the bottom of the screen.

- `required Widget child`: The app.

Used with it: [`KeycapButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => KeycapToaster(
    child: Center(
      child: Builder(
        builder: (context) => KeycapButton(
          onPressed: () =>
              showKeycapToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
