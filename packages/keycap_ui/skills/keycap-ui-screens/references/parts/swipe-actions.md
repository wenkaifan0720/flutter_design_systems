# Swipe actions: `KeycapSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showKeycapActionSheet`](action-sheet.md) for more commands, or longer names.
- [`KeycapMenu`](menu.md) for commands behind a button people can see.

## How it is made

`KeycapSwipeActions(…)`

- `required Widget child`: The row, such as a `KeycapListTile`.
- `List<RawSwipeAction> startActions = const []`: The actions that a swipe towards the end shows.
- `List<RawSwipeAction> endActions = const []`: The actions that a swipe towards the start shows.

## Its pieces

`RawSwipeAction(…)`: An action of a `RawSwipeActions`.

- `required String label`: The label, also the name for a screen reader.
- `required VoidCallback onPressed`: Called when it is pressed, and by a full swipe when it is at the edge.
- `bool isDestructiveAction = false`: Whether it deletes the row.
- `Object? data`: Anything else your builder needs to draw it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.

Used with it: [`KeycapButton`](button.md), [`KeycapListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        ? KeycapButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : KeycapSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: KeycapListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
