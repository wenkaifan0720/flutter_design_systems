# Button group: `AuroraButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`AuroraToggleGroup`](toggle-group.md) for options that stay on.
- [`AuroraToolbar`](toolbar.md) for a longer set of tools.
- [`AuroraSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`AuroraButtonGroup(…)`

- `required List<AuroraButtonGroupItem> items`: The buttons.
- `bool iconsOnly = false`: Whether only the icons are shown, where a button has one.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AuroraButtonGroupItem(…)`: A button of an `AuroraButtonGroup`.

- `required String label`: Its label, which a screen reader reads where only the icon is shown.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: The icon before the label, or in place of it.

Used with it: [`AuroraIcon`](light.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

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
```
