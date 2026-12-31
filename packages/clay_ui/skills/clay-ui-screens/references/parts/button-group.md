# Button group: `ClayButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ClayToggleGroup`](toggle-group.md) for options that stay on.
- [`ClaySplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ClayButtonGroup(…)`

- `required List<ClayButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether the buttons show only their icons.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`ClayButtonGroupItem(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? selected`: Whether the button stays down: true or false for one that toggles, null for a plain button.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          ClayButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ClayButtonGroupItem(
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
