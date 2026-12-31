# Button group: `MinimalButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`MinimalToggleGroup`](toggle-group.md) for options that stay on.
- [`MinimalToolbar`](toolbar.md) for a longer set of tools.
- [`MinimalSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`MinimalButtonGroup(…)`

- `required List<MinimalButtonGroupItem> items`: The buttons.
- `bool expand = false`: Whether it fills the width with buttons of equal width, up to `MinimalLayout.controlMax` on a window wider than a phone.

## Its pieces

`MinimalButtonGroupItem(…)`: One button of a `MinimalButtonGroup`.

- `Widget? label`: The label.
- `Widget? icon`: The icon.
- `VoidCallback? onPressed`: Called when pressed; null disables this button.
- `String? semanticLabel`: The name for a screen reader, for a button with only an icon.
- `bool iconTrails = false`: Whether the icon comes after the label, as in "Next".

Has to be true: `label != null || (icon != null && semanticLabel != null)`.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        child: MinimalButtonGroup(
          items: [
            MinimalButtonGroupItem(
              label: Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            MinimalButtonGroupItem(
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
