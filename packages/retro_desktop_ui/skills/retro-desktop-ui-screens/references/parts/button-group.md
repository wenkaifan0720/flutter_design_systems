# Button group: `RetroDesktopButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`RetroDesktopToggleGroup`](toggle-group.md) for options that stay on.
- [`RetroDesktopToolbar`](toolbar.md) for a longer set of tools.
- [`RetroDesktopSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`RetroDesktopButtonGroup(…)`

- `required List<RetroDesktopButtonGroupItem> items`: The buttons.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RetroDesktopButtonGroupItem(…)`: A button in a `RetroDesktopButtonGroup`, with a label, an icon or both.

- `String? label`: The label.
- `Widget? icon`: The icon.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? tooltip`: The name for a screen reader, for a button with only an icon.

Has to be true: `label != null || icon != null`.

Used with it: [`RetroDesktopSurface`](page.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopButtonGroup(
          semanticLabel: 'Zoom',
          items: [
            RetroDesktopButtonGroupItem(
              label: 'Out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            RetroDesktopButtonGroupItem(
              label: 'In',
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Zoom: $zoom%'),
      ],
    ),
  );
}
```
