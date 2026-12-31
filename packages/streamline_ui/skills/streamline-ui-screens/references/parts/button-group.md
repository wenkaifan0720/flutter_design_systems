# Button group: `StreamlineButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`StreamlineToggleGroup`](toggle-group.md) for options that stay on.
- [`StreamlineToolbar`](toolbar.md) for a longer set of tools.
- [`StreamlineSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`StreamlineButtonGroup(…)`

- `required List<StreamlineButtonGroupItem> items`: The buttons, in the reading direction.
- `bool iconsOnly = false`: Whether the buttons show only their icons.
- `bool expanded = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineButtonGroupItem(…)`: One button of a `StreamlineButtonGroup`.

- `required String label`: The label, or, when only icons show, the name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables this button.
- `Widget? icon`: An icon before the label, or in its place.

Used with it: [`StreamlineIcon`](instruments.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          StreamlineButtonGroupItem(
            icon: const StreamlineIcon(StreamlineIcons.minus),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          StreamlineButtonGroupItem(
            icon: const StreamlineIcon(StreamlineIcons.plus),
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
