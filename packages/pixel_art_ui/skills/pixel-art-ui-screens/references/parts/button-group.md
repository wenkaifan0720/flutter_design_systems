# Button group: `PixelButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`PixelToggleGroup`](toggle-group.md) for options that stay on.
- [`PixelToolbar`](toolbar.md) for a longer set of tools.
- [`PixelSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`PixelButtonGroup(…)`

- `required List<PixelButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether buttons with an icon show only the icon.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelButtonGroupItem(…)`: A button in a `PixelButtonGroup`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: An icon before the label.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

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
```
