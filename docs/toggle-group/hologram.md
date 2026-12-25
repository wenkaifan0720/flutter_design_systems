# Toggle group in Hologram

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hologram.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hologram.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md) for an answer in a form.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a layout

The group is one tab stop: the arrow keys move the light between options and Space turns one on or off.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      HologramToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          HologramToggleOption(
            value: 'List',
            label: 'List',
            icon: Icon(LucideIcons.list),
          ),
          HologramToggleOption(
            value: 'Grid',
            label: 'Grid',
            icon: Icon(LucideIcons.layoutGrid),
          ),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options: `HologramToggleOption`s, each a value with its label and glyph.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `multiSelectionEnabled`: Whether more than one can be on.
- `emptySelectionAllowed`: Whether none may be on.
- `iconsOnly`: Whether the options show their glyphs only.
- `semanticLabel`: What a screen reader calls the group.
- `style`: Overrides, over `HologramThemeData.toggleGroupStyle`.

API: [HologramToggleGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
