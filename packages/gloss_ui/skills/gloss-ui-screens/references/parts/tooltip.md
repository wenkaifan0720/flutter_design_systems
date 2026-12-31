# Tooltip: `GlossTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`GlossPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`GlossFormField`](form-field.md) for help with filling in a field.

## How it is made

`GlossTooltip(…)`

- `String? message`: What it says.
- `InlineSpan? richMessage`: Text in several styles, in place of `message`.
- `required Widget child`: What it explains.

Has to be true: `(message == null) != (richMessage == null)`.

Used with it: [`GlossButton`](button.md).

## Explain a bookmark

Rest the pointer on Bookmark, or go to it with Tab, to read what it does. Press it to add the file, and again to remove it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => GlossTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: GlossButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
