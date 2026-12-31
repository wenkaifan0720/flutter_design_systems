# Swipe actions: `LacquerSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showLacquerActionSheet`](action-sheet.md) for more commands, or longer names.
- [`LacquerMenu`](menu.md) for commands behind a button people can see.

## How it is made

`LacquerSwipeRow(…)`

- `required Widget child`: The row.
- `List<LacquerSwipeAction> startActions = const []`: The actions that a swipe toward the end shows.
- `List<LacquerSwipeAction> endActions = const []`: The actions that a swipe toward the start shows.

## Its pieces

`LacquerSwipeAction(…)`: An action of a `LacquerSwipeRow`.

- `required Widget label`: The label.
- `required VoidCallback onPressed`: Called when pressed.
- `Widget? icon`: An icon above the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

Used with it: [`LacquerButton`](button.md), [`LacquerListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        ? LacquerButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : LacquerSwipeRow(
            endActions: [
              LacquerSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: LacquerListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
