# Tooltip: `HologramTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`HologramPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`HologramField`](form-field.md) for help with filling in a field.

## How it is made

`HologramTooltip(…)`

- `String? message`: The text, which a screen reader reads with `child`.
- `Widget? richMessage`: A widget to show instead of `message`, such as a `Text.rich`.
- `required Widget child`: The widget it is about.

Has to be true: `message != null || richMessage != null`.

Used with it: [`HologramButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});

  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => HologramTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: HologramButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
