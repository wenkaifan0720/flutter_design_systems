# Button group: `PolariscopeButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`PolariscopeToggleGroup`](toggle-group.md) for options that stay on.
- [`PolariscopeToolbar`](toolbar.md) for a longer set of tools.
- [`PolariscopeSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`PolariscopeButtonGroup(…)`

- `required List<PolariscopeButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether buttons with an icon show only the icon.
- `bool expanded = false`: Whether it fills the available width; when false, every button is as wide as the longest label needs.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeButtonGroupItem(…)`: A button of a `PolariscopeButtonGroup`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables this button.
- `Widget? icon`: An icon before the label.

Used with it: [`PolariscopeIcon`](plastic.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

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
```
