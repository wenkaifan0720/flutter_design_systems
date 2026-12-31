# Button group: `ComicButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ComicToggleGroup`](toggle-group.md) for options that stay on.
- [`ComicSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ComicButtonGroup(…)`

- `required List<ComicButtonGroupItem> items`: The buttons.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`ComicButtonGroupItem(label, …)`: A button of a `ComicButtonGroup`.

- `String label`: The label.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called when pressed; null disables this button.
- `bool iconOnly = false`: Whether only the `icon` shows.
- `bool? selected`: Whether the button stays down: true or false for one that toggles, null for a plain button.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          ComicButtonGroupItem(
            'Out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ComicButtonGroupItem(
            'In',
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
