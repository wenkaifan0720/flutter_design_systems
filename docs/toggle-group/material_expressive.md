# Toggle group in Material 3 Expressive

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material_expressive.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material_expressive.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material_expressive.md) for an answer in a form.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a layout

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExpressiveToggleGroup<String>(
        label: 'Layout',
        segments: const [
          ExpressiveButtonSegment('List', Text('List')),
          ExpressiveButtonSegment('Grid', Text('Grid')),
        ],
        value: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `label`: Names the group.
- `segments`: List and Grid, in reading order.
- `value`: Current layout.
- `onChanged`: Receives the new selection.

API: [ExpressiveToggleGroup](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
