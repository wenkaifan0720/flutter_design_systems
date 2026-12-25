# Button group: `FrostedButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`FrostedToggleGroup`](toggle-group.md) for options that stay on.
- [`FrostedSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`FrostedButtonGroup(…)`

- `required List<FrostedButtonGroupItem> items`: Zoom commands in reading order.
- `String? semanticLabel`: Names the group for assistive technology.

## Its pieces

`FrostedButtonGroupItem(…)`

- `required Widget label`: The act's words.
- `Widget? icon`: Its glyph, before the text.
- `VoidCallback? onPressed`: What a press does; null makes this act inert.
- `bool? selected`: Whether it stands chosen; null for a plain act.
- `bool showLabel = true`: Whether the text is printed (an icon-only act keeps them spoken).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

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
