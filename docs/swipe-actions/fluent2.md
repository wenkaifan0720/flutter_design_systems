# Swipe actions in Fluent 2

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/fluent2.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) for commands behind a button people can see.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Archive a note

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        ? Fluent2Button(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : Fluent2SwipeActions(
            trailing: [
              Fluent2SwipeAction(
                label: 'Archive',
                icon: Icon(Fluent2Icons.archive),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: Fluent2ListItem(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: Supplies the content inside the component.
- `leading`: The acts a drag toward the end shows, the first nearest the edge.
- `trailing`: The acts a drag toward the start shows, the first nearest the edge.
- `fullSwipe`: Whether a drag past 60% of the row does its edge's first act.
- `initiallyOpen`: Starts the row with its actions revealed.

API: [Fluent2SwipeActions](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
