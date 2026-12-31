# Swipe actions: `WeSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showWeActionSheet`](action-sheet.md) for more commands, or longer names.
- [`WeMenu`](menu.md) for commands behind a button people can see.

## How it is made

`WeSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions at the start of the row, with the outermost first.
- `List<RawSwipeAction> endActions = const []`: The actions at the end of the row, with the outermost first.
- `bool fullSwipe = false`: Whether a long swipe runs the outermost action.
- `WeSwipeActionsController? controller`: Opens and closes it from your code; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md), [`WeListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        ? WeButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : WeListGroup(
            children: [
              WeSwipeActions(
                endActions: [
                  WeSwipeAction(
                    label: 'Archive',
                    onPressed: () => setState(() => archived = true),
                  ),
                ],
                child: WeListTile(
                  title: const Text('Route note'),
                  subtitle: Text(read ? 'Read' : 'Unread'),
                  onTap: () => setState(() => read = !read),
                ),
              ),
            ],
          ),
  );
}
```
