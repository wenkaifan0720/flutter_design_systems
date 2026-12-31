# Dialog: `ComicDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ComicPopover`](popover.md) for a note about one thing on the screen.
- [`ComicBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showComicSnackBar`](toast.md) to say that something is done.

## How it is made

`ComicDialog(…)`

- `required Widget title`: The title.
- `Widget? message`: A short text below the title.
- `List<Widget> content = const []`: The content below the text, such as fields.
- `List<Widget> actions = const []`: The buttons, the main one last.
- `ComicTone? tone`: Its state, which adds an icon above the text; null for none.
- `Widget? icon`: An icon in place of that of `tone`.
- `bool lettered = true`: Whether the title is in capital letters, in the font for titles.

## Its pieces

`ComicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`ComicButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:comic_ui/comic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showComicDialog<void>(
      context,
      builder: (dialogContext) => ComicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          ComicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
