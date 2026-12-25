# Button group in Pixel

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/pixel_art.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/pixel_art.md) for one main action and its variants.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Adjust zoom

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.add),
            label: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const PixelGapY(6),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `semanticLabel`: The cluster's name, for a screen reader.
- `items`: The keys, joined edge to edge.
- `iconsOnly`: Shows each key's glyph alone; its label is still read out.

API: [PixelButtonGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
