# Button group in Adobe Spectrum

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/spectrum.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/spectrum.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/spectrum.md) for one main action and its variants.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Adjust zoom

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

void main() => runApp(
  const SpectrumApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: The buttons, in reading order.
- `density`: Apart, or joined in one row with `SpectrumGroupDensity.compact`.
- `quiet`: Whether the buttons have no background until you point at them.
- `justified`: Whether they share the whole width.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `semanticLabel`: The name of the group, for a screen reader.

API: [SpectrumActionButtonGroup](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumActionButtonGroup-class.html)

## Parameters of SpectrumButtonGroup

- `children`: Two or three `SpectrumButton`s of one page or dialog. They go under each other where there is no room.

API: [SpectrumButtonGroup](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
