# Swipe actions in Neumorphism

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/neumorphism.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/neumorphism.md) for commands behind a button people can see.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Archive a note

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        ? NeumorphicButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : NeumorphicSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: NeumorphicListTile(
              title: Text(read ? 'Route note, read' : 'Route note, unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: Actions behind the row's start edge.
- `endActions`: Actions behind its end edge.
- `initiallyOpen`: Starts the row with its actions revealed.

API: [NeumorphicSwipeActions](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
