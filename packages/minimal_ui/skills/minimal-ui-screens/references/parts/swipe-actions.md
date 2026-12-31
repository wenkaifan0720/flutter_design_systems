# Swipe actions: `MinimalSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showMinimalActionSheet`](action-sheet.md) for more commands, or longer names.
- [`MinimalMenu`](menu.md) for commands behind a button people can see.

## How it is made

`MinimalSwipeActions(…)`

- `required Widget child`: The row.
- `List<MinimalSwipeAction> leading = const []`: The actions at the start of the row, the outermost first.
- `List<MinimalSwipeAction> trailing = const []`: The actions at the end of the row, the outermost first.
- `bool allowsFullSwipe = false`: Whether a long swipe calls the first action right away.
- `bool initiallyOpen = false`: Whether the actions show at first, as a hint that the row can be swiped.

## Its pieces

`MinimalSwipeAction(label, …)`: An action behind a row, for `MinimalSwipeActions`.

- `String label`: The label.
- `required VoidCallback onPressed`: Called when pressed; the row then closes.
- `Widget? icon`: An icon above the label.
- `bool destructive = false`: Whether it deletes something: it is red, whatever `tone` says.
- `MinimalTone? tone`: What it means, which gives it its colour; null, and `MinimalTone.primary`, is the text colour.

Used with it: [`MinimalButton`](button.md), [`MinimalListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
        ? MinimalButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : MinimalSwipeActions(
            trailing: [
              MinimalSwipeAction(
                'Archive',
                onPressed: () => setState(() => archived = true),
              ),
              // A delete marks itself destructive: the danger tone and a bin.
              MinimalSwipeAction(
                'Delete',
                icon: Icon(LucideIcons.trash2),
                destructive: true,
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: MinimalListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
