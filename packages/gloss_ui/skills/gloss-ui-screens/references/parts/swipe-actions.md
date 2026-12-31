# Swipe actions: `GlossSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showGlossActionSheet`](action-sheet.md) for more commands, or longer names.
- [`GlossMenu`](menu.md) for commands behind a button people can see.

## How it is made

`GlossSwipeRow(…)`

- `required Widget child`: The row.
- `List<GlossSwipeAction> startActions = const []`: The actions behind its start.
- `List<GlossSwipeAction> endActions = const []`: The actions behind its end.

## Its pieces

`GlossSwipeAction(…)`: One action behind a `GlossSwipeRow`.

- `required Widget label`: Its text.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `required VoidCallback onPressed`: What it does.
- `Widget? icon`: An icon; an `Icon` takes the action's size and colour.
- `bool isDestructiveAction = false`: Whether it destroys something, which makes it red.

Used with it: [`GlossButton`](button.md), [`GlossListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        ? GlossButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : GlossSwipeRow(
            endActions: [
              GlossSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: GlossListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
