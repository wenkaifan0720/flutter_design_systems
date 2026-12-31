# Swipe actions: `StudioSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showStudioActionSheet`](action-sheet.md) for more commands, or longer names.
- [`StudioMenu`](menu.md) for commands behind a button people can see.

## How it is made

`StudioSwipeRow(…)`

- `required Widget child`: The row.
- `List<StudioSwipeAction> startActions = const []`: The actions that a swipe toward the end shows.
- `List<StudioSwipeAction> endActions = const []`: The actions that a swipe toward the start shows.

## Its pieces

`StudioSwipeAction(…)`: An action behind a `StudioSwipeRow`.

- `required Widget label`: Its label.
- `required VoidCallback onPressed`: Called when it is chosen.
- `Widget? icon`: Its icon.
- `bool isDestructiveAction = false`: Whether it destroys something; its label and icon are then red.

Used with it: [`StudioButton`](button.md), [`StudioListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        ? StudioButton(
            Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : StudioSwipeRow(
            endActions: [
              StudioSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: StudioListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
