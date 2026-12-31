# Button group: `BrutalButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`BrutalToggleGroup`](toggle-group.md) for options that stay on.
- [`BrutalSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`BrutalButtonGroup(…)`

- `required List<BrutalButtonGroupItem> items`: The buttons, from the start to the end.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`BrutalButtonGroupItem(…)`: A button of a `BrutalButtonGroup`, with a label, an icon or both.

- `required VoidCallback? onPressed`: Called on a tap; null disables the button.
- `Widget? label`: The label.
- `Widget? icon`: The icon, before the label.
- `String? tooltip`: The name for a screen reader of a button without a label.
- `bool? selected`: Whether a button that can be on or off is on; it then has the colours turned over.

Has to be true: `label != null || icon != null`.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          BrutalButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          BrutalButtonGroupItem(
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
