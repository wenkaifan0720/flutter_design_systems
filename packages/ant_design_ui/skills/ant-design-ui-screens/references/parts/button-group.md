# Button group: `AntCompact`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`AntRadioGroup.buttons`](toggle-group.md) for options that stay on.
- [`AntToolbar`](toolbar.md) for a longer set of tools.

## How it is made

`AntCompact(…)`

- `required List<Widget> children`: The controls.

## Its pieces

`AntIcon(icon, …)`: Shows an `AntIconData` in the size and colour of the `IconTheme`.

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

Used with it: [`AntButton`](button.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        child: AntCompact(
          children: [
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomOutOutlined),
              semanticLabel: 'Zoom out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomInOutlined),
              semanticLabel: 'Zoom in',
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
