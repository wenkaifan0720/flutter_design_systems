# Button group in Hologram

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hologram.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hologram.md) for one main action and its variants.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Adjust zoom

```dart
import 'package:hologram_ui/hologram_ui.dart';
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
      HologramButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          HologramButtonGroupItem(
            label: 'Zoom out',
            icon: const Icon(LucideIcons.minus),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          HologramButtonGroupItem(
            label: 'Zoom in',
            icon: const Icon(LucideIcons.plus),
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The keys: `HologramButtonGroupItem`s, each with a label, a glyph and a press.
- `iconsOnly`: Whether the keys show their glyphs only; their labels go to a screen reader.
- `semanticLabel`: What a screen reader calls the group.
- `style`: Overrides, over `HologramThemeData.buttonGroupStyle`.

API: [HologramButtonGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
