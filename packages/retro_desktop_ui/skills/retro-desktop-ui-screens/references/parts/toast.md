# Toast or snackbar: `showRetroDesktopSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`RetroDesktopBanner`](banner.md) for a message that stays.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.
- [`RetroDesktopSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showRetroDesktopSnackBar(context, message, …)` gives `RetroDesktopRaised`: Shows a toast at the bottom of the screen, in place of the last one.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `RetroDesktopTone tone = RetroDesktopTone.info`
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `String? dismissLabel`
- `Duration? duration`: How long the toast stays: by default 5 seconds, or 10 with a button.

## Its pieces

`RetroDesktopTone`: `info`, `success`, `warning`, `danger`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('Save draft'),
      onPressed: () =>
          showRetroDesktopSnackBar(context, 'Revision ${++revision} saved'),
    ),
  );
}
```
