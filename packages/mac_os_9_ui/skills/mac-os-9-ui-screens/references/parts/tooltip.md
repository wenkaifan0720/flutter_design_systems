# Tooltip: `MacOs9Tooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`MacOs9Popover`](popover.md) for a note that has to be read, or that holds a control.
- [`MacOs9TextField`](form-field.md) for help with filling in a field.

## How it is made

`MacOs9Tooltip(…)`

- `required String message`: The text, which a screen reader says too.
- `required Widget child`: The control.

Used with it: [`MacOs9Button`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => MacOs9Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: MacOs9Button(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
