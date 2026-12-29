# Menu in IBM Carbon

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/carbon.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note or a control of another kind.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a sort order

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            CarbonMenuItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            CarbonButton(onPressed: toggle, child: const Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: What it holds. `checked` marks the one in force.
- `builder`: The key that opens it: given the toggle and whether it is open.
- `semanticLabel`: What a screen reader calls the menu.
- `alignEnd`: Whether it lines up with the key's end rather than its start.
- `style`: Overrides, over `CarbonThemeData.menuStyle`: the sheet's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`; 168 to 320 wide and 360 tall at most of its own) and the spring it opens on (`RawStyle.motion`); and each row's, for its state (disabled, focused, hovered): its overlay (`RawStyle.overlayColor`) and corners (`RawStyle.borderRadius`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its icons (`RawStyle.iconColor`, `RawStyle.iconSize`), its padding (`RawStyle.padding`), its height (`RawStyle.minimumSize`) and its pointer (`RawStyle.mouseCursor`).

API: [CarbonMenu](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
