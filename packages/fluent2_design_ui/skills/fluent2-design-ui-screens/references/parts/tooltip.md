# Tooltip: `Fluent2Tooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note that has to be read, or that holds a control.
- [`Fluent2FormField`](form-field.md) for help with filling in a field.

## How it is made

`Fluent2Tooltip(…)`

- `required String message`: The text.
- `required Widget child`: The control.
- `Fluent2TooltipAppearance appearance = Fluent2TooltipAppearance.normal`: The background.
- `Fluent2TooltipPosition position = Fluent2TooltipPosition.above`: Where it opens.
- `bool withArrow = false`: Whether an arrow points at `child`.
- `bool excludeFromSemantics = false`: Whether a screen reader leaves `message` out.

## Its pieces

`Fluent2TooltipAppearance`: `normal`, `inverted`

`Fluent2TooltipPosition`: `above`, `below`, `after`

Used with it: [`Fluent2Button`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Fluent2Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: Fluent2Button(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
