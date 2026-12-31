# Toast or snackbar: `showWeToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`WeBanner`](banner.md) for a message that stays.
- [`showWeDialog`](dialog.md) for a question that has to be answered.
- [`WeSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showWeToast(context, message, …)` gives `RawToastController`: Shows a short message over the page, such as that something is saved.

- `BuildContext context`: A context inside the app.
- `Widget message`: The text of the toast.
- `Widget? icon`: An icon above the text, such as `WeIcon(WeIcons.doneFilled)`.
- `Widget? title`: A title above the text.
- `Widget? actionLabel`: The label of the button, such as "Undo".
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 3 seconds, 2 with an icon, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`WeToaster(…)`

- `required Widget child`: The app.

Used with it: [`WeButton`](button.md), [`WeIcon`](page.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => WeToaster(
    child: Center(
      child: Builder(
        builder: (context) => WeButton(
          onPressed: () => showWeToast(
            context,
            Text('Revision ${++revision} saved'),
            icon: const WeIcon(WeIcons.doneFilled),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
