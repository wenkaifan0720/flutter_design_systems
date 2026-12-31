# Swipe actions: `ClaySwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showClayActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ClayMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ClaySwipeRow(…)`

- `required Widget child`: The row, such as a `ClayListTile`.
- `List<ClaySwipeAction> startActions = const []`: The actions at the start, which a swipe toward the end shows.
- `List<ClaySwipeAction> endActions = const []`: The actions at the end, which a swipe toward the start shows.

## Its pieces

`ClaySwipeAction(…)`: An action behind a `ClaySwipeRow`.

- `required Widget label`: The label.
- `required VoidCallback onPressed`: Called when it is pressed.
- `Widget? icon`: An icon above the label.
- `bool isDestructiveAction = false`: Whether it destroys something.

Used with it: [`ClayButton`](button.md), [`ClayListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ? ClayButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ClaySwipeRow(
            endActions: [
              ClaySwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ClayListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
