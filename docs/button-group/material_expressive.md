# Button group in Material 3 Expressive

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material_expressive.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material_expressive.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material_expressive.md) for one main action and its variants.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Adjust zoom

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveButtonGroup(
        children: [
          ExpressiveFilledButton.tonal(
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            child: Text('Out'),
          ),
          ExpressiveFilledButton.tonal(
            child: Text('In'),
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
  const ExpressiveApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: Zoom commands in reading order.

API: [ExpressiveButtonGroup](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
