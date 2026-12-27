# Swipe actions in Material 3 Expressive

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material_expressive.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material_expressive.md) for commands behind a button people can see.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Archive a note

Tab to Archive note to archive the row. Activate Restore note to bring it back.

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `leading`: Actions at the start edge, outermost first.
- `trailing`: Actions at the end edge, outermost first.
- `allowsFullSwipe`: Whether a swipe across the whole row runs the outermost action.

API: [ExpressiveSwipeActions](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
