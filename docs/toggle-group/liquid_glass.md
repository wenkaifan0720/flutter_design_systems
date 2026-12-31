# Toggle group in Liquid Glass

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/liquid_glass.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/liquid_glass.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md) for an answer in a form.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a layout

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassToggleGroup<String>(
        semanticLabel: 'Layout',
        values: {layout},
        onChanged: (next) {
          // The one that was off takes over; the one that is on stays on.
          final pressed = next.difference({layout});
          if (pressed.isNotEmpty) setState(() => layout = pressed.single);
        },
        children: const {'List': Text('List'), 'Grid': Text('Grid')},
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `values`: The ones that are on, keys of `children`.
- `onChanged`: Called with the ones that are on after a finger, a key or a screen reader turns one on or off.
- `children`: What there is to turn on, in this order, and how it looks: a word or a small icon.
- `semanticLabels`: What a screen reader calls each, where its child shows no words that say it (an icon, a letter in bold); the child's words when null.
- `color`: The colour behind those that are on; the accent colour when null.
- `trackColor`: The trough; a soft grey when null.
- `semanticLabel`: The name for a screen reader.

API: [GlassToggleGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
