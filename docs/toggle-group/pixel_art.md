# Toggle group in Pixel

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/pixel_art.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/pixel_art.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md) for an answer in a form.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a layout

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PixelToggleOption(value: 'List', label: 'List'),
          PixelToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const PixelGapY(6),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: The group's name, for a screen reader.
- `selected`: The keys that are latched down.
- `onSelectionChanged`: Called with the keys now down; null turns the group off.
- `options`: The keys.

API: [PixelToggleGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
