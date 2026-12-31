# Tooltip: `AntTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`AntPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`AntInput`](form-field.md) for help with filling in a field.

## How it is made

`AntTooltip(…)`

- `String? message`: The text, which a screen reader says too.
- `Widget? richMessage`: Shown instead of `message`.
- `AntPlacement placement = AntPlacement.top`: The side of the control where it opens, or the other side without space there.
- `AntHue? hue`: The colour; dark when null.
- `Duration wait = const Duration(milliseconds: 100)`: How long the pointer must stay on the control.
- `required Widget child`: The control.

Has to be true: `message != null || richMessage != null`.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntPlacement`: `top`, `topStart`, `topEnd`, `bottom`, `bottomStart`, `bottomEnd`, `start`, `startTop`, `startBottom`, `end`, `endTop`, `endBottom`

Used with it: [`AntButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => AntTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: AntButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
