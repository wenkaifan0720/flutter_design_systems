# Tooltip: `SketchTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`SketchPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`SketchTextField`](form-field.md) for help with filling in a field.

## How it is made

`SketchTooltip(…)`

- `required String message`: The text, which a screen reader reads too.
- `required Widget child`: The widget it explains.
- `Widget? content`: A widget to show in place of `message`, such as a text with a keyboard shortcut.

Used with it: [`SketchButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => SketchTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: SketchButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
