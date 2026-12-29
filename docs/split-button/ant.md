# Split button in Ant Design

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ant.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ant.md) when no variant is wanted more than the others.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose how to save

Ant Design has no part of its own for this. Join a button and the button of a menu with an `AntCompact`.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Two buttons joined into one: the second opens the other actions.
      AntCompact(
        children: [
          AntButton(
            onPressed: () => setState(() => result = 'Draft saved'),
            child: const Text('Save'),
          ),
          AntDropdown(
            alignEnd: true,
            semanticLabel: 'Save options',
            items: [
              AntDropdownItem(
                label: 'Save a copy',
                onPressed: () => setState(() => result = 'Copy saved'),
              ),
            ],
            builder: (_, menu) => AntButton.icon(
              icon: const AntIcon(AntIcons.downOutlined),
              semanticLabel: 'Save options',
              onPressed: menu.toggle,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `children`: The controls; one in an `Expanded` takes the room that is left.

API: [AntCompact](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCompact-class.html)

## Parameters of AntDropdown

- `items`: The rows, in order.
- `builder`: Draws what opens it.
- `alignEnd`: Whether its end stands under the end of what opened it, for a button at the end of a row.

API: [AntDropdown](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDropdown-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
