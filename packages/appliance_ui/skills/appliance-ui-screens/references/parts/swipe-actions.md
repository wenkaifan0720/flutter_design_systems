# Swipe actions: `ApplianceSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showApplianceActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ApplianceMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ApplianceSwipeActions(…)`

- `required Widget child`: The row, as an `ApplianceListTile`.
- `List<ApplianceSwipeAction> startActions = const []`: The actions that a swipe towards the end shows.
- `List<ApplianceSwipeAction> endActions = const []`: The actions that a swipe towards the start shows.

## Its pieces

`ApplianceSwipeAction(…)`: An action of `ApplianceSwipeActions`.

- `required Widget label`: The label: a `Text` or any widget.
- `required VoidCallback onPressed`: Called when it is pressed, or when the row was swiped all the way.
- `bool isDestructiveAction = false`: Whether the action destroys something; it is then in the danger colour.

Used with it: [`ApplianceButton`](button.md), [`ApplianceListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ? ApplianceButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ApplianceSwipeActions(
            endActions: [
              ApplianceSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ApplianceListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
