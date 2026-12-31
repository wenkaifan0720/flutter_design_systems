# Tooltip: `FrostedTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`FrostedPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`FrostedTextField`](form-field.md) for help with filling in a field.

## How it is made

`FrostedTooltip(…)`

- `required String message`: The text.
- `required Widget child`: What it is about.
- `Duration waitDuration = const Duration(milliseconds: 500)`: How long the pointer has to be over the child.
- `Duration showDuration = const Duration(milliseconds: 1500)`: How long it stays after a long press.

Used with it: [`FrostedButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => FrostedTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: FrostedButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
