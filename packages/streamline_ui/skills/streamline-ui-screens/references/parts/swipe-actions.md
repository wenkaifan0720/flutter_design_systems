# Swipe actions: `StreamlineSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showStreamlineActionSheet`](action-sheet.md) for more commands, or longer names.
- [`StreamlineMenu`](menu.md) for commands behind a button people can see.

## How it is made

`StreamlineSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions that a swipe toward the end shows.
- `List<RawSwipeAction> endActions = const []`: The actions that a swipe toward the start shows.
- `bool fullSwipe = true`: Whether a swipe all the way does the outermost action.
- `StreamlineSwipeActionsController? controller`: Opens and closes it.
- `ValueChanged<bool>? onOpenChanged`: Called when the actions show or hide.

Used with it: [`StreamlineButton`](button.md), [`StreamlineListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        ? StreamlineButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : StreamlineSwipeActions(
            endActions: [
              StreamlineSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: StreamlineListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
