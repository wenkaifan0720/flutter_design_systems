# Tooltip: `CarbonTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`CarbonPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`CarbonTextField`](form-field.md) for help with filling in a field.

## How it is made

`CarbonTooltip(…)`

- `required String message`: The text.
- `required Widget child`: What the tooltip is about.
- `Widget? content`: What it shows in place of `message`, such as a text with a shortcut.

Used with it: [`CarbonButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CarbonTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: CarbonButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
