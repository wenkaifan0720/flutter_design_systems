# Button group in Polariscope

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/polariscope.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/polariscope.md) for one main action and its variants.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Adjust zoom

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.minus),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.plus),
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
  const PolariscopeApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The keys, in reading order. Up to five show grooves between them.
- `iconsOnly`: Whether the keys show only their icons (each heard by its label).
- `expanded`: Whether it fills the width it is given, the keys sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [PolariscopeButtonGroup](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
