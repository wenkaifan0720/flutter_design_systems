# Toggle group in Fluent

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/fluent2.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/fluent2.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/fluent2.md) for an answer in a form.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a layout

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2ToolbarToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          Fluent2ToolbarToggle(
            'List',
            icon: Icon(Fluent2Icons.list),
            label: 'List',
          ),
          Fluent2ToolbarToggle(
            'Grid',
            icon: Icon(Fluent2Icons.grid),
            label: 'Grid',
          ),
        ],
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader.
- `toggles`: The toggles, in order.
- `selected`: The values of the selected toggles.
- `onSelectionChanged`: Called with the new selection; null disables the group.

API: [Fluent2ToolbarToggleGroup](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ToolbarToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
