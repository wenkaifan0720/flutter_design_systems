# Swipe actions: `ComicSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showComicActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ComicMenuAnchor`](menu.md) for commands behind a button people can see.

## How it is made

`ComicSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions at the start of the row, with the outermost first.
- `List<RawSwipeAction> endActions = const []`: The actions at the end of the row, with the outermost first.
- `double actionExtent = 88`: The least width of an action, in logical pixels.
- `bool fullSwipe = true`: Whether a long swipe runs the outermost action.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.
- `bool initiallyOpen = false`: Whether the actions show at first, as a hint that the row can be swiped.

## Its pieces

`RawSwipeAction(…)`: An action of a `RawSwipeActions`.

- `required String label`: The label, also the name for a screen reader.
- `required VoidCallback onPressed`: Called when it is pressed, and by a full swipe when it is at the edge.
- `bool isDestructiveAction = false`: Whether it deletes the row.
- `Object? data`: Anything else your builder needs to draw it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.

Used with it: [`ComicButton`](button.md), [`ComicListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ? ComicButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ComicSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ComicListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              semanticLabel: read ? 'Route note, read' : 'Route note, unread',
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
