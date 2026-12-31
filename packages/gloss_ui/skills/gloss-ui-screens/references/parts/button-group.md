# Button group: `GlossButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`GlossToggleGroup`](toggle-group.md) for options that stay on.
- [`GlossSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`GlossButtonGroup(…)`

- `required List<GlossButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether only icons show; each item then needs one.
- `String? semanticLabel`: The toolbar's name for a screen reader.

## Its pieces

`GlossButtonGroupItem(…)`: One button of a `GlossButtonGroup`.

- `required Widget label`: The label.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `Widget? icon`: An icon before the label; an `Icon` takes the button's size and colour.
- `bool? selected`: Whether the button stays down: true or false for one that toggles, null for a plain button.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          GlossButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          GlossButtonGroupItem(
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
