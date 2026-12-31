# Tooltip: `LacquerTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`LacquerPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`LacquerTextField`](form-field.md) for help with filling in a field.

## How it is made

`LacquerTooltip(…)`

- `String? message`: What it says.
- `InlineSpan? richMessage`: The text in more than one style, in place of `message`.
- `required Widget child`: The control.

Used with it: [`LacquerButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => LacquerTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: LacquerButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
