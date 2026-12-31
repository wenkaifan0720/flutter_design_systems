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

- `semanticLabel`: The name for a screen reader.
- `items`: The buttons, in order.
- `iconsOnly`: Whether buttons with an icon show only the icon.

API: [PixelButtonGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems Tab goes from button to button. In the others the group is one Tab stop, and the arrow keys do. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button is at the reading start, on the right in right-to-left text.
