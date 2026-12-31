# Tooltip: `ExpressiveTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`ExpressivePopover`](popover.md) for a note that has to be read, or that holds a control.
- [`ExpressiveFormField`](form-field.md) for help with filling in a field.

## How it is made

`ExpressiveTooltip.plain(…)`

- `required Widget message`: The text of a plain tooltip.
- `required Widget child`: The control.
- `ExpressiveTooltipPosition position = ExpressiveTooltipPosition.above`: Where it opens.
- `bool persistent = false`: Whether it stays until a press outside, and doesn't go away by itself.
- `ExpressiveTooltipController? controller`: Shows and hides the tooltip.

`ExpressiveTooltip.rich(…)`: A tooltip with a text, an optional `title` and an optional button. Also takes `required Widget text`, `Widget? title`, `Widget? actionLabel`, `VoidCallback? onAction`, `bool caret = false`. Without `message`.

## Its pieces

`ExpressiveTooltipController()`: Shows and hides an `ExpressiveTooltip`.

`ExpressiveTooltipPosition`: `above`, `below`

Used with it: [`ExpressiveFilledButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => ExpressiveTooltip.plain(
    message: Text(saved ? 'Remove from Saved files' : 'Keep in Saved files'),
    child: ExpressiveFilledButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
