# Swipe actions in Civic

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/civic.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md) for commands behind a button people can see.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Archive a note

The actions are also behind a button on the row, so Tab and Enter reach Archive without a swipe.

```dart
import 'package:civic_ui/civic_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;

  @override
  Widget build(BuildContext context) => archived
      ? Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('Route note archived'),
            CivicButton.secondary(
              expand: false,
              onPressed: () => setState(() => archived = false),
              child: const Text('Restore note'),
            ),
          ],
        )
      : CivicSwipeActions(
          menuLabel: 'Actions for Route note',
          endActions: [
            CivicSwipeAction(
              label: 'Archive',
              onPressed: () => setState(() => archived = true),
            ),
          ],
          child: const CivicListRow(
            title: Text('Route note'),
            subtitle: Text('Unread'),
          ),
        );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `menuLabel`: The name of the menu button for a screen reader and its tooltip, such as "Actions for Resident permit".
- `startActions`: The actions at the start, the first one at the edge.
- `endActions`: The actions at the end, the first one at the edge.
- `inSight`: Whether the row has the button with the menu.
- `fullSwipe`: Whether a swipe over most of the row runs the action at the edge.

API: [CivicSwipeActions](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** The row offers each action by its name, without a swipe. On the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
