# Button group: `FrostedButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`FrostedToggleGroup`](toggle-group.md) for options that stay on.
- [`FrostedSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`FrostedButtonGroup(…)`

- `required List<FrostedButtonGroupItem> items`: The buttons.
- `String? semanticLabel`: Its name for a screen reader.

## Its pieces

`FrostedButtonGroupItem(…)`: A button of a `FrostedButtonGroup`, with a `label` and perhaps an `icon`.

- `required Widget label`: Its label, also for a screen reader.
- `Widget? icon`: The icon before the label.
- `VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool? selected`: Whether it is selected; null for a button that can't be.
- `bool showLabel = true`: Whether the label is shown.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          FrostedButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          FrostedButtonGroupItem(
            label: Text('In'),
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
