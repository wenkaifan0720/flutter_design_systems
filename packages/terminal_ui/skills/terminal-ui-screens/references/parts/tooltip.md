# Tooltip: `TermTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`TermPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`TermTextField`](form-field.md) for help with filling in a field.

## How it is made

`TermTooltip(…)`

- `required String message`: The text; a screen reader reads it too.
- `required Widget child`: The control.
- `Widget? content`: What is shown in place of `message`, such as a shortcut with a text.

Used with it: [`TermButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => TermTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: TermButton(
      label: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
