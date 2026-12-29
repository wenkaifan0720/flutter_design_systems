# Menu in Claymorphism

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/clay.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/clay.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/clay.md) for a note or a control of another kind.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Choose a sort order

Arrow to Date and press Enter to choose it.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            ClayMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            ClayButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: What it holds. `checked` marks the one in force.
- `builder`: The key that opens it: given the toggle and whether it is open.
- `semanticLabel`: What a screen reader calls the menu.
- `alignEnd`: Whether it lines up with the key's end rather than its start.

API: [ClayMenu](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
