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
- `leading`: The actions at the start of the row, the outermost first.
- `trailing`: The actions at the end of the row, the outermost first.
- `allowsFullSwipe`: Whether a swipe across the whole row calls the outermost action at once.

API: [ExpressiveSwipeActions](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** The row offers each action by its name, without a swipe. On the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
