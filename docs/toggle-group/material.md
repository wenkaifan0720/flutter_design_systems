# Toggle group in Material (Flutter)

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material.md) for an answer in a form.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Choose a layout

```dart
import 'package:material_ui/material_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});
  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';
  static const layouts = ['List', 'Grid'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ToggleButtons(
        isSelected: [for (final choice in layouts) choice == layout],
        onPressed: (index) => setState(() => layout = layouts[index]),
        children: [
          for (final choice in layouts)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(choice),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ChooseLayout())),
  ),
);
```

## Parameters

- `children`: One widget per button, usually a Text or an Icon.
- `isSelected`: Whether each button is on, in the order of children.
- `onPressed`: Called with the index of the tapped button; null disables them all.
- `direction`: Lays the buttons out in a row or a column.
- `borderRadius`: The corners of the outer border.

API: [ToggleButtons](https://pub.dev/documentation/material_ui/latest/material_ui/ToggleButtons-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
