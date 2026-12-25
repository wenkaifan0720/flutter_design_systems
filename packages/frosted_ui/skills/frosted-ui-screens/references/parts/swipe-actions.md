# Swipe actions: `FrostedSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`FrostedActionSheet`](action-sheet.md) for more commands, or longer names.
- [`FrostedMenu`](menu.md) for commands behind a button people can see.

## How it is made

`FrostedSwipeActions(…)`

- `required Widget child`: Supplies the contents of the component.
- `List<FrostedSwipeAction> leading = const []`: Actions at the reading-start edge.
- `List<FrostedSwipeAction> trailing = const []`: Actions revealed from the reading-end edge.
- `bool fullSwipe = false`: Allows a full swipe to run the outer action.
- `bool initiallyOpen = false`: Whether it starts open: the trailing actions showing (the leading ones when it has no trailing).

## Its pieces

`FrostedSwipeAction(…)`

- `required Widget label`: The word, and what a screen reader calls the action.
- `required Widget icon`: The glyph, from the Lucide set.
- `required VoidCallback onPressed`: What the action does.
- `FrostedSwipeTone tone = FrostedSwipeTone.quiet`: How its tile is highlighted.

Used with it: [`FrostedButton`](button.md), [`FrostedListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? FrostedButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : FrostedSwipeActions(
            trailing: [
              FrostedSwipeAction(
                label: Text('Archive'),
                icon: Icon(FrostedGlyphs.file),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: FrostedListTile(
              title: Text('Route note'),
              meta: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
```
