# Tooltip: `ComicTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`ComicPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`ComicFormField`](form-field.md) for help with filling in a field.

## How it is made

`ComicTooltip(…)`

- `required String message`: The text.
- `required Widget child`: The control.
- `Duration waitDuration = const Duration(milliseconds: 400)`: How long the pointer rests on `child` before the tooltip appears.

Used with it: [`ComicButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:comic_ui/comic_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => ComicTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: ComicButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
