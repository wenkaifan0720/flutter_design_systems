# Swipe actions: `ExpressiveSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`ExpressiveMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ExpressiveSwipeActions(…)`

- `required Widget child`: The row.
- `List<ExpressiveSwipeAction> leading = const <ExpressiveSwipeAction>[]`: The actions at the start of the row, the outermost first.
- `List<ExpressiveSwipeAction> trailing = const <ExpressiveSwipeAction>[]`: The actions at the end of the row, the outermost first.
- `bool allowsFullSwipe = false`: Whether a swipe across the whole row calls the outermost action at once.

## Its pieces

`ExpressiveSwipeAction(…)`: An action of an `ExpressiveSwipeActions`.

- `required Widget label`: The name, for a tooltip and a screen reader.
- `required Widget icon`: The icon.
- `required VoidCallback onPressed`: Called on a tap.
- `bool emphasized = false`: Whether it is the most important action, which has the main colour.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

Used with it: [`ExpressiveListTile`](list-row.md), [`ExpressiveOutlinedButton`](buttons.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  void archive() => setState(() => archived = true);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: archived
          ? ExpressiveOutlinedButton(
              child: Text('Restore note'),
              onPressed: () => setState(() {
                archived = false;
                read = false;
              }),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExpressiveSwipeActions(
                  trailing: [
                    ExpressiveSwipeAction(
                      label: Text('Archive'),
                      icon: Icon(ExpressiveSymbols.archive),
                      onPressed: archive,
                    ),
                  ],
                  child: ExpressiveListTile(
                    title: const Text('Route note'),
                    subtitle: Text(read ? 'Read' : 'Unread'),
                    onTap: () => setState(() => read = !read),
                  ),
                ),
                const SizedBox(height: 12),
                ExpressiveOutlinedButton(
                  onPressed: archive,
                  child: Text('Archive note'),
                ),
              ],
            ),
    ),
  );
}
```
