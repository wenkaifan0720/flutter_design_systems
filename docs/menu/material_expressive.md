# Menu in Material 3 Expressive

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material_expressive.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md) for a note or a control of another kind.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a sort order

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveMenu(
        label: 'Sort files',
        builder: (_, menu) => ExpressiveFilledButton(
          onPressed: menu.toggle,
          child: Text('Sort files'),
        ),
        entries: [
          for (final sort in ['Name', 'Date'])
            ExpressiveMenuRadioItem(
              Text(sort),
              selected: order == sort,
              onSelected: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `builder`: Builds the button, which opens the menu with `menu.toggle`.
- `entries`: The rows, when there is only one group.
- `label`: The name for a screen reader.
- `matchAnchorWidth`: Whether the menu is as wide as what opened it, or wider when a row needs more.

API: [ExpressiveMenu](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In some design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
