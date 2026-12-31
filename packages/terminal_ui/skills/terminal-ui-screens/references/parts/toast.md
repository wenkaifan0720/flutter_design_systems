# Toast or snackbar: `showTermToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`TermBanner`](banner.md) for a message that stays.
- [`TermDialog`](dialog.md) for a question that has to be answered.
- [`TermSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showTermToast(context, …)` gives `RawToastController`: Shows a toast with `message`, and a button if `actionLabel` and `onAction` are given.

- `BuildContext context`: A context inside the app.
- `required String message`: The text of the toast.
- `String? title`: A title above the text.
- `TermTone tone = TermTone.neutral`: The tone, which sets the colour.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the toast stays: by default 4 seconds, or 10 with a button.

## Its pieces

`TermToaster(…)`

- `required Widget child`: The app.

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => TermToaster(
    child: Center(
      child: Builder(
        builder: (context) => TermButton(
          label: Text('Save draft'),
          onPressed: () => showTermToast(
            context,
            message: 'Revision ${++revision} saved',
            tone: TermTone.success,
          ),
        ),
      ),
    ),
  );
}
```
