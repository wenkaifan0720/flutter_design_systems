# Swipe actions: `FrostedSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`FrostedActionSheet`](action-sheet.md) for more commands, or longer names.
- [`FrostedMenu`](menu.md) for commands behind a button people can see.

## How it is made

`FrostedSwipeActions(…)`

- `required Widget child`: The row.
- `List<FrostedSwipeAction> leading = const []`: The actions at the start.
- `List<FrostedSwipeAction> trailing = const []`: The actions at the end.
- `bool fullSwipe = false`: Whether a long swipe runs the first action of that side.
- `bool initiallyOpen = false`: Whether the row is open at first, with the `trailing` actions, or the `leading` ones when there are no others.

## Its pieces

`FrostedSwipeAction(…)`: An action behind a row that can be swiped.

- `required Widget label`: The label, also for a screen reader.
- `required Widget icon`: The icon.
- `required VoidCallback onPressed`: Called when it is pressed.
- `FrostedSwipeTone tone = FrostedSwipeTone.quiet`: Its colour.

Used with it: [`FrostedButton`](button.md), [`FrostedListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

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
