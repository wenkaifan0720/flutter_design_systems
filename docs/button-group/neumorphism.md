# Button group in Neumorphism

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/neumorphism.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/neumorphism.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/neumorphism.md) for one main action and its variants.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Adjust zoom

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeumorphicButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          NeumorphicButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          NeumorphicButtonGroupItem(
            label: Text('In'),
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: Zoom commands in reading order.
- `semanticLabel`: Names the group for assistive technology.

API: [NeumorphicButtonGroup](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
