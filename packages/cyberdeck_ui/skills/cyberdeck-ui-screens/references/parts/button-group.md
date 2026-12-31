# Button group: `CyberdeckButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`CyberdeckToggleGroup`](toggle-group.md) for options that stay on.
- [`CyberdeckSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`CyberdeckButtonGroup(…)`

- `required List<Widget> children`: The buttons.
- `double spacing = CyberdeckSpacing.small`: The space between them, also between two rows.
- `bool framed = false`: Whether there is a panel around them.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`CyberdeckIconButton`](icon-button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
      CyberdeckButtonGroup(
        semanticLabel: 'Zoom',
        children: [
          CyberdeckIconButton(
            icon: const Icon(LucideIcons.minus),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          CyberdeckIconButton(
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
