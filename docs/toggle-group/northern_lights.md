# Toggle group in Northern Lights

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/northern_lights.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/northern_lights.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/northern_lights.md) for an answer in a form.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Choose a layout

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          AuroraSegment(value: 'List', label: 'List'),
          AuroraSegment(value: 'Grid', label: 'Grid'),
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
  const AuroraApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options.
- `selected`: The options that are on.
- `onSelectionChanged`: Called with the options that are on; null disables all of them.
- `multiSelectionEnabled`: Whether several can be on at once.
- `emptySelectionAllowed`: Whether all can be off.
- `iconsOnly`: Whether only the icons are shown, where an option has one.
- `expand`: Whether they fill the width.
- `semanticLabel`: The name for a screen reader.

API: [AuroraToggleGroup](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
