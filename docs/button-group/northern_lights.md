# Button group in Northern Lights

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/northern_lights.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/northern_lights.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/northern_lights.md) for one main action and its variants.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Adjust zoom

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          AuroraButtonGroupItem(
            icon: const AuroraIcon(AuroraIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          AuroraButtonGroupItem(
            icon: const AuroraIcon(AuroraIcons.add),
            label: 'Zoom in',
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
  const AuroraApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The buttons, in reading order.
- `iconsOnly`: Whether to show only the icons. A screen reader still reads the labels.
- `expand`: Whether the buttons share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.

API: [AuroraButtonGroup](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
