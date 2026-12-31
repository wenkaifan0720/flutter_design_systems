# Tooltip: `WeTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`WePopover`](popover.md) for a note that has to be read, or that holds a control.
- [`WeTextField`](form-field.md) for help with filling in a field.

## How it is made

`WeTooltip(…)`

- `String? message`: The text.
- `Widget? richMessage`: Shown instead of `message`, such as a text with a key.
- `WeSide side = WeSide.below`: The side of `child` on which it opens.
- `required Widget child`: The widget that it explains.

Has to be true: `message != null || richMessage != null`.

Used with it: [`WeButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => WeTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: WeButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
