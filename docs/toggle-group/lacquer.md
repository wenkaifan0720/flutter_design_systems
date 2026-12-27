# Toggle group in Art Deco

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/lacquer.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/lacquer.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md) for an answer in a form.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a layout

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          LacquerToggle(value: 'List', label: Text('List')),
          LacquerToggle(value: 'Grid', label: Text('Grid')),
        ],
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `toggles`: The toggles, in order.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with the new set of values on; null turns the group off.
- `multiSelectionEnabled`: Whether any number may be on; false makes it one choice of several.
- `emptySelectionAllowed`: Whether every toggle may be off at once.
- `iconsOnly`: Whether the toggles show their icons alone.
- `semanticLabel`: The group's name, for a screen reader.
- `style`: Overrides, over `LacquerThemeData.toggleStyle`: `foregroundColor` the text, `corners` (one step on all four, square to medium) its rim.

API: [LacquerToggleGroup](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
