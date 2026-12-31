# Button group: `HyperButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`HyperToggleGroup`](toggle-group.md) for options that stay on.
- [`HyperToolbar`](toolbar.md) for a longer set of tools.
- [`HyperSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`HyperButtonGroup(…)`

- `required List<HyperButtonGroupItem> items`: The buttons.
- `bool iconsOnly = false`: Whether only the icons are shown, where a button has one.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperButtonGroupItem(…)`: A button of a `HyperButtonGroup`.

- `required String label`: Its label, which a screen reader reads where only the icon is shown.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: The icon before the label, or in place of it.

`HyperIcon(icon, …)`: Shows a `HyperIconData` in the size and colour of the `IconTheme`.

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          HyperButtonGroupItem(
            icon: const HyperIcon(HyperIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          HyperButtonGroupItem(
            icon: const HyperIcon(HyperIcons.add),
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
