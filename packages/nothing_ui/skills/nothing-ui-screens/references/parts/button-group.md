# Button group: `NothingButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`NothingToggleGroup`](toggle-group.md) for options that stay on.
- [`NothingToolbar`](toolbar.md) for a longer set of tools.
- [`NothingSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`NothingButtonGroup(…)`

- `required List<NothingButtonGroupItem> items`: The buttons.
- `bool iconsOnly = false`: Whether only the icons are shown, where a button has one.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NothingButtonGroupItem(…)`: A button of a `NothingButtonGroup`.

- `required String label`: Its label, which a screen reader reads where only the icon is shown.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: The icon before the label, or in place of it.

Used with it: [`NothingIcon`](icons-and-pictures.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          NothingButtonGroupItem(
            icon: const NothingIcon(NothingIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          NothingButtonGroupItem(
            icon: const NothingIcon(NothingIcons.add),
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
