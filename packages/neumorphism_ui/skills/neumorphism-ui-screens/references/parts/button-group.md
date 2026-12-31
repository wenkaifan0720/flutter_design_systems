# Button group: `NeumorphicButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`NeumorphicToggleGroup`](toggle-group.md) for options that stay on.
- [`NeumorphicToolbar`](toolbar.md) for a longer set of tools.
- [`NeumorphicSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`NeumorphicButtonGroup(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<NeumorphicButtonGroupItem> items`: The buttons, in order.

## Its pieces

`NeumorphicButtonGroupItem(…)`: One button in a `NeumorphicButtonGroup`.

- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          NeumorphicButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          NeumorphicButtonGroupItem(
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
