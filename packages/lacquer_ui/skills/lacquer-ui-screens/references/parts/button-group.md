# Button group: `LacquerButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`LacquerToggleGroup`](toggle-group.md) for options that stay on.
- [`LacquerToolbar`](toolbar.md) for a longer set of tools.
- [`LacquerSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`LacquerButtonGroup(…)`

- `required List<LacquerButtonGroupItem> items`: The buttons, in order.
- `bool iconsOnly = false`: Whether buttons with an icon show only the icon.

## Its pieces

`LacquerButtonGroupItem(…)`: One button of a `LacquerButtonGroup`.

- `required Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: An icon before the label.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        child: LacquerButtonGroup(
          items: [
            LacquerButtonGroupItem(
              label: Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            LacquerButtonGroupItem(
              label: Text('In'),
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
