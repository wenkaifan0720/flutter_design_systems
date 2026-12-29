# Menu in Fluent

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/fluent2.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note or a control of another kind.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a sort order

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Builder(
        builder: (anchor) => Fluent2Button(
          onPressed: () async {
            final sort = await Fluent2Menu.show<String>(
              anchor,
              semanticLabel: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  Fluent2MenuItem(sort, sort, checked: order == sort),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: Commands and their return values. `checked` marks the one in force.
- `semanticLabel`: Accessible name for the menu.
- `title`: Optional heading above the commands.

API: [Fluent2Menu](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Menu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
