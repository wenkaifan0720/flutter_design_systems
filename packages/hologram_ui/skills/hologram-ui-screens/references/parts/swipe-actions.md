# Swipe actions: `HologramSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showHologramActionSheet`](action-sheet.md) for more commands, or longer names.
- [`HologramMenu`](menu.md) for commands behind a button people can see.

## How it is made

`HologramSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions at the start.
- `List<RawSwipeAction> endActions = const []`: The actions at the end.
- `double actionExtent = 84`: The width of each button.
- `bool fullSwipe = false`: Whether a long swipe runs the outermost action.
- `ValueChanged<bool>? onOpenChanged`: Called with true when the row opens and with false when it closes.
- `RawSwipeActionsController? controller`: Opens and closes the row from code.

## Its pieces

`RawSwipeActionsController()`: Opens and closes a `RawSwipeActions` from outside, and tells whether it is open.

Used with it: [`HologramButton`](button.md), [`HologramListRow`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        ? HologramButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : HologramSwipeActions(
            endActions: [
              HologramSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: HologramListRow(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
