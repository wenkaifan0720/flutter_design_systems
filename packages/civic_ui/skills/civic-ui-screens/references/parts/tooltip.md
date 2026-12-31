# Tooltip: `CivicTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`CivicPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`CivicTextField`](form-field.md) for help with filling in a field.

## How it is made

`CivicTooltip(…)`

- `required String message`: The text; no tooltip when it is empty.
- `required Widget child`: The control.
- `RawPopoverSide side = RawPopoverSide.above`: The side where it opens; the opposite one when there is no space.
- `TooltipTriggerMode triggerMode = TooltipTriggerMode.longPress`: What a finger does to show it.
- `bool excludeFromSemantics = false`: Whether a screen reader leaves `message` out.

## Its pieces

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`CivicButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:civic_ui/civic_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicTooltip(
        message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => saved = !saved),
          child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
        ),
      ),
      Text(saved ? 'In Saved files' : 'Not saved'),
    ],
  );
}
```
