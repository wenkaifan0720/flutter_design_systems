# Tooltip: `GlassTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`GlassPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`GlassTextField`](form-field.md) for help with filling in a field.

## How it is made

`GlassTooltip(…)`

- `required String message`: What it says: a few words, wrapped past 300 points.
- `bool enabled = true`: Whether the control is on; when not, it shows nothing, and a screen reader still hears `message`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `required Widget child`: The control it tells of.

`GlassTooltip.internal(…)`: The name of a control that shows only an icon: for a resting pointer alone, not for the keys, and nothing more to a screen reader, which has it from the control. Without `brightness`.

Used with it: [`GlassButton`](icon-button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});

  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => GlassTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: GlassButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
