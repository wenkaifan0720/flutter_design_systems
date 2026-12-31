# Button group: `SketchButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`SketchSegmentedButton`](toggle-group.md) for options that stay on.
- [`SketchToolbar`](toolbar.md) for a longer set of tools.
- [`SketchSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`SketchButtonGroup(…)`

- `required List<SketchButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether the buttons show only their icons.

## Its pieces

`SketchButtonGroupItem(…)`: One button in a `SketchButtonGroup`.

- `required String label`: The label; with `SketchButtonGroup.iconsOnly`, the name for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? icon`: An icon before the label.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: SketchButtonGroup(
          items: [
            SketchButtonGroupItem(
              label: 'Out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            SketchButtonGroupItem(
              label: 'In',
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
