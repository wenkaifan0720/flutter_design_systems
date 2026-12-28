# Menu in Ant Design

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ant.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/ant.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ant.md) for a note or a control of another kind.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a sort order

Move through the items with the arrow keys, press Enter to choose one and Escape to close the menu. On a phone it is a sheet of actions.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntDropdown(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            AntDropdownItem(
              label: sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => AntButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The rows, in order.
- `builder`: Draws what opens it.
- `alignEnd`: Whether its end stands under the end of what opened it, for a button at the end of a row.
- `semanticLabel`: What a screen reader calls the list.

API: [AntDropdown](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDropdown-class.html)

## Parameters of AntContextMenu

- `items`: What can be done.
- `child`: What it is about.

API: [AntContextMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntContextMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
