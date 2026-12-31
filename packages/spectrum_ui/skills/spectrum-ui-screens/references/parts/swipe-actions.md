# Swipe actions: `SpectrumSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showSpectrumActionSheet`](action-sheet.md) for more commands, or longer names.
- [`SpectrumMenu`](menu.md) for commands behind a button people can see.

## How it is made

`SpectrumSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions at the start of the row, with the outermost first.
- `List<RawSwipeAction> endActions = const []`: The actions at the end of the row, with the outermost first.
- `bool fullSwipe = true`: Whether a long swipe runs the outermost action.
- `SpectrumSwipeActionsController? controller`: Opens and closes it from outside; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

Used with it: [`SpectrumButton`](button.md), [`SpectrumListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        ? SpectrumButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : SpectrumSwipeActions(
            endActions: [
              SpectrumSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: SpectrumListTile(
              title: const Text('Route note'),
              description: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
```
