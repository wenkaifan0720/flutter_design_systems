# Toast or snackbar: `showComicSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ComicBanner`](banner.md) for a message that stays.
- [`ComicDialog`](dialog.md) for a question that has to be answered.
- [`ComicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showComicSnackBar(context, message, …)` gives `ComicRaised`: Shows `message` in a `ComicSnackBar` at the bottom edge.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `ComicTone? tone`: `tone` is its state, which adds an icon; null for none.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `String? dismissLabel`: `dismissLabel` is the name of the close button for a screen reader; null takes a text in the app's language.

## Its pieces

`ComicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`ComicButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:comic_ui/comic_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('Save draft'),
    onPressed: () => showComicSnackBar(context, 'Revision ${++revision} saved'),
  );
}
```
