# Button group: `WeButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`WeToggleGroup`](toggle-group.md) for options that stay on.
- [`WeToolbar`](toolbar.md) for a longer set of tools.
- [`WeSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`WeButtonGroup(…)`

- `required List<WeButtonGroupItem> items`: The buttons.
- `bool iconsOnly = false`: Whether buttons with an icon show only the icon.
- `bool expand = false`: Whether they share the whole width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`WeButtonGroupItem(…)`: A button of a `WeButtonGroup`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: An icon before the label.

Used with it: [`WeIcon`](page.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          WeButtonGroupItem(
            icon: const WeIcon(WeIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          WeButtonGroupItem(
            icon: const WeIcon(WeIcons.add),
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
