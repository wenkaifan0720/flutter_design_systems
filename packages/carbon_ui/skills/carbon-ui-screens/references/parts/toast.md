# Toast or snackbar: `showCarbonToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`CarbonBanner`](banner.md) for a message that stays.
- [`CarbonDialog`](dialog.md) for a question that has to be answered.
- [`CarbonSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showCarbonToast(context, message, …)` gives `RawToastController`: Shows a short message at the bottom of the screen that goes away by itself after `duration`; null keeps it until it is closed.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? caption`: A small text below the message, such as the time.
- `CarbonTone tone = CarbonTone.info`: The kind of message, such as success or an error, which sets the colour and the icon.
- `bool lowContrast = false`: Whether the toast has a light tint of its colour.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the toast stays: by default 4 seconds, and at least 10 with a button; null keeps it until it is closed.

## Its pieces

`CarbonToaster(…)`

- `required Widget child`: Your app.

`CarbonTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`CarbonButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CarbonToaster(
    child: Center(
      child: Builder(
        builder: (context) => CarbonButton(
          onPressed: () =>
              showCarbonToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
