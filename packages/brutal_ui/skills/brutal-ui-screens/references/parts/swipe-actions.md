# Swipe actions: `BrutalSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showBrutalActionSheet`](action-sheet.md) for more commands, or longer names.
- [`BrutalMenu`](menu.md) for commands behind a button people can see.

## How it is made

`BrutalSwipeRow(…)`

- `required Widget child`: The row.
- `List<BrutalSwipeAction> startActions = const []`: The actions at the start, shown by a swipe towards the end.
- `List<BrutalSwipeAction> endActions = const []`: The actions at the end, shown by a swipe towards the start.

## Its pieces

`BrutalSwipeAction(…)`: An action of a `BrutalSwipeRow`.

- `required Widget label`: The label.
- `required VoidCallback onPressed`: Called on a tap.
- `Widget? icon`: An icon above the label.
- `bool isDestructiveAction = false`: Whether the action destroys something.

Used with it: [`BrutalButton`](button.md), [`BrutalListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        ? BrutalButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : BrutalSwipeRow(
            endActions: [
              BrutalSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: BrutalListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
