# Button group: `SpectrumActionButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`SpectrumToggleButtonGroup`](toggle-group.md) for options that stay on.
- [`SpectrumToolbar`](toolbar.md) for a longer set of tools.
- [`SpectrumSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`SpectrumActionButtonGroup(…)`

- `required List<Widget> children`: The buttons.
- `SpectrumSize size = SpectrumSize.m`: The size.
- `SpectrumGroupDensity density = SpectrumGroupDensity.regular`: The space between the buttons.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `bool quiet = false`: Whether the buttons have a background only on hover.
- `bool justified = false`: Whether the buttons share the whole width.
- `bool enabled = true`: Whether it can be used.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumGroupDensity`: `regular`, `compact`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

Used with it: [`SpectrumActionButton`](tools-and-work.md), [`SpectrumIcon`](page.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumActionButtonGroup(
        semanticLabel: 'Zoom',
        density: SpectrumGroupDensity.compact,
        children: [
          SpectrumActionButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.zoomOut),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          SpectrumActionButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.zoomIn),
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
