# Tooltip: `NeumorphicTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`NeumorphicPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`NeumorphicFormField`](form-field.md) for help with filling in a field.

## How it is made

`NeumorphicTooltip(…)`

- `required String message`: The text.
- `required Widget child`: The widget it explains.
- `Duration wait = const Duration(milliseconds: 400)`: How long the mouse has to be over `child` before the tooltip shows.

Used with it: [`NeumorphicButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => NeumorphicTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: NeumorphicButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
