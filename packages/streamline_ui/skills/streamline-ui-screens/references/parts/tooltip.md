# Tooltip: `StreamlineTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`StreamlinePopover`](popover.md) for a note that has to be read, or that holds a control.
- [`StreamlineTextField`](form-field.md) for help with filling in a field.

## How it is made

`StreamlineTooltip(…)`

- `String? message`: The note as plain text.
- `Widget? richMessage`: The note as a widget, for styled text.
- `required Widget child`: What the note is about.

Has to be true: `message != null || richMessage != null`.

Used with it: [`StreamlineButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => StreamlineTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: StreamlineButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
