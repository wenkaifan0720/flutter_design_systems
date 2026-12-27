# Swipe actions in Frosted Glass

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/frosted.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md) for commands behind a button people can see.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Archive a note

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        ? FrostedButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : FrostedSwipeActions(
            trailing: [
              FrostedSwipeAction(
                label: Text('Archive'),
                icon: Icon(FrostedGlyphs.file),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: FrostedListTile(
              title: Text('Route note'),
              meta: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: Supplies the contents of the component.
- `leading`: Actions at the reading-start edge.
- `trailing`: Actions revealed from the reading-end edge.
- `fullSwipe`: Allows a full swipe to run the outer action.

API: [FrostedSwipeActions](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
