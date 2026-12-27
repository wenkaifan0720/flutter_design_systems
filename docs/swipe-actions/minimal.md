# Swipe actions in Minimal

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/minimal.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/minimal.md) for commands behind a button people can see.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Archive a note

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row — usually a MinimalThemeData.rowHeight row with its own hairline.
- `leading`: Actions revealed by a drag toward the trailing edge, first nearest the leading edge.
- `trailing`: Actions revealed by a drag toward the leading edge, first nearest the trailing edge. Each is a MinimalSwipeAction: its label, onPressed, an optional icon, and destructive: true for a delete, drawn in the danger tone.
- `allowsFullSwipe`: A long swipe past 60 % of the row performs the first action on that edge.
- `initiallyOpen`: Starts the row with its actions revealed.

API: [MinimalSwipeActions](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
