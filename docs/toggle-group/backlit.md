# Toggle group in Backlit

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/backlit.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/backlit.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/backlit.md) for an answer in a form.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Choose a layout

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          BacklitSegment(value: 'List', label: 'List'),
          BacklitSegment(value: 'Grid', label: 'Grid'),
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
  const BacklitApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The toggles, in reading order: each a `BacklitSegment`.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `multiSelectionEnabled`: Whether more than one can be on.
- `emptySelectionAllowed`: Whether all can be off.
- `iconsOnly`: Whether the toggles show only their icons (each heard by its label).
- `expanded`: Whether it fills the width it is given, the toggles sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [BacklitToggleGroup](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
