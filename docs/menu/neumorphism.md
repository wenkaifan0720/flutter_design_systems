# Menu in Neumorphism

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/neumorphism.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/neumorphism.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/neumorphism.md) for a note or a control of another kind.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose a sort order

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        builder: (anchor) => NeumorphicButton(
          child: Text('Sort files'),
          onPressed: () async {
            final box = anchor.findRenderObject()! as RenderBox;
            final sort = await showNeumorphicMenu<String>(
              anchor,
              anchor: box.localToGlobal(Offset.zero) & box.size,
              label: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  NeumorphicMenuItem(
                    sort,
                    label: Text(sort),
                    selected: order == sort,
                  ),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `anchor`: The place of the button that opens the menu, in screen coordinates.
- `items`: The options of the menu; `selected` marks the current one.
- `label`: The name of the menu for a screen reader.
- `width`: The width of the menu.

API: [showNeumorphicMenu](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/showNeumorphicMenu.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
