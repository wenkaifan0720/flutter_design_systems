# Menu in Hologram

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hologram.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note or a control of another kind.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a sort order

The arrow keys move between rows and Enter chooses one; Escape closes the menu and returns focus to its control.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});

  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      HologramMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            RawMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => HologramButton(
          onPressed: anchor.toggle,
          icon: const Icon(LucideIcons.arrowDownUp),
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The rows: `RawMenuEntry`s, with `RawMenuEntry.divider()` for a rule and `children` for a submenu. `checked` marks the one in force.
- `builder`: Builds the control that opens it, given its anchor: `anchor.toggle` opens and closes it.
- `semanticLabel`: What a screen reader calls the menu.
- `style`: Overrides, over `HologramThemeData.menuStyle`.

API: [HologramMenu](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
