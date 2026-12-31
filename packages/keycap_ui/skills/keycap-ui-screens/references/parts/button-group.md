# Button group: `KeycapToolbar`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`KeycapToggleGroup`](toggle-group.md) for options that stay on.
- [`KeycapSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`KeycapToolbar(…)`

- `required List<Widget> children`: The controls, in order.
- `required String semanticLabel`: The name for a screen reader, such as "Text formatting".
- `bool? expand`: Whether the controls share the width of the toolbar; null does this in a window under 600 wide.
- `Widget? trailing`: A widget at the end, such as a number of words.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a button for the controls that don't fit, such as a `KeycapMenu`, from the indexes of the hidden `children`.

Used with it: [`KeycapIconButton`](icon-button.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      KeycapToolbar(
        semanticLabel: 'Zoom',
        children: [
          KeycapIconButton(
            icon: const Icon(LucideIcons.minus),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          KeycapIconButton(
            icon: const Icon(LucideIcons.plus),
            semanticLabel: 'Zoom in',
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
