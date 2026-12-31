# Swipe actions: `CivicSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showCivicActionSheet`](action-sheet.md) for more commands, or longer names.
- [`CivicMenu`](menu.md) for commands behind a button people can see.

## How it is made

`CivicSwipeActions(…)`

- `required Widget child`: The row.
- `required String menuLabel`: The name of the menu button for a screen reader and its tooltip, such as "Actions for Resident permit".
- `List<CivicSwipeAction> startActions = const []`: The actions at the start, the first one at the edge.
- `List<CivicSwipeAction> endActions = const []`: The actions at the end, the first one at the edge.
- `bool inSight = true`: Whether the row has the button with the menu.
- `bool fullSwipe = false`: Whether a swipe over most of the row runs the action at the edge.
- `bool initiallyOpen = false`: Whether the actions are visible at first, to show that the row can be swiped.
- `ValueChanged<bool>? onOpenChanged`: Called with true when the actions appear and false when they are hidden.
- `RawSwipeActionsController? controller`: Opens and closes the row from outside; null creates one.

## Its pieces

`CivicSwipeAction(…)`: An action of a `CivicSwipeActions`.

- `required String label`: The label, such as "Archive".
- `required VoidCallback onPressed`: Called when pressed.
- `Widget? icon`: An icon above the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.

`RawSwipeActionsController()`: Opens and closes a `RawSwipeActions` from outside, and tells whether it is open.

Used with it: [`CivicButton`](button.md), [`CivicListRow`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:civic_ui/civic_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;

  @override
  Widget build(BuildContext context) => archived
      ? Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('Route note archived'),
            CivicButton.secondary(
              expand: false,
              onPressed: () => setState(() => archived = false),
              child: const Text('Restore note'),
            ),
          ],
        )
      : CivicSwipeActions(
          menuLabel: 'Actions for Route note',
          endActions: [
            CivicSwipeAction(
              label: 'Archive',
              onPressed: () => setState(() => archived = true),
            ),
          ],
          child: const CivicListRow(
            title: Text('Route note'),
            subtitle: Text('Unread'),
          ),
        );
}
```
