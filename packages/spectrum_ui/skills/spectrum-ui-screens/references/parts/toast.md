# Toast or snackbar: `showSpectrumToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`SpectrumInlineAlert`](banner.md) for a message that stays.
- [`showSpectrumDialog`](dialog.md) for a question that has to be answered.
- [`SpectrumSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showSpectrumToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the window for a moment, such as "Saved".

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `SpectrumToastVariant variant = SpectrumToastVariant.neutral`: Neutral, informative, positive or negative, which sets the icon and the colour.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 5 seconds, or with a button until it is closed.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`SpectrumToastVariant`: `neutral`, `informative`, `positive`, `negative`

`SpectrumToaster(…)`

- `required Widget child`: The app.

Used with it: [`SpectrumButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => SpectrumToaster(
    child: Center(
      child: Builder(
        builder: (context) => SpectrumButton(
          onPressed: () =>
              showSpectrumToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
