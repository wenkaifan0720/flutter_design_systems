# Swipe actions: `Win95SwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showWin95ActionSheet`](action-sheet.md) for more commands, or longer names.
- [`Win95Menu`](menu.md) for commands behind a button people can see.

## How it is made

`Win95SwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The buttons at the start of the row.
- `List<RawSwipeAction> endActions = const []`: The buttons at the end of the row.
- `bool fullSwipe = true`: Whether a swipe over the whole row presses the outermost button.
- `bool initiallyOpen = false`: Whether the buttons at the end show at first.
- `Win95SwipeActionsController? controller`: Opens and closes the row from elsewhere.
- `ValueChanged<bool>? onOpenChanged`: Called when the buttons show or hide.

Used with it: [`Win95Button`](button.md), [`Win95ListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        ? Win95Button(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : Win95SwipeActions(
            endActions: [
              Win95SwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: Win95ListTile(
              title: const Text('Route note'),
              description: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
```
