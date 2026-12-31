# Tooltip: `StudioTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`StudioPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`StudioFormField`](form-field.md) for help with filling in a field.

## How it is made

`StudioTooltip(…)`

- `required String message`: The text, which a screen reader reads too.
- `required Widget child`: The widget it explains.
- `Widget? content`: A widget to show in place of `message`, as a text with a keyboard shortcut.

Used with it: [`StudioButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:studio_ui/studio_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => StudioTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: StudioButton(
      Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
