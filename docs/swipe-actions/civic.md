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

- `child`: The row the actions belong to.
- `menuLabel`: Names the button that holds the actions, for those who do not swipe.
- `startActions`: Actions revealed from the start side.
- `endActions`: Actions revealed from the end side.
- `inSight`: Keeps a button on the row holding the actions.
- `fullSwipe`: Runs the outermost action on a long swipe.

API: [CivicSwipeActions](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
