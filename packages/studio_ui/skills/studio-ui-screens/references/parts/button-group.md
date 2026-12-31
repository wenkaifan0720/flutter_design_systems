# Button group: `StudioKeyRow`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`StudioToggleBank`](toggle-group.md) for options that stay on.
- [`StudioToolbar`](toolbar.md) for a longer set of tools.
- [`StudioSplitKey`](split-button.md) for one main action and its variants.

## How it is made

`StudioKeyRow(…)`

- `required List<StudioKeyRowItem> items`: The buttons, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StudioKeyRowItem(…)`: One button of a `StudioKeyRow`.

- `required Widget label`: Its label, which is also its name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables this button.
- `Widget? icon`: An icon before the label, or in its place with `iconOnly`.
- `bool iconOnly = false`: Whether the button shows only its `icon`.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioKeyRow(
        semanticLabel: 'Zoom',
        items: [
          StudioKeyRowItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          StudioKeyRowItem(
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
```
